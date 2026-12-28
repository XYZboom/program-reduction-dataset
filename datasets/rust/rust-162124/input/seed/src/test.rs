#![cfg(test)]

use crate::{
    ArcPath, EventBatch, EventKind, Id, Interest, Watcher, WatcherConfigBuilder,
};
use anyhow::{bail, Result};
use enumflags2::BitFlags;
use fxhash::FxHashMap;
use std::{
    path::PathBuf,
    time::{Duration, Instant},
};
use tempfile::TempDir;
use tokio::{fs, sync::mpsc, time::timeout};

const DEFAULT_TIMEOUT: Duration = Duration::from_secs(5);

#[derive(Debug, Clone)]
#[allow(unused)]
pub enum Expectation {
    /// Expect a single event (current "at least" semantics - extras OK)
    Event { watch: &'static str, kind: BitFlags<Interest>, path: &'static str },
    /// Expect an error event on a watch
    Error { watch: &'static str },
}

/// A step in a test sequence
#[derive(Debug, Clone)]
#[allow(unused)]
pub enum Step {
    /// Create a watch with a symbolic name
    Watch { name: &'static str, path: &'static str, interest: BitFlags<Interest> },
    /// Drop a watch by symbolic name
    Unwatch { name: &'static str },
    /// Create a file (parent dirs created automatically)
    CreateFile { path: &'static str },
    /// Create a directory (parent dirs created automatically)
    CreateDir { path: &'static str },
    /// Write content to a file (creates if needed)
    WriteFile { path: &'static str, content: &'static str },
    /// Delete a file
    DeleteFile { path: &'static str },
    /// Delete a directory
    DeleteDir { path: &'static str },
    /// Rename/move a file or directory
    Rename { from: &'static str, to: &'static str },
    /// Sleep for a duration
    Sleep { ms: u64 },
    /// Expect all listed events exist (extras are allowed)
    AtLeast(&'static [Expectation]),
    /// Expect exactly these events and no others
    Exactly(&'static [Expectation]),
    /// Expect exactly the required set, accept the optional set if
    /// it's present, fail if anything else arrives
    ExactlyWithOptional {
        required: &'static [Expectation],
        optional: &'static [Expectation],
    },
    /// Drain any pending events (useful before next action)
    Drain,
    /// Set the watcher's poll batch size (0 disables polling, so the
    /// kernel watch becomes the only signal — used to expose bugs that
    /// the poll backstop would otherwise mask).
    SetPollBatch { n: usize },
}

use Step::*;

struct TestContext {
    _temp_dir: TempDir,
    canonical_path: PathBuf,
    watcher: Watcher,
    rx: mpsc::Receiver<EventBatch>,
    watches: FxHashMap<&'static str, (Id, crate::Watched)>,
    pending_events: Vec<(Id, Interest, ArcPath)>,
    pending_errors: Vec<Id>,
}

impl TestContext {
    async fn new() -> Result<Self> {
        let _temp_dir = TempDir::new()?;
        let canonical_path = _temp_dir.path().canonicalize()?;
        eprintln!("running in {}", canonical_path.display());
        let (tx, rx) = mpsc::channel(100);
        let watcher =
            WatcherConfigBuilder::default().event_handler(tx).build()?.start()?;
        Ok(Self {
            _temp_dir,
            canonical_path,
            watcher,
            rx,
            watches: FxHashMap::default(),
            pending_events: Vec::new(),
            pending_errors: Vec::new(),
        })
    }

    fn resolve_path(&self, path: &str) -> PathBuf {
        self.canonical_path.join(path)
    }

    fn process_batch(&mut self, batch: EventBatch) {
        for (id, event) in batch.iter() {
            match &event.event {
                EventKind::Event(interest) => {
                    for path in event.paths.iter() {
                        self.pending_events.push((*id, *interest, path.clone()));
                    }
                }
                EventKind::Error(_) => {
                    self.pending_errors.push(*id);
                }
            }
        }
    }

    async fn recv_events(&mut self) -> Result<()> {
        let wait = Duration::from_millis(500);
        let ts = Instant::now();
        // Wait for at least one batch
        while let Ok(Some(batch)) = timeout(wait - ts.elapsed(), self.rx.recv()).await {
            self.process_batch(batch);
        }
        Ok(())
    }

    fn find_event(
        &mut self,
        watch_id: Id,
        kind: BitFlags<Interest>,
        path: &PathBuf,
    ) -> Option<usize> {
        self.pending_events.iter().position(|(id, k, p)| {
            *id == watch_id && kind.contains(*k) && p.as_path() == path
        })
    }

    fn find_error(&mut self, watch_id: Id) -> Option<usize> {
        self.pending_errors.iter().position(|id| *id == watch_id)
    }

    async fn wait_for_events(
        &mut self,
        single_pass: bool,
        expectations: &[Expectation],
    ) -> Result<()> {
        let deadline = tokio::time::Instant::now() + DEFAULT_TIMEOUT;
        let mut remaining: Vec<_> = expectations.iter().collect();
        while !remaining.is_empty() {
            self.recv_events().await?;
            remaining.retain(|ex| match ex {
                Expectation::Event { watch, kind, path } => {
                    let watch_id = match self.watches.get(watch) {
                        Some((id, _)) => *id,
                        None => return true,
                    };
                    let full_path = self.resolve_path(path);
                    match self.find_event(watch_id, *kind, &full_path) {
                        Some(idx) => {
                            self.pending_events.remove(idx);
                            false
                        }
                        None => true,
                    }
                }
                Expectation::Error { watch } => {
                    let watch_id = match self.watches.get(watch) {
                        Some((id, _)) => *id,
                        None => return true,
                    };
                    match self.find_error(watch_id) {
                        Some(idx) => {
                            self.pending_errors.remove(idx);
                            false
                        }
                        None => true,
                    }
                }
            });
            if single_pass || remaining.is_empty() {
                break;
            }
            if tokio::time::Instant::now() >= deadline {
                bail!(
                    "timeout waiting for events: {:?}\n\
                     pending events: {:?}\n\
                     pending errors: {:?}",
                    remaining,
                    self.pending_events,
                    self.pending_errors
                );
            }
        }
        Ok(())
    }

    async fn wait_for_exactly(
        &mut self,
        required: &[Expectation],
        optional: &[Expectation],
    ) -> Result<()> {
        self.wait_for_events(false, required).await?;
        if !optional.is_empty() {
            let _ = self.wait_for_events(true, optional).await;
        }

        // Give a moment for any stragglers, then check for extras
        tokio::time::sleep(Duration::from_millis(100)).await;
        self.recv_events().await?;

        if !self.pending_events.is_empty() || !self.pending_errors.is_empty() {
            bail!(
                "unexpected events remaining:\n\
                 pending events: {:?}\n\
                 pending errors: {:?}",
                self.pending_events,
                self.pending_errors
            );
        }
        Ok(())
    }

    async fn run_step(&mut self, step: &Step) -> Result<()> {
        eprintln!("run step {step:?}");
        match step {
            Watch { name, path, interest } => {
                let full_path = self.resolve_path(path);
                let watched = self.watcher.add(ArcPath::from(full_path), *interest)?;
                let id = watched.id();
                self.watches.insert(name, (id, watched));
            }
            Unwatch { name } => {
                if self.watches.remove(name).is_none() {
                    bail!("unknown watch: {name}");
                }
            }
            CreateFile { path } => {
                let full_path = self.resolve_path(path);
                if let Some(parent) = full_path.parent() {
                    fs::create_dir_all(parent).await?;
                }
                fs::write(&full_path, b"").await?;
            }
            CreateDir { path } => {
                let full_path = self.resolve_path(path);
                fs::create_dir_all(&full_path).await?;
            }
            WriteFile { path, content } => {
                let full_path = self.resolve_path(path);
                if let Some(parent) = full_path.parent() {
                    fs::create_dir_all(parent).await?;
                }
                fs::write(&full_path, content.as_bytes()).await?;
            }
            DeleteFile { path } => {
                let full_path = self.resolve_path(path);
                fs::remove_file(&full_path).await?;
            }
            DeleteDir { path } => {
                let full_path = self.resolve_path(path);
                fs::remove_dir_all(&full_path).await?;
            }
            Rename { from, to } => {
                let from_path = self.resolve_path(from);
                let to_path = self.resolve_path(to);
                if let Some(parent) = to_path.parent() {
                    fs::create_dir_all(parent).await?;
                }
                fs::rename(&from_path, &to_path).await?;
            }
            Sleep { ms } => {
                tokio::time::sleep(Duration::from_millis(*ms)).await;
            }
            AtLeast(expectations) => {
                self.wait_for_events(false, expectations).await?;
            }
            Exactly(expectations) => self.wait_for_exactly(expectations, &[]).await?,
            ExactlyWithOptional { required, optional } => {
                self.wait_for_exactly(required, optional).await?
            }
            Drain => {
                // Give events time to arrive, then clear them
                tokio::time::sleep(Duration::from_millis(200)).await;
                self.recv_events().await?;
                self.pending_events.clear();
                self.pending_errors.clear();
            }
            SetPollBatch { n } => {
                self.watcher.set_poll_batch(*n)?;
                // The command is async via the watcher's channel; give the
                // loop a moment to apply it before the next step relies on it.
                tokio::time::sleep(Duration::from_millis(50)).await;
            }
        }
        Ok(())
    }
}

pub async fn run_test(steps: &[Step]) -> Result<()> {
    let _ = env_logger::try_init();
    let mut ctx = TestContext::new().await?;
    for (i, step) in steps.iter().enumerate() {
        ctx.run_step(step)
            .await
            .map_err(|e| anyhow::anyhow!("step {i} ({step:?}): {e}"))?;
    }
    Ok(())
}

// ============================================================================
// Tests
// ============================================================================

macro_rules! ex {
    ($($e:expr),+$(,)?) => {
        &*Box::leak(Box::new([
            $($e),+
        ]))
    }
}

#[tokio::test]
async fn nested_nonexistent() -> Result<()> {
    run_test(&[
        Watch {
            name: "w",
            path: "a/b/c.txt",
            interest: Interest::Established | Interest::Create,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "a/b/c.txt",
        }]),
        // Create parent dirs and file
        CreateFile { path: "a/b/c.txt" },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Create.into(),
            path: "a/b/c.txt",
        }]),
    ])
    .await
}

#[tokio::test]
async fn multiple_watches_same_file() -> Result<()> {
    run_test(&[
        CreateFile { path: "shared.txt" },
        Watch {
            name: "w1",
            path: "shared.txt",
            interest: Interest::Established | Interest::ModifyData | Interest::CreateFile,
        },
        Watch {
            name: "w2",
            path: "shared.txt",
            interest: Interest::Established | Interest::ModifyData | Interest::CreateFile,
        },
        ExactlyWithOptional {
            required: ex![
                Expectation::Event {
                    watch: "w1",
                    kind: Interest::Established.into(),
                    path: "shared.txt",
                },
                Expectation::Event {
                    watch: "w2",
                    kind: Interest::Established.into(),
                    path: "shared.txt",
                },
            ],
            optional: ex![
                Expectation::Event {
                    watch: "w1",
                    kind: Interest::CreateFile.into(),
                    path: "shared.txt",
                },
                Expectation::Event {
                    watch: "w2",
                    kind: Interest::CreateFile.into(),
                    path: "shared.txt",
                },
            ],
        },
        WriteFile { path: "shared.txt", content: "test" },
        ExactlyWithOptional {
            required: ex![
                Expectation::Event {
                    watch: "w1",
                    kind: Interest::Modify
                        | Interest::ModifyData
                        | Interest::ModifyDataContent
                        | Interest::CreateFile,
                    path: "shared.txt"
                },
                Expectation::Event {
                    watch: "w2",
                    kind: Interest::Modify
                        | Interest::ModifyData
                        | Interest::ModifyDataContent
                        | Interest::CreateFile,
                    path: "shared.txt"
                }
            ],
            optional: ex![
                Expectation::Event {
                    watch: "w1",
                    kind: Interest::Modify
                        | Interest::ModifyData
                        | Interest::ModifyDataContent
                        | Interest::CreateFile,
                    path: "shared.txt"
                },
                Expectation::Event {
                    watch: "w2",
                    kind: Interest::Modify
                        | Interest::ModifyData
                        | Interest::ModifyDataContent
                        | Interest::CreateFile,
                    path: "shared.txt"
                }
            ],
        },
    ])
    .await
}

#[tokio::test]
async fn unwatch() -> Result<()> {
    run_test(&[
        CreateFile { path: "file.txt" },
        Watch {
            name: "w",
            path: "file.txt",
            interest: Interest::Established | Interest::Modify,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "file.txt",
        }]),
        Unwatch { name: "w" },
        // give it time to take effect
        Sleep { ms: 200 },
        // Modify after unwatch - no event expected
        WriteFile { path: "file.txt", content: "ignored" },
        Exactly(&[]), // verify no events
    ])
    .await
}

#[tokio::test]
async fn nonexistent_create() -> Result<()> {
    run_test(&[
        // Watch a file that doesn't exist yet
        Watch {
            name: "w",
            path: "test.txt",
            interest: Interest::Established | Interest::Create,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "test.txt",
        }]),
        // Create the file - should get exactly one Create event
        CreateFile { path: "test.txt" },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Create.into(),
            path: "test.txt",
        }]),
    ])
    .await
}

