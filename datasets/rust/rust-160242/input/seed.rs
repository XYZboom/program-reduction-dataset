#![feature(generic_const_exprs)]
use core::cmp::min;

use async_channel::{Receiver, Sender, bounded};
use codec::{Codec, DecodeError, EncodeBuffer, EncodeError, SizeContext, StaticBuffer};
use embassy_futures::select::{Either, select};
use embassy_time::{Duration, Instant, Timer};
use embedded_io_async::{Read, Write};
use heapless::{Deque, LenType, Vec};

use codec::{DecodeBuffer};

pub trait GetStaticView<'a, View: 'a> {
    fn get_static_view(&'a mut self) -> View;
}

impl<'a, const N: usize> GetStaticView<'a, StaticDequeView<'a, N>> for Deque<u8, N> {
    fn get_static_view(&'a mut self) -> StaticDequeView<'a, N> {
        StaticDequeView {
            dq: self,
            pointer: 0,
        }
    }
}

pub struct StaticDequeView<'a, const N: usize> {
    dq: &'a mut Deque<u8, N>,
    pointer: usize,
}

impl<'a, const N: usize> StaticDequeView<'a, N> {
    pub fn new(source: &'a mut Deque<u8, N>) -> StaticDequeView<'a, N> {
        StaticDequeView {
            dq: source,
            pointer: 0,
        }
    }
    /// Commit the read bytes permanently.
    pub fn commit(&mut self) {
        for _ in 0..self.pointer {
            self.dq.pop_front();
        }
    }
}

impl<'a, const N: usize> DecodeBuffer for StaticDequeView<'a, N> {
    fn read(&mut self) -> Result<u8, codec::DecodeError> {
        let data = self.dq.get(self.pointer).copied();
        self.pointer += 1;
        data.ok_or(DecodeError::Incomplete)
    }
    fn read_slice(&mut self, buf: &mut [u8]) -> Result<(), DecodeError> {
        if self.dq.len() - self.pointer < buf.len() {
            return Err(DecodeError::Incomplete);
        }

        for item in buf.iter_mut() {
            // SAFETY: Checked len at start of function
            *item = unsafe { *self.dq.get_unchecked(self.pointer) };
            self.pointer += 1;
        }

        return Ok(());
    }
    fn get_read_len(&self) -> usize {
        0
    }
}

const MAGIC_ID: u8 = 0x97;
const PACKET_RETRY_TIME: u64 = 5; // milliseconds


// TODO: configuration parameters should be provided to user
// TODO: buffer sizes should be pre-computed... somehow.

enum FillState {
    Empty,
    Partial,
    Full,
}
trait GetFillState {
    fn fill_state(&self) -> FillState;
}
impl<T, const S: usize, L: LenType> GetFillState for Vec<T, S, L> {
    fn fill_state(&self) -> FillState {
        match (self.is_empty(), self.is_full()) {
            (true,false) => FillState::Empty,
            (false,true) => FillState::Full,
            (false, false) => FillState::Partial,
            (true,true) => panic!("Can't be empty and full"),
        }
    }
}

#[derive(PartialEq, Eq, PartialOrd, Ord, Debug, Copy, Clone)]
pub struct SequenceId {
    raw: u8,
}
impl SequenceId {
    pub fn reset(&mut self) {
        self.raw = 1;
    }
    pub fn init() -> SequenceId {
        SequenceId { raw: 1 }
    }
    pub fn none() -> SequenceId {
        SequenceId { raw: 0 }
    }
    pub fn is_none(self) -> bool {self.raw == 0}
    pub fn is_some(self) -> bool {self.raw != 0}
    pub fn get_next(&mut self) -> SequenceId {
        // TODO: Verify branchless is faster.
        // branchless programming for
        // if none, stay none, else wrapping add 1->255->1
        let original = self.raw;
        let raw = self.raw;
        let is_some: bool = raw != 0;
        let new = raw.wrapping_add(1);
        let new = new + ((new == 0) as u8);
        
        // if started none, stay none
        self.raw = new * (is_some as u8);
        
        SequenceId { raw: original }
    }
    fn get_n_away(mut self, n: u8) -> SequenceId {
        for _ in 0..n {
            self.get_next();
        }
        self
    }
    pub fn is_within(self, last_received: SequenceId, within: u8) -> bool {
        /*
        let positions_ahead = SequenceId::distance(last_received, self);
        println!("A->B: {positions_ahead}");
        positions_ahead <= within*/

        let end = last_received.get_n_away(within);

        ((self.raw <= end.raw) &
        (self.raw >= last_received.raw) &
        (last_received.raw <= end.raw))
        |
        ((self.raw >= end.raw) &
        (self.raw >= last_received.raw) &
        (last_received.raw > end.raw))
        |
        ((self.raw <= end.raw) &
        (self.raw <= last_received.raw) &
        (last_received.raw > end.raw))
    }
}

impl Codec<()> for SequenceId {
    fn encode(&self, buf: &mut impl EncodeBuffer, _: ()) -> Result<(), EncodeError> {
        self.raw.encode(buf, ())
    }
    fn decode(buf: &mut impl codec::DecodeBuffer, _: ()) -> Result<Self, DecodeError> {
        Ok(Self {raw: u8::decode(buf, ())?})
    }
}


// TODO: Separate local max payload from transports max payload

pub fn build_transport<Reader: Read, Writer: Write, const MAX_PAYLOAD: usize>(
    reader: Reader,
    writer: Writer,
) -> (
    TransportReader<Reader, MAX_PAYLOAD>,
    TransportWriter<Writer, MAX_PAYLOAD>,
    Sender<Vec<u8, MAX_PAYLOAD, u8>>,
    Receiver<Vec<u8, MAX_PAYLOAD, u8>>,
)
where [(); HEADER_SIZE+MAX_PAYLOAD]: {
    // TODO: Does received or ack channels need to be larger to prevent starving the
    // serial read connection.
    let (received, rx) = bounded(3);
    let (tx, to_send) = bounded(3);
    let (ack_tx, ack_rx) = bounded(3);
    let tr = TransportReader::new(reader, ack_tx, received);
    let tw = TransportWriter::new(writer, to_send, ack_rx);
    (tr, tw, tx, rx)
}

const RECV_Q_SIZE: usize = 5;
const RESET_INVALID_BYTE_COUNT: Option<usize> = None;
const RESET_OUT_OF_RANGE_COUNT: usize = 100;

struct RecvErrorProcessor {
    byte_errors: usize,
    last_process_good: bool,
    out_of_range_errs: usize,
}
enum RecvErrorCmd {
    None,
    Reset,
    Request,
}
impl RecvErrorProcessor {
    pub fn new() -> Self {
        Self { byte_errors: 0, last_process_good: true, out_of_range_errs: 0 }
    }
    pub fn byte_error(&mut self) -> RecvErrorCmd {
        self.byte_errors += 1;

        if self.last_process_good {
            self.last_process_good = false;
            return RecvErrorCmd::Request;
        }

        if let Some(count) = RESET_INVALID_BYTE_COUNT {
            if self.byte_errors >= count {
                return RecvErrorCmd::Reset;
            }
        }

        RecvErrorCmd::None
    }
    pub fn good_packet(&mut self) {
        self.last_process_good = true;
        self.byte_errors = 0;
    }
    pub fn good_packet_index(&mut self) {
        self.out_of_range_errs = 0;
    }
    pub fn out_of_range(&mut self) -> RecvErrorCmd {
        self.out_of_range_errs += 1;
        if self.out_of_range_errs >= RESET_OUT_OF_RANGE_COUNT {
            RecvErrorCmd::Reset
        } else {
            RecvErrorCmd::None
        }
    }
    pub fn reset(&mut self) {
        *self = RecvErrorProcessor::new();
    }
}

enum RecvQCmd {
    Ack{acked: SequenceId, to_ack: SequenceId},
    SeqReq(SequenceId),
    None,
}
struct ReceiveQueue<const DATA_SIZE: usize> {
    next_seq_id: SequenceId,
    q: Vec<Packet<DATA_SIZE>, RECV_Q_SIZE>
}

impl<const DATA_SIZE: usize> ReceiveQueue<DATA_SIZE> {
    fn new() -> Self {
        Self { next_seq_id: SequenceId::init(), q: Vec::new() }
    }
    fn reset(&mut self) {
        self.q.clear();
        self.next_seq_id = SequenceId::init();
    }
    fn process_recv(&mut self, pkt: Packet<DATA_SIZE>) -> RecvQCmd {
        if pkt.sequence_id
            .is_within(self.next_seq_id, self.q.capacity() as u8) {
            let ack_id = pkt.ack_id;
            let seq_id = pkt.sequence_id;
            self.q.push(pkt).unwrap();
            RecvQCmd::Ack { acked: ack_id, to_ack: seq_id }
        } else if self.next_seq_id
            .is_within(pkt.sequence_id, self.q.capacity() as u8) {
            // Packet already received recently. The retransmit went out before
            // we could acknowledge the first transmit. Ignore
            RecvQCmd::None
        }else {
            // Request next sequence if we started getting values out of range.
            RecvQCmd::SeqReq(self.next_seq_id)
        }
    }
    fn get_ready_data(&mut self) -> Option<Packet<DATA_SIZE>> {
        for index in 0..self.q.len() {
            if self.q.get(index).is_some_and(|pkt| pkt.sequence_id == self.next_seq_id) {
                self.next_seq_id.get_next();
                return Some(self.q.swap_remove(index))
            }
        }

        None
    }
}

#[derive(PartialEq, Eq)]
enum RxData {
    Ack{acked: SequenceId, to_ack: SequenceId},
    WeRequest(SequenceId),
    TheyRequested(SequenceId),
    WeReset,
    TheyReset,
    Started,
}
pub struct TransportReader<Reader: Read, const DATA_SIZE: usize> {
    reader: Reader,
    ack_tx: Sender<RxData>,
    received: Sender<Vec<u8, DATA_SIZE, u8>>,
    recv_q: ReceiveQueue<DATA_SIZE>,
    err_proc: RecvErrorProcessor,
}
impl<Reader: Read, const DATA_SIZE: usize> TransportReader<Reader, DATA_SIZE> {
    fn new(
        reader: Reader,
        ack_tx: Sender<RxData>,
        received: Sender<Vec<u8, DATA_SIZE, u8>>
    ) -> TransportReader<Reader, DATA_SIZE> {
        TransportReader {
            reader, ack_tx, received, recv_q: ReceiveQueue::new(),
            err_proc: RecvErrorProcessor::new()
        }
    }
    async fn fill_buf<const SIZE: usize>(&mut self, buf: &mut Deque<u8, SIZE>) {
        // TODO: pre-calculate buffer size
        let max_fill = buf.storage_capacity() - buf.len();
        const WORKING_BUF_SIZE: usize = 50;
        let mut working_buf = [0u8; WORKING_BUF_SIZE];
        if let Ok(read) = self.reader.read(&mut working_buf[0..max_fill]).await {
            for item in working_buf.iter().take(read) {
                buf.push_back(*item);
            }
        }
    }
    fn reset(&mut self) {
        self.recv_q.reset();
        self.err_proc.reset();
    }
    async fn process_pkt(&mut self, packet: Packet<DATA_SIZE>) {
        match packet.cmd {
            PacketCmd::Reset => {
                self.reset();
                self.ack_tx.send(RxData::TheyReset).await.unwrap();
            },
            PacketCmd::Start => {
                self.reset();
                self.ack_tx.send(RxData::Started).await.unwrap();
            }
            PacketCmd::Request => {
                self.ack_tx
                    .send(RxData::TheyRequested(packet.sequence_id))
                    .await
                    .unwrap();
            }
            PacketCmd::None => {
                // Only use ack_id, since we don't ack none packets
                self.ack_tx
                    .send(RxData::Ack { acked: packet.ack_id, to_ack: SequenceId::none() })
                    .await
                    .unwrap();
            }
            PacketCmd::Data => {
                match self.recv_q.process_recv(packet) {
                    RecvQCmd::SeqReq(seq_id) => {
                        if let RecvErrorCmd::Reset = self.err_proc.out_of_range() {
                            self.reset();
                            self.ack_tx.send(RxData::WeReset).await.unwrap();
                        }
                        self.ack_tx
                        .send(RxData::WeRequest(seq_id))
                        .await
                        .unwrap();
                    }
                    RecvQCmd::Ack { acked, to_ack } => {
                        self.err_proc.good_packet_index();
                        self.ack_tx
                            .send(RxData::Ack { acked, to_ack })
                            .await
                            .unwrap();
                    }
                    RecvQCmd::None => {
                        // No action necessary
                    }
                }
                while let Some(pkt) = self.recv_q.get_ready_data() {
                    self.received.send(pkt.data).await.unwrap();
                }
            }
        }
    }
    pub async fn run(&mut self) -> ! 
    where [(); HEADER_SIZE + DATA_SIZE]: {
        let mut buf = Deque::<_, { HEADER_SIZE + DATA_SIZE }>::new();
        loop {
            self.fill_buf(&mut buf).await;
            let mut static_view = buf.get_static_view();
            match Packet::decode(&mut static_view, ()) {
                Ok(packet) => {
                    self.err_proc.good_packet();
                    static_view.commit();
                    self.process_pkt(packet).await;
                },
                Err(DecodeError::Incomplete) => continue,
                Err(DecodeError::Invalid) => {
                    match self.err_proc.byte_error() {
                        RecvErrorCmd::None => (),
                        RecvErrorCmd::Reset => {
                            self.reset();
                            self.ack_tx.send(RxData::WeReset).await.unwrap();
                        },
                        RecvErrorCmd::Request => {
                            self.ack_tx.send(RxData::WeRequest(self.recv_q.next_seq_id)).await.unwrap();
                        },
                    }
                    buf.pop_front();
                    continue;
                }
            };
        }
    }
}


const SEND_Q_SIZE: usize = 5;
struct WriteQueue<const DATA_SIZE: usize> {
    q: Vec<PacketInfo<DATA_SIZE>, SEND_Q_SIZE>,
}
impl<const DATA_SIZE: usize> WriteQueue<DATA_SIZE> {
    fn new() -> Self {
        Self { q: Vec::new() }
    }
    fn clear(&mut self) {
        self.q.clear();
    }
    fn fill_state(&self) -> FillState {
        self.q.fill_state()
    }
    fn ack(&mut self, ack_id: SequenceId) {
        // Remove data which was confirmed as sent.
        self.q.retain(|pkt| pkt.pkt.sequence_id != ack_id);
    }
    fn get_mut(&mut self, index: usize) -> Option<&mut PacketInfo<DATA_SIZE>> {
        self.q.get_mut(index)
    }
    fn get_next_to_send(&mut self) -> Option<usize> {
        self.q.iter_mut().enumerate().reduce(|a, b|{
            if a.1.retry < b.1.retry {
                a
            } else {
                b
            }
        }).map(|pair|pair.0)
    }
    fn add(&mut self, to_add: PacketInfo<DATA_SIZE>) -> usize {
        self.q.push(to_add).expect("Fill state checked before calling");
        self.q.len() - 1 // index of last element
    }
    fn index_from_id(&self, seq_id: SequenceId) -> Option<usize> {
        for (index, item) in self.q.iter().enumerate() {
            if item.pkt.sequence_id == seq_id {return Some(index)}
        }

        None
    }
}

#[derive(Debug)]
struct PacketInfo<const DATA_SIZE: usize> {
    pkt: Packet<DATA_SIZE>,
    retry: Instant
}
pub struct TransportWriter<Writer: Write, const DATA_SIZE: usize> {
    writer: Writer,
    to_send: Receiver<Vec<u8, DATA_SIZE, u8>>,
    ack_rx: Receiver<RxData>,
    write_buf: Deque<u8, 100>,
    tx_q: WriteQueue<DATA_SIZE>,
    to_ack: Vec<SequenceId, 10>,
    current_id: SequenceId,
}

impl<Writer: Write, const DATA_SIZE: usize> TransportWriter<Writer, DATA_SIZE> 
where [(); HEADER_SIZE+DATA_SIZE]: {
    fn new(
        writer: Writer,
        to_send: Receiver<Vec<u8, DATA_SIZE, u8>>,
        ack_rx: Receiver<RxData>
    ) -> TransportWriter<Writer, DATA_SIZE> {
        TransportWriter {
            writer, write_buf: Deque::new(),
            to_send, ack_rx,
            tx_q: WriteQueue::new(),
            to_ack: Vec::new(),
            current_id: SequenceId::init()
        }
    }
    async fn write_index(&mut self, index: usize) {
        let mut working_buf = [0u8; HEADER_SIZE+DATA_SIZE];
        let mut static_buf = StaticBuffer::new(&mut working_buf);
        let pkt = &self.tx_q.get_mut(index).expect("Can only call write_tx with valid packet").pkt;
        println!("Write index: {index} {pkt:?}");
        pkt.encode(&mut static_buf, ())
            .expect("Must have enough space, and be valid packet");
        let len = static_buf.get_encoded_len();
        self.writer
            .write_all(&mut working_buf[0..len])
            .await
            .expect("Must be writeable")
    }
    async fn write(&mut self, pkt: &Packet<DATA_SIZE>) {
        let mut working_buf = [0u8; HEADER_SIZE+DATA_SIZE];
        let mut static_buf = StaticBuffer::new(&mut working_buf);
        pkt.encode(&mut static_buf, ())
            .expect("Must have enough space, and be valid packet");
        let len = static_buf.get_encoded_len();
        self.writer
            .write_all(&mut working_buf[0..len])
            .await
            .expect("Must be writeable");
        println!("Write: {:?}", pkt);
    }
    // Should only be called with self.rx_pkt as None
    async fn process_rx_data(&mut self, mut pkt: RxData) {
        if self.to_ack.is_full() {panic!("Must not be full before process rx is called")}
        match &mut pkt {
            RxData::Ack { acked, to_ack } => {
                self.tx_q.ack(*acked);
                if to_ack.is_some() {
                    self.to_ack.push(*to_ack).expect("Already confirmed size");
                }
            }
            RxData::WeRequest(id) => {
                println!("We didn't receive \'{:?}\' request to send again", id);
                self.write(&Packet::request(*id)).await
            }
            RxData::TheyRequested(id) => {
                println!("They didn't receive \'{:?}\' we are sending again", id);
                if let Some(index) = self.tx_q.index_from_id(*id) {
                    // Resend if reported lost
                    self.write_index(index).await
                } else if *id == self.current_id {
                    // They want the next ID we don't have yet
                    // ignore
                }else {
                    println!("current_id: {:?}", self.current_id);
                    todo!("Can consistency be recovered?");
                }
            }
            RxData::WeReset => {
                println!("Reset Write");
                self.current_id.reset();
                self.to_ack.clear();
                self.tx_q.clear();
                self.process_reset();
            }
            RxData::Started => {
                // Ignore. Processed in WeReset when needed
            }
            RxData::TheyReset => {
                println!("Reset Write");
                self.current_id.reset();
                self.to_ack.clear();
                self.tx_q.clear();
                self.write(&Packet::start()).await;
            }
        }
    }
    async fn process_reset(&mut self) {
        self.write(&Packet::reset()).await;
        loop {
            match select(
                self.ack_rx.recv(),
                Timer::after(Duration::from_millis(100))
            ).await {
                Either::First(pkt) => {
                    let pkt = pkt.expect("Communication must be maintained");
                    if let RxData::TheyReset = pkt {
                        // If we are both in the reset state, ack their reset
                        self.write(&Packet::start()).await
                    }
                    if let RxData::Started = pkt {
                        // Reset Acked, we are now synced
                        return;
                    }
                }
                Either::Second(_) => {
                    self.write(&Packet::reset()).await;
                }
            }
        }
        while self.ack_rx.recv().await.unwrap() != RxData::Started {
            // Wait for packet with Started. Discard everything else.
        }
    }
    fn has_sized_room(&self) -> bool {
        self.write_buf.capacity() - self.write_buf.len() >= DATA_SIZE
    }
    fn has_sendable_data(&self) -> bool {
        ! self.write_buf.is_empty()
    }
    fn create_packet(&mut self) -> usize {
        let mut data = Vec::new();
        for _ in 0..min(DATA_SIZE, self.write_buf.len()) {
            data.push(
                self.write_buf
                        .pop_front()
                        .expect("Data len must be within buffer")
            ).expect("Data must fit in packet")
        }

        let ack = match self.to_ack.pop() {
            Some(ack) => ack,
            None => SequenceId::none(),
        };

        let info = PacketInfo {
            pkt: Packet {
                sequence_id: self.current_id.get_next(),
                ack_id: ack,
                data, cmd: PacketCmd::Data
            }, retry: Self::get_retry_instant()
        };
        self.tx_q.add(info)
    }
    fn get_retry_instant() -> Instant {
        Instant::now() + Duration::from_millis(PACKET_RETRY_TIME)
    }
    pub async fn run(mut self) -> ! {
        // TODO: Does rx packet get taken into account immediately.
        // Sequence invalidated, must start from scratch
        // TODO: Make actual state machine to more easily represent
        // and communicate graph of behavior
        self.process_reset().await;
        loop {
            match (
                self.to_ack.fill_state(),
                self.tx_q.fill_state(),
                self.has_sized_room(),
                self.has_sendable_data()
            ) {
                (_, _, false, false) => {
                    panic!("Can't have no room, and also have no data");
                }
                (_, FillState::Empty | FillState::Partial, _, true) => {
                    // Send packet with possible ack as well
                    let new_index = self.create_packet();
                    self.write_index(new_index).await;
                }
                (FillState::Partial | FillState::Full, _, _, false) => {
                    // Send ack when no data ready
                    let pkt = Packet::ack(
                        self.to_ack.pop().expect("Can't be empty")
                    );
                    self.write(&pkt).await;
                }
                (FillState::Empty, FillState::Empty, true, false) => {
                    // wait for something to do
                    match select(self.ack_rx.recv(), self.to_send.recv()).await {
                        Either::First(rx) => {
                            self.process_rx_data(rx.expect("Must maintain communication")).await;
                        },
                        Either::Second(data) => {
                            let data = data.expect("Must maintain communication");
                            self.write_buf.extend(data);
                        },
                    }
                }
                (FillState::Empty, FillState::Partial | FillState::Full, _, _) => {
                    // Wait for packet retransmit or ack_rx
                    let retransmit_index = self.tx_q.get_next_to_send().unwrap();
                    let retransmit = self.tx_q.get_mut(retransmit_index).unwrap();
                    match select(Timer::at(retransmit.retry), self.ack_rx.recv()).await {
                        Either::First(_) => {
                            self.write_index(retransmit_index).await;
                            // TODO: Can't guarantee same index. Fix this
                            self.tx_q.get_mut(retransmit_index).unwrap().retry = Self::get_retry_instant();
                        },
                        Either::Second(rx_data) => {
                            self.process_rx_data(rx_data.expect("Must maintain communication")).await;
                        },
                    }
                }
                (FillState::Partial, FillState::Full, true, true) => {
                    todo!();
                }
                (FillState::Partial, FillState::Full, false, true) => {
                    todo!();
                }
                (FillState::Full, FillState::Full, _, _) => {
                    // TODO: Can we get stuck in this state? How would we get out?
                    // Can't do anything with full buffers besides wait to send again.
                    todo!("Temp");
                    /*Timer::at(pkt.retry).await;
                    self.write_index().await;
                    self.tx_q.as_mut().expect("matched on exists").retry = Self::get_retry_intant();*/
                }
            }
        }
    }
}

/// Packet(SIZE):
///     magic_id(u8): ?
///     cmd(u8)
///     sequence_id(u8)
///     size(u8?)
///     checksum(u16)
///     checksum(u16)
///     data[SIZE]
///

const HEADER_SIZE: usize = 8;
const CHECKSUM_SIZE: usize = 4;

#[derive(Debug)]
pub enum PacketCmd {
    None, // Used for empty ack
    Data,
    Request,
    Reset, // Got out of sync, and can't fix
    Start,
}

impl Codec<()> for PacketCmd {
    fn encode(&self, buf: &mut impl EncodeBuffer, _: ()) -> Result<(), EncodeError> {
        match self {
            Self::None => 0u8.encode(buf, ()),
            Self::Data => 1u8.encode(buf, ()),
            Self::Request => 2u8.encode(buf, ()),
            Self::Reset => 3u8.encode(buf, ()),
            Self::Start => 4u8.encode(buf, ()),
        }
    }
    fn decode(buf: &mut impl codec::DecodeBuffer, _: ()) -> Result<Self, DecodeError> {
        let cmd = u8::decode(buf, ())?;
        match cmd {
            0 => Ok(Self::None),
            1 => Ok(Self::Data),
            2 => Ok(Self::Request),
            3 => Ok(Self::Reset),
            4 => Ok(Self::Start),
            _ => Err(DecodeError::Invalid),
        }
    }
}

#[derive(Debug)]
pub struct Packet<const DATA_SIZE: usize> {
    sequence_id: SequenceId,
    ack_id: SequenceId,
    data: Vec<u8, DATA_SIZE, u8>,
    cmd: PacketCmd,
}

impl<const DATA_SIZE: usize> Packet<DATA_SIZE> {
    fn new(sequence_id: SequenceId, ack_id: SequenceId, raw: &[u8]) -> Result<Packet<DATA_SIZE>, ()> {
        Ok(Packet {
            sequence_id: sequence_id,
            data: Vec::<u8, DATA_SIZE, u8>::from_slice(raw).map_err(|_| ())?,
            cmd: PacketCmd::Data,
            ack_id
        })
    }
    pub fn ack(ack_id: SequenceId) -> Packet<DATA_SIZE> {
        Packet {
            sequence_id: SequenceId::none(),
            data: Vec::from_slice(&[]).expect("Empty slice always succeeds"),
            cmd: PacketCmd::None, ack_id
        }
    }
    pub fn request(sequence_id: SequenceId) -> Packet<DATA_SIZE> {
        Packet { sequence_id, data: Vec::new(), cmd: PacketCmd::Request, ack_id: SequenceId::none() }
    }
    pub fn reset() -> Packet<DATA_SIZE> {
        Packet { sequence_id: SequenceId::none(), data: Vec::new(), cmd: PacketCmd::Reset, ack_id: SequenceId::none() }
    }
    pub fn start() -> Packet<DATA_SIZE> {
        Packet {
            sequence_id: SequenceId::none(), data: Vec::new(),
            cmd: PacketCmd::Start, ack_id: SequenceId::none()
        }
    }
}

impl<const DATA_SIZE: usize> Codec<()> for Packet<DATA_SIZE> {
    fn encode(&self, buf: &mut impl EncodeBuffer, _: ()) -> Result<(), EncodeError> {
        MAGIC_ID.encode(buf, ())?;
        self.cmd.encode(buf, ())?;
        self.sequence_id.encode(buf, ())?;
        self.ack_id.encode(buf, ())?;
        self.data.encode(buf, SizeContext::U8Len)?;
        // TODO: Checksum
        Ok(())
    }
    fn decode(buf: &mut impl codec::DecodeBuffer, _: ()) -> Result<Self, DecodeError> {
        if u8::decode(buf, ())? != MAGIC_ID {return Err(DecodeError::Invalid);}

        let cmd = PacketCmd::decode(buf, ())?;
        let sequence_id = SequenceId::decode(buf, ())?;
        let ack_id = SequenceId::decode(buf, ())?;
        let payload = Vec::<u8, DATA_SIZE, u8>::decode(buf, SizeContext::U8Len)?;
        Ok(Packet {
            sequence_id,
            ack_id,
            data: payload,
            cmd,
        })
    }
}