#[tokio::test]
async fn delete_file() -> Result<()> {
    run_test(&[
        CreateFile { path: "test.txt" },
        Watch {
            name: "w",
            path: "test.txt",
            interest: Interest::Established | Interest::Delete,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "test.txt",
        }]),
        // Delete the file - Linux sends DeleteFile
        DeleteFile { path: "test.txt" },
        // Expect DeleteFile plus the error from failed re-watch attempt
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: (Interest::Delete | Interest::DeleteFile).into(),
            path: "test.txt",
        }]),
    ])
    .await
}

#[tokio::test]
async fn existing_file() -> Result<()> {
    run_test(&[
        CreateFile { path: "test.txt" },
        Watch {
            name: "w",
            path: "test.txt",
            interest: Interest::Established | Interest::Modify | Interest::Create,
        },
        ExactlyWithOptional {
            required: ex![Expectation::Event {
                watch: "w",
                kind: Interest::Established.into(),
                path: "test.txt",
            }],
            // fsnotify will sometimes deliver the original create event
            optional: ex![Expectation::Event {
                watch: "w",
                kind: Interest::CreateFile.into(),
                path: "test.txt",
            }],
        },
        WriteFile { path: "test.txt", content: "hello" },
        ExactlyWithOptional {
            required: ex![Expectation::Event {
                watch: "w",
                kind: Interest::Modify
                    | Interest::ModifyData
                    | Interest::ModifyDataContent
                    | Interest::CreateFile
                    | Interest::Create,
                path: "test.txt",
            }],
            // sometimes on linux inotify produces an extra modify
            // event for a single fs::write_all.
            optional: ex![Expectation::Event {
                watch: "w",
                kind: Interest::Modify
                    | Interest::ModifyData
                    | Interest::CreateFile
                    | Interest::Create
                    | Interest::ModifyMetadata,
                path: "test.txt",
            }],
        },
    ])
    .await
}

/// Watch a directory AND a non-existent file inside it.
/// Events should route to the correct watch.
#[tokio::test]
async fn dir_and_nonexistent_child() -> Result<()> {
    run_test(&[
        CreateDir { path: "dir" },
        Watch {
            name: "dir",
            path: "dir",
            interest: Interest::Established | Interest::Create | Interest::Modify,
        },
        Watch {
            name: "file",
            path: "dir/file.txt",
            interest: Interest::Established | Interest::Create,
        },
        Exactly(ex![
            Expectation::Event {
                watch: "dir",
                kind: Interest::Established.into(),
                path: "dir",
            },
            Expectation::Event {
                watch: "file",
                kind: Interest::Established.into(),
                path: "dir/file.txt",
            },
        ]),
        // Create the file - both watches will see it
        CreateFile { path: "dir/file.txt" },
        #[cfg(unix)]
        Exactly(ex![
            Expectation::Event {
                watch: "dir",
                kind: Interest::CreateFile.into(),
                path: "dir/file.txt",
            },
            Expectation::Event {
                watch: "file",
                kind: Interest::Create.into(),
                path: "dir/file.txt",
            },
        ]),
        #[cfg(windows)]
        Exactly(ex![
            Expectation::Event {
                watch: "dir",
                kind: Interest::Create.into(),
                path: "dir/file.txt",
            },
            Expectation::Event {
                watch: "file",
                kind: Interest::Create.into(),
                path: "dir/file.txt",
            },
            Expectation::Event {
                watch: "dir",
                kind: Interest::Create.into(),
                path: "dir/file.txt",
            },
            Expectation::Event {
                watch: "file",
                kind: Interest::Create.into(),
                path: "dir/file.txt",
            },
        ]),
    ])
    .await
}

/// Multiple watches on the same non-existent file.
/// Both should receive Create when it appears.
#[tokio::test]
async fn multiple_watches_nonexistent() -> Result<()> {
    run_test(&[
        Watch {
            name: "w1",
            path: "ghost.txt",
            interest: Interest::Established | Interest::Create,
        },
        Watch {
            name: "w2",
            path: "ghost.txt",
            interest: Interest::Established | Interest::Create,
        },
        Exactly(ex![
            Expectation::Event {
                watch: "w1",
                kind: Interest::Established.into(),
                path: "ghost.txt",
            },
            Expectation::Event {
                watch: "w2",
                kind: Interest::Established.into(),
                path: "ghost.txt",
            },
        ]),
        CreateFile { path: "ghost.txt" },
        #[cfg(unix)]
        Exactly(ex![
            Expectation::Event {
                watch: "w1",
                kind: Interest::Create.into(),
                path: "ghost.txt",
            },
            Expectation::Event {
                watch: "w2",
                kind: Interest::Create.into(),
                path: "ghost.txt",
            },
        ]),
        // for some reason windows sends duplicate creation events
        #[cfg(windows)]
        Exactly(ex![
            Expectation::Event {
                watch: "w1",
                kind: Interest::Create.into(),
                path: "ghost.txt",
            },
            Expectation::Event {
                watch: "w2",
                kind: Interest::Create.into(),
                path: "ghost.txt",
            },
            Expectation::Event {
                watch: "w1",
                kind: Interest::Create.into(),
                path: "ghost.txt",
            },
            Expectation::Event {
                watch: "w2",
                kind: Interest::Create.into(),
                path: "ghost.txt",
            },
        ]),
    ])
    .await
}

/// File appears via rename, not create.
/// Watch should still detect it.
#[tokio::test]
async fn rename_to_watched_path() -> Result<()> {
    run_test(&[
        CreateFile { path: "source.txt" },
        Watch {
            name: "w",
            path: "target.txt",
            interest: Interest::Established | Interest::Create,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "target.txt",
        }]),
        Rename { from: "source.txt", to: "target.txt" },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Create.into(),
            path: "target.txt",
        }]),
    ])
    .await
}

/// Atomic file replacement pattern (common in editors):
/// write to temp file, rename over watched file.
#[tokio::test]
async fn atomic_file_replacement() -> Result<()> {
    run_test(&[
        CreateFile { path: "config.txt" },
        WriteFile { path: "config.txt", content: "v1" },
        Watch {
            name: "w",
            path: "config.txt",
            interest: Interest::Established | Interest::Delete | Interest::ModifyRename,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "config.txt",
        }]),
        // Atomic replacement: write temp, rename over original
        WriteFile { path: "config.txt.tmp", content: "v2" },
        Rename { from: "config.txt.tmp", to: "config.txt" },
        // Linux sees the old file deleted (DeleteFile) when renamed over
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Delete | Interest::DeleteFile | Interest::ModifyRename,
            path: "config.txt",
        }]),
    ])
    .await
}

/// Regression: a watched file must keep firing across *repeated*
/// atomic replacements, not just the first. The atomic-write idiom
/// (write temp + rename-over) gives the file a fresh inode every time,
/// so an inode-based watch that isn't re-armed after a replacement goes
/// silently dead after the first one. `atomic_file_replacement` only
/// exercised a single replace, so it passed while the watch was already
/// dead. This is the exact failure mode that left the id-map daemon
/// serving a stale map after the second enrollment: the first enrollment
/// was caught, every one after it was missed.
#[tokio::test]
async fn repeated_atomic_file_replacement() -> Result<()> {
    // The kind a rename-over delivers on Linux (old inode deleted). A
    // re-arm may additionally emit a synthetic Create; `AtLeast` tolerates
    // that extra, so we only assert the delete-family event arrives.
    const REPLACED: BitFlags<Interest> = enumflags2::make_bitflags!(Interest::{
        Delete | DeleteFile | ModifyRename | Create | CreateFile
    });
    run_test(&[
        CreateFile { path: "config.txt" },
        WriteFile { path: "config.txt", content: "v0" },
        Watch {
            name: "w",
            path: "config.txt",
            interest: Interest::Established
                | Interest::Delete
                | Interest::DeleteFile
                | Interest::ModifyRename
                | Interest::Create,
        },
        Drain, // consume the Established event
        // Replacement #1 — caught even by the buggy code (the dying
        // watch's own delete event).
        WriteFile { path: "config.txt.tmp", content: "v1" },
        Rename { from: "config.txt.tmp", to: "config.txt" },
        AtLeast(ex![Expectation::Event {
            watch: "w",
            kind: REPLACED,
            path: "config.txt",
        }]),
        // Replacement #2 — the regression. The watch must have re-armed
        // on the new inode; the buggy code never sees this one.
        WriteFile { path: "config.txt.tmp", content: "v2" },
        Rename { from: "config.txt.tmp", to: "config.txt" },
        AtLeast(ex![Expectation::Event {
            watch: "w",
            kind: REPLACED,
            path: "config.txt",
        }]),
        // Replacement #3 — confirms it keeps working, not just twice.
        WriteFile { path: "config.txt.tmp", content: "v3" },
        Rename { from: "config.txt.tmp", to: "config.txt" },
        AtLeast(ex![Expectation::Event {
            watch: "w",
            kind: REPLACED,
            path: "config.txt",
        }]),
    ])
    .await
}

/// A PENDING watch (an existing ancestor of a not-yet-present target)
/// must keep working — and must not surface spurious events — when
/// *unrelated* siblings churn under that ancestor. This guards the
/// `!did_exist` half of the `change_status` short-circuit: a pending
/// watch resolves `remove == add` back to its live ancestor on every
/// child create, and re-arming that live watch (instead of eliding)
/// would be needless churn with a narrow window in which the target's
/// establishing event could be lost. The churn itself is silent, so we
/// assert the observable contract: unrelated siblings produce no events,
/// and the target's eventual Create is still delivered.
#[tokio::test]
async fn pending_watch_survives_unrelated_siblings() -> Result<()> {
    run_test(&[
        CreateDir { path: "base" },
        Watch {
            name: "w",
            path: "base/sub/target.txt", // only `base` exists -> pending on `base`
            interest: Interest::Established | Interest::Create,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "base/sub/target.txt",
        }]),
        // Unrelated churn directly under the existing ancestor. None of
        // these advance the target, so the watch must stay quietly armed
        // on `base` and emit nothing.
        CreateFile { path: "base/noise1" },
        CreateFile { path: "base/noise2" },
        CreateDir { path: "base/other" },
        Exactly(&[]),
        // The target's path now materializes; its Create must still fire,
        // proving the ancestor watch was never lost to the churn.
        CreateDir { path: "base/sub" },
        WriteFile { path: "base/sub/target.txt", content: "hi" },
        AtLeast(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Create.into(),
            path: "base/sub/target.txt",
        }]),
    ])
    .await
}

/// Regression (0.1.3): a PENDING watch whose existing ANCESTOR is replaced
/// in place — rmdir + recreate, so the path string is unchanged but the
/// inode is new — must re-arm on the new ancestor inode. The pre-0.1.3
/// guard elided on path-string equality (`!did_exist`), leaving the watch
/// armed on the destroyed old inode and losing the target forever. We run
/// with polling DISABLED so the kernel watch is the only signal (default
/// polling would mask the miss by eventually finding the full path), and
/// keep a grandparent watch alive to deliver the ancestor's recreate event
/// to the otherwise-dead pending watch.
#[tokio::test]
async fn pending_watch_rearms_on_ancestor_replacement() -> Result<()> {
    run_test(&[
        SetPollBatch { n: 0 }, // kernel watch is the ONLY signal
        CreateDir { path: "a" },
        CreateDir { path: "a/b" },
        // Grandparent watch on `a` keeps a's kernel watch alive so the
        // recreate of a/b is delivered to the pending watch below (whose own
        // watch on a/b dies with the rmdir).
        Watch {
            name: "gp",
            path: "a",
            interest: Interest::Established | Interest::Create,
        },
        // Pending watch: a/b/c doesn't exist yet, so it arms on a/b.
        Watch {
            name: "w",
            path: "a/b/c",
            interest: Interest::Established | Interest::Create,
        },
        Drain, // consume Established events
        // Replace the ancestor a/b in place. The rmdir kills w's kernel watch
        // on the old a/b inode; the recreate makes a fresh inode at the same
        // path. The sleep keeps the two from coalescing in the debouncer.
        DeleteDir { path: "a/b" },
        Sleep { ms: 400 },
        CreateDir { path: "a/b" },
        Drain, // gp delivers Create(a/b); under the fix w re-arms on the new inode
        // The target finally appears. With a re-armed watch its Create fires;
        // with the stale (elided) watch it is lost forever — polling is off.
        WriteFile { path: "a/b/c", content: "hi" },
        AtLeast(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Create.into(),
            path: "a/b/c",
        }]),
    ])
    .await
}

/// Delete parent directory, not the watched file directly.
#[tokio::test]
async fn delete_parent_directory() -> Result<()> {
    run_test(&[
        CreateFile { path: "parent/child.txt" },
        Watch {
            name: "w",
            path: "parent/child.txt",
            interest: Interest::Established | Interest::Delete,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "parent/child.txt",
        }]),
        // Delete the parent, which implicitly deletes the child
        DeleteDir { path: "parent" },
        // Should get a delete event for the watched file
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: (Interest::Delete | Interest::DeleteFile).into(),
            path: "parent/child.txt",
        }]),
    ])
    .await
}

/// Rapid create/delete cycles - test for race conditions.
#[tokio::test]
async fn rapid_create_delete_cycles() -> Result<()> {
    run_test(&[
        Watch {
            name: "w",
            path: "ephemeral.txt",
            interest: Interest::Established | Interest::Create | Interest::Delete,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "ephemeral.txt",
        }]),
        // Rapid cycles
        CreateFile { path: "ephemeral.txt" },
        ExactlyWithOptional {
            required: ex![Expectation::Event {
                watch: "w",
                kind: Interest::Create | Interest::CreateFile,
                path: "ephemeral.txt",
            }],
            optional: ex![Expectation::Event {
                watch: "w",
                kind: Interest::Create | Interest::CreateFile,
                path: "ephemeral.txt",
            }],
        },
        DeleteFile { path: "ephemeral.txt" },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Delete | Interest::DeleteFile,
            path: "ephemeral.txt",
        }]),
        CreateFile { path: "ephemeral.txt" },
        ExactlyWithOptional {
            required: ex![Expectation::Event {
                watch: "w",
                kind: Interest::Create | Interest::CreateFile,
                path: "ephemeral.txt",
            }],
            optional: ex![Expectation::Event {
                watch: "w",
                kind: Interest::Create | Interest::CreateFile,
                path: "ephemeral.txt",
            }],
        },
        DeleteFile { path: "ephemeral.txt" },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: (Interest::Delete | Interest::DeleteFile).into(),
            path: "ephemeral.txt",
        }]),
    ])
    .await
}

/// Watch deeply nested non-existent path, create intermediate dirs one at a time.
#[tokio::test]
async fn create_intermediate_dirs_slowly() -> Result<()> {
    run_test(&[
        Watch {
            name: "w",
            path: "a/b/c/d/e.txt",
            interest: Interest::Established | Interest::Create,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "a/b/c/d/e.txt",
        }]),
        // Create directories one at a time
        CreateDir { path: "a" },
        Sleep { ms: 100 },
        CreateDir { path: "a/b" },
        Sleep { ms: 100 },
        CreateDir { path: "a/b/c" },
        Sleep { ms: 100 },
        CreateDir { path: "a/b/c/d" },
        Sleep { ms: 100 },
        // Finally create the file
        CreateFile { path: "a/b/c/d/e.txt" },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Create.into(),
            path: "a/b/c/d/e.txt",
        }]),
    ])
    .await
}

/// Rename a parent directory far up the chain.
/// Watch on /a/b/c/d.txt, rename /a/b to /a/x
#[tokio::test]
#[cfg(unix)]
async fn rename_parent_directory() -> Result<()> {
    run_test(&[
        CreateFile { path: "a/b/c/d.txt" },
        Watch {
            name: "w",
            path: "a/b/c/d.txt",
            interest: Interest::Established | Interest::Delete | Interest::Modify,
        },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Established.into(),
            path: "a/b/c/d.txt",
        }]),
        // Rename parent - the watched path no longer exists!
        Rename { from: "a/b", to: "a/x" },
        // Should see delete since the path is gone
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Delete.into(),
            path: "a/b/c/d.txt",
        }]),
    ])
    .await
}

/// Replace a file with a directory of the same name.
#[tokio::test]
async fn replace_file_with_directory() -> Result<()> {
    run_test(&[
        CreateFile { path: "thing" },
        Watch {
            name: "w",
            path: "thing",
            interest: Interest::Established | Interest::Delete | Interest::Create,
        },
        ExactlyWithOptional {
            required: ex![Expectation::Event {
                watch: "w",
                kind: Interest::Established.into(),
                path: "thing",
            }],
            optional: ex![Expectation::Event {
                watch: "w",
                kind: Interest::CreateFile.into(),
                path: "thing",
            }],
        },
        DeleteFile { path: "thing" },
        Exactly(ex![Expectation::Event {
            watch: "w",
            kind: Interest::Delete | Interest::DeleteFile,
            path: "thing",
        }]),
        // Now create a directory with the same name
        CreateDir { path: "thing" },
        ExactlyWithOptional {
            required: ex![Expectation::Event {
                watch: "w",
                kind: Interest::CreateFolder | Interest::Create,
                path: "thing",
            }],
            optional: ex![Expectation::Event {
                watch: "w",
                kind: Interest::CreateFolder | Interest::Create,
                path: "thing",
            }],
        },
    ])
    .await
}
