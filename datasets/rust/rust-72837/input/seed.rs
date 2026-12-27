use futures::future::FutureExt;

#[derive(PartialEq, PartialOrd, Clone)]
pub struct Data(f64);
impl Data {
	fn new(value: f64) -> Self {
		Data(value)
	}
	fn zero() -> Self {
		Data(0.)
	}
	fn one() -> Self {
		Data(1.)
	}
}

impl Eq for Data {}
impl Ord for Data {
	fn cmp(&self, other: &Self) -> std::cmp::Ordering {
		unimplemented!()
	}
}

impl std::iter::Sum for Data {
   fn sum<I>(iter: I) -> Self where I: std::iter::Iterator {
	unimplemented!()
   }
}

impl std::iter::Product for Data {
   fn product<I>(iter: I) -> Self where I: std::iter::Iterator { 
        unimplemented!()
   }
}

pub async fn compute_dag() {

// Compute values
	let node_0 = async {
		//No dependencies


		let result : Data = Data::new(0.24974409970844924);
		result
	}.shared();
	let node_1 = async {
		let node_0 = node_0.clone().await;


		let result : Data = [node_0].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_2 = async {
		let node_1 = node_1.clone().await;


		let result : Data = [node_1].iter().cloned().sum();
		result
	}.shared();
	let node_3 = async {
		let node_1 = node_1.clone().await;


		let result : Data = [node_1].iter().cloned().sum();
		result
	}.shared();
	let node_4 = async {
		let node_3 = node_3.clone().await;


		let result : Data = [node_3].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_5 = async {
		let node_3 = node_3.clone().await;


		let result : Data = [node_3].iter().cloned().sum();
		result
	}.shared();
	let node_6 = async {
		//No dependencies


		let result : Data = Data::zero();
		result
	}.shared();
	let node_7 = async {
		let node_0 = node_0.clone().await;
		let node_4 = node_4.clone().await;
		let node_6 = node_6.clone().await;


		let result : Data = [node_0, node_4, node_6].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_8 = async {
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_5 = node_5.clone().await;


		let result : Data = [node_1, node_2, node_3, node_5].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_9 = async {
		let node_3 = node_3.clone().await;
		let node_8 = node_8.clone().await;


		let result : Data = [node_3, node_8].iter().cloned().sum();
		result
	}.shared();
	let node_10 = async {
		let node_0 = node_0.clone().await;
		let node_8 = node_8.clone().await;
		let node_9 = node_9.clone().await;


		let result : Data = [node_0, node_8, node_9].iter().cloned().max().unwrap();
		result
	}.shared();


	let node_11 = async {
		//No dependencies


		let result : Data = Data::new(0.8900611698693826);
		result
	}.shared();
	let node_12 = async {
		let node_1 = node_1.clone().await;


		let result : Data = [node_1].iter().cloned().product();
		result
	}.shared();
	let node_13 = async {
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_9 = node_9.clone().await;
		let node_12 = node_12.clone().await;


		let result : Data = [node_1, node_2, node_4, node_5, node_6, node_7, node_9, node_12].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_14 = async {
		let node_0 = node_0.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_8 = node_8.clone().await;


		let result : Data = [node_0, node_6, node_7, node_8].iter().cloned().product();
		result
	}.shared();
	let node_15 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_10 = node_10.clone().await;


		let result : Data = [node_0, node_1, node_3, node_4, node_5, node_6, node_8, node_10].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_16 = async {
		let node_0 = node_0.clone().await;
		let node_3 = node_3.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_8 = node_8.clone().await;
		let node_11 = node_11.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;


		let result : Data = [node_0, node_3, node_5, node_6, node_7, node_8, node_11, node_13, node_14, node_15].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_17 = async {
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;


		let result : Data = [node_1, node_2, node_3, node_4, node_6, node_8, node_10, node_11, node_12, node_13, node_14, node_15].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_18 = async {
		let node_3 = node_3.clone().await;
		let node_6 = node_6.clone().await;


		let result : Data = [node_3, node_6].iter().cloned().sum();
		result
	}.shared();
	let node_19 = async {
		let node_5 = node_5.clone().await;


		let result : Data = [node_5].iter().cloned().min().unwrap();
		result
	}.shared();

	let node_20 = async {
		//No dependencies


		let result : Data = Data::new(0.24504995799252272);
		result
	}.shared();
	let node_21 = async {
		//No dependencies


		let result : Data = Data::one();
		result
	}.shared();
	let node_22 = async {
		let node_3 = node_3.clone().await;
		let node_7 = node_7.clone().await;
		let node_10 = node_10.clone().await;
		let node_13 = node_13.clone().await;
		let node_15 = node_15.clone().await;
		let node_21 = node_21.clone().await;


		let result : Data = [node_3, node_7, node_10, node_13, node_15, node_21].iter().cloned().product();
		result
	}.shared();
	let node_23 = async {
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_17 = node_17.clone().await;
		let node_19 = node_19.clone().await;
		let node_21 = node_21.clone().await;


		let result : Data = [node_1, node_2, node_5, node_6, node_10, node_11, node_12, node_14, node_15, node_17, node_19, node_21].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_24 = async {
		//No dependencies


		let result : Data = Data::new(0.4843813426405468);
		result
	}.shared();
	let node_25 = async {
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_9 = node_9.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_21 = node_21.clone().await;


		let result : Data = [node_5, node_6, node_9, node_13, node_14, node_15, node_16, node_21].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_26 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_9 = node_9.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_19 = node_19.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;


		let result : Data = [node_0, node_1, node_2, node_3, node_4, node_5, node_6, node_7, node_9, node_11, node_12, node_14, node_15, node_19, node_24, node_25].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_27 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_7 = node_7.clone().await;
		let node_9 = node_9.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_16 = node_16.clone().await;
		let node_18 = node_18.clone().await;
		let node_20 = node_20.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;


		let result : Data = [node_0, node_1, node_2, node_3, node_4, node_5, node_7, node_9, node_12, node_13, node_14, node_16, node_18, node_20, node_21, node_22, node_23, node_24, node_25].iter().cloned().sum();
		result
	}.shared();
	let node_28 = async {
		//No dependencies


		let result : Data = Data::new(0.9922682618376901);
		result
	}.shared();
	let node_29 = async {
		let node_0 = node_0.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_10 = node_10.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_15 = node_15.clone().await;
		let node_18 = node_18.clone().await;
		let node_19 = node_19.clone().await;
		let node_20 = node_20.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_24 = node_24.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;


		let result : Data = [node_0, node_3, node_4, node_5, node_6, node_7, node_10, node_12, node_13, node_15, node_18, node_19, node_20, node_21, node_22, node_24, node_27, node_28].iter().cloned().product();
		result
	}.shared();
	let node_30 = async {
		let node_2 = node_2.clone().await;
		let node_4 = node_4.clone().await;
		let node_10 = node_10.clone().await;
		let node_13 = node_13.clone().await;
		let node_18 = node_18.clone().await;
		let node_21 = node_21.clone().await;


		let result : Data = [node_2, node_4, node_10, node_13, node_18, node_21].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_31 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_18 = node_18.clone().await;
		let node_19 = node_19.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_29 = node_29.clone().await;


		let result : Data = [node_0, node_1, node_2, node_5, node_6, node_12, node_13, node_14, node_15, node_16, node_18, node_19, node_21, node_22, node_24, node_25, node_26, node_29].iter().cloned().product();
		result
	}.shared();
	let node_32 = async {
		let node_16 = node_16.clone().await;
		let node_22 = node_22.clone().await;


		let result : Data = [node_16, node_22].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_33 = async {
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_5 = node_5.clone().await;
		let node_7 = node_7.clone().await;
		let node_10 = node_10.clone().await;
		let node_24 = node_24.clone().await;
		let node_26 = node_26.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;


		let result : Data = [node_1, node_2, node_3, node_5, node_7, node_10, node_24, node_26, node_28, node_29].iter().cloned().sum();
		result
	}.shared();
	let node_34 = async {
		//No dependencies


		let result : Data = Data::new(0.295895746616071);
		result
	}.shared();
	let node_35 = async {
		let node_6 = node_6.clone().await;
		let node_9 = node_9.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_15 = node_15.clone().await;
		let node_18 = node_18.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;


		let result : Data = [node_6, node_9, node_10, node_11, node_12, node_15, node_18, node_21, node_22, node_24, node_25, node_29, node_30, node_31, node_32, node_33].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_36 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_4 = node_4.clone().await;
		let node_8 = node_8.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_17 = node_17.clone().await;
		let node_18 = node_18.clone().await;
		let node_20 = node_20.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;


		let result : Data = [node_0, node_1, node_2, node_4, node_8, node_10, node_11, node_12, node_17, node_18, node_20, node_22, node_23, node_29, node_30, node_32, node_33].iter().cloned().product();
		result
	}.shared();
	let node_37 = async {
		//No dependencies


		let result : Data = Data::new(0.16325540901957192);
		result
	}.shared();
	let node_38 = async {
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_10 = node_10.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_17 = node_17.clone().await;
		let node_18 = node_18.clone().await;
		let node_21 = node_21.clone().await;
		let node_23 = node_23.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;
		let node_34 = node_34.clone().await;
		let node_37 = node_37.clone().await;


		let result : Data = [node_1, node_2, node_5, node_6, node_7, node_10, node_13, node_14, node_15, node_16, node_17, node_18, node_21, node_23, node_30, node_31, node_32, node_33, node_34, node_37].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_39 = async {
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_16 = node_16.clone().await;
		let node_18 = node_18.clone().await;
		let node_20 = node_20.clone().await;
		let node_22 = node_22.clone().await;
		let node_25 = node_25.clone().await;
		let node_27 = node_27.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_33 = node_33.clone().await;
		let node_35 = node_35.clone().await;
		let node_38 = node_38.clone().await;


		let result : Data = [node_3, node_4, node_5, node_6, node_8, node_12, node_13, node_14, node_16, node_18, node_20, node_22, node_25, node_27, node_29, node_30, node_31, node_33, node_35, node_38].iter().cloned().max().unwrap();
		result
	}.shared();

	let node_40 = async {
		let node_2 = node_2.clone().await;
		let node_18 = node_18.clone().await;
		let node_23 = node_23.clone().await;


		let result : Data = [node_2, node_18, node_23].iter().cloned().sum();
		result
	}.shared();
	let node_41 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_8 = node_8.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_18 = node_18.clone().await;
		let node_23 = node_23.clone().await;
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_30 = node_30.clone().await;
		let node_35 = node_35.clone().await;
		let node_37 = node_37.clone().await;
		let node_39 = node_39.clone().await;
		let node_40 = node_40.clone().await;


		let result : Data = [node_0, node_1, node_6, node_7, node_8, node_15, node_16, node_18, node_23, node_25, node_26, node_30, node_35, node_37, node_39, node_40].iter().cloned().min().unwrap();
		result
	}.shared();


	/*
	let node_42 = async {
		let node_0 = node_0.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_8 = node_8.clone().await;
		let node_10 = node_10.clone().await;
		let node_12 = node_12.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_19 = node_19.clone().await;
		let node_20 = node_20.clone().await;
		let node_22 = node_22.clone().await;
		let node_27 = node_27.clone().await;
		let node_29 = node_29.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;
		let node_36 = node_36.clone().await;
		let node_37 = node_37.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;


		let result : Data = [node_0, node_5, node_6, node_7, node_8, node_10, node_12, node_14, node_15, node_19, node_20, node_22, node_27, node_29, node_32, node_33, node_36, node_37, node_38, node_39].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_43 = async {
		let node_6 = node_6.clone().await;
		let node_19 = node_19.clone().await;
		let node_26 = node_26.clone().await;
		let node_27 = node_27.clone().await;


		let result : Data = [node_6, node_19, node_26, node_27].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_44 = async {
		let node_6 = node_6.clone().await;
		let node_13 = node_13.clone().await;
		let node_43 = node_43.clone().await;


		let result : Data = [node_6, node_13, node_43].iter().cloned().sum();
		result
	}.shared();
	let node_45 = async {
		//No dependencies


		let result : Data = Data::zero();
		result
	}.shared();
	let node_46 = async {
		let node_6 = node_6.clone().await;
		let node_18 = node_18.clone().await;
		let node_31 = node_31.clone().await;
		let node_37 = node_37.clone().await;
		let node_38 = node_38.clone().await;
		let node_44 = node_44.clone().await;


		let result : Data = [node_6, node_18, node_31, node_37, node_38, node_44].iter().cloned().product();
		result
	}.shared();
	let node_47 = async {
		let node_0 = node_0.clone().await;
		let node_9 = node_9.clone().await;
		let node_12 = node_12.clone().await;
		let node_16 = node_16.clone().await;
		let node_27 = node_27.clone().await;
		let node_36 = node_36.clone().await;
		let node_39 = node_39.clone().await;
		let node_40 = node_40.clone().await;
		let node_43 = node_43.clone().await;
		let node_46 = node_46.clone().await;


		let result : Data = [node_0, node_9, node_12, node_16, node_27, node_36, node_39, node_40, node_43, node_46].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_48 = async {
		let node_0 = node_0.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_16 = node_16.clone().await;
		let node_18 = node_18.clone().await;
		let node_19 = node_19.clone().await;
		let node_20 = node_20.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;
		let node_27 = node_27.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_33 = node_33.clone().await;
		let node_37 = node_37.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;
		let node_40 = node_40.clone().await;
		let node_42 = node_42.clone().await;
		let node_43 = node_43.clone().await;
		let node_46 = node_46.clone().await;


		let result : Data = [node_0, node_3, node_4, node_6, node_8, node_12, node_13, node_14, node_16, node_18, node_19, node_20, node_21, node_22, node_23, node_24, node_25, node_27, node_29, node_30, node_33, node_37, node_38, node_39, node_40, node_42, node_43, node_46].iter().cloned().product();
		result
	}.shared();
	let node_49 = async {
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_8 = node_8.clone().await;
		let node_11 = node_11.clone().await;
		let node_13 = node_13.clone().await;
		let node_18 = node_18.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_24 = node_24.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_40 = node_40.clone().await;
		let node_42 = node_42.clone().await;


		let result : Data = [node_3, node_4, node_5, node_8, node_11, node_13, node_18, node_21, node_22, node_23, node_24, node_27, node_28, node_40, node_42].iter().cloned().sum();
		result
	}.shared();
	let node_50 = async {
		let node_7 = node_7.clone().await;
		let node_10 = node_10.clone().await;
		let node_15 = node_15.clone().await;
		let node_17 = node_17.clone().await;
		let node_18 = node_18.clone().await;
		let node_26 = node_26.clone().await;
		let node_28 = node_28.clone().await;
		let node_30 = node_30.clone().await;
		let node_32 = node_32.clone().await;
		let node_36 = node_36.clone().await;
		let node_41 = node_41.clone().await;
		let node_46 = node_46.clone().await;
		let node_47 = node_47.clone().await;


		let result : Data = [node_7, node_10, node_15, node_17, node_18, node_26, node_28, node_30, node_32, node_36, node_41, node_46, node_47].iter().cloned().sum();
		result
	}.shared();
	let node_51 = async {
		//No dependencies


		let result : Data = Data::new(0.33903573721400626);
		result
	}.shared();
	let node_52 = async {
		let node_0 = node_0.clone().await;
		let node_7 = node_7.clone().await;
		let node_9 = node_9.clone().await;
		let node_26 = node_26.clone().await;
		let node_30 = node_30.clone().await;
		let node_35 = node_35.clone().await;
		let node_36 = node_36.clone().await;
		let node_40 = node_40.clone().await;
		let node_43 = node_43.clone().await;
		let node_45 = node_45.clone().await;


		let result : Data = [node_0, node_7, node_9, node_26, node_30, node_35, node_36, node_40, node_43, node_45].iter().cloned().product();
		result
	}.shared();
	let node_53 = async {
		let node_5 = node_5.clone().await;
		let node_11 = node_11.clone().await;
		let node_20 = node_20.clone().await;
		let node_23 = node_23.clone().await;
		let node_38 = node_38.clone().await;
		let node_43 = node_43.clone().await;


		let result : Data = [node_5, node_11, node_20, node_23, node_38, node_43].iter().cloned().sum();
		result
	}.shared();
	let node_54 = async {
		//No dependencies


		let result : Data = Data::zero();
		result
	}.shared();
	let node_55 = async {
		//No dependencies


		let result : Data = Data::new(0.013654911612900555);
		result
	}.shared();
	let node_56 = async {
		let node_1 = node_1.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_9 = node_9.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_16 = node_16.clone().await;
		let node_17 = node_17.clone().await;
		let node_18 = node_18.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;
		let node_27 = node_27.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_35 = node_35.clone().await;
		let node_37 = node_37.clone().await;
		let node_39 = node_39.clone().await;
		let node_40 = node_40.clone().await;
		let node_42 = node_42.clone().await;
		let node_43 = node_43.clone().await;
		let node_44 = node_44.clone().await;
		let node_52 = node_52.clone().await;
		let node_54 = node_54.clone().await;
		let node_55 = node_55.clone().await;


		let result : Data = [node_1, node_3, node_4, node_5, node_6, node_8, node_9, node_10, node_11, node_12, node_13, node_16, node_17, node_18, node_24, node_25, node_27, node_30, node_31, node_35, node_37, node_39, node_40, node_42, node_43, node_44, node_52, node_54, node_55].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_57 = async {
		let node_3 = node_3.clone().await;
		let node_15 = node_15.clone().await;
		let node_23 = node_23.clone().await;
		let node_31 = node_31.clone().await;
		let node_36 = node_36.clone().await;
		let node_37 = node_37.clone().await;
		let node_44 = node_44.clone().await;
		let node_45 = node_45.clone().await;
		let node_50 = node_50.clone().await;


		let result : Data = [node_3, node_15, node_23, node_31, node_36, node_37, node_44, node_45, node_50].iter().cloned().product();
		result
	}.shared();
	let node_58 = async {
		let node_1 = node_1.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_7 = node_7.clone().await;
		let node_9 = node_9.clone().await;
		let node_10 = node_10.clone().await;
		let node_13 = node_13.clone().await;
		let node_17 = node_17.clone().await;
		let node_19 = node_19.clone().await;
		let node_20 = node_20.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_24 = node_24.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_34 = node_34.clone().await;
		let node_36 = node_36.clone().await;
		let node_40 = node_40.clone().await;
		let node_44 = node_44.clone().await;
		let node_46 = node_46.clone().await;
		let node_47 = node_47.clone().await;
		let node_48 = node_48.clone().await;
		let node_49 = node_49.clone().await;
		let node_56 = node_56.clone().await;
		let node_57 = node_57.clone().await;


		let result : Data = [node_1, node_3, node_4, node_7, node_9, node_10, node_13, node_17, node_19, node_20, node_21, node_22, node_23, node_24, node_30, node_31, node_34, node_36, node_40, node_44, node_46, node_47, node_48, node_49, node_56, node_57].iter().cloned().product();
		result
	}.shared();
	let node_59 = async {
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_39 = node_39.clone().await;
		let node_47 = node_47.clone().await;


		let result : Data = [node_25, node_26, node_29, node_30, node_34, node_35, node_39, node_47].iter().cloned().sum();
		result
	}.shared();
	let node_60 = async {
		//No dependencies


		let result : Data = Data::new(0.6356599171115498);
		result
	}.shared();
	let node_61 = async {
		let node_2 = node_2.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_9 = node_9.clone().await;
		let node_13 = node_13.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_20 = node_20.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_26 = node_26.clone().await;
		let node_28 = node_28.clone().await;
		let node_36 = node_36.clone().await;
		let node_37 = node_37.clone().await;
		let node_45 = node_45.clone().await;
		let node_52 = node_52.clone().await;
		let node_60 = node_60.clone().await;


		let result : Data = [node_2, node_6, node_7, node_9, node_13, node_15, node_16, node_20, node_21, node_22, node_26, node_28, node_36, node_37, node_45, node_52, node_60].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_62 = async {
		let node_1 = node_1.clone().await;
		let node_5 = node_5.clone().await;
		let node_7 = node_7.clone().await;
		let node_8 = node_8.clone().await;
		let node_15 = node_15.clone().await;
		let node_18 = node_18.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_25 = node_25.clone().await;
		let node_28 = node_28.clone().await;
		let node_31 = node_31.clone().await;
		let node_34 = node_34.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;
		let node_43 = node_43.clone().await;
		let node_45 = node_45.clone().await;
		let node_47 = node_47.clone().await;
		let node_48 = node_48.clone().await;
		let node_50 = node_50.clone().await;
		let node_51 = node_51.clone().await;
		let node_52 = node_52.clone().await;
		let node_57 = node_57.clone().await;
		let node_59 = node_59.clone().await;
		let node_61 = node_61.clone().await;


		let result : Data = [node_1, node_5, node_7, node_8, node_15, node_18, node_21, node_22, node_25, node_28, node_31, node_34, node_38, node_39, node_43, node_45, node_47, node_48, node_50, node_51, node_52, node_57, node_59, node_61].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_63 = async {
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_17 = node_17.clone().await;
		let node_18 = node_18.clone().await;
		let node_23 = node_23.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_28 = node_28.clone().await;
		let node_31 = node_31.clone().await;
		let node_36 = node_36.clone().await;
		let node_39 = node_39.clone().await;
		let node_41 = node_41.clone().await;
		let node_44 = node_44.clone().await;
		let node_47 = node_47.clone().await;
		let node_48 = node_48.clone().await;
		let node_49 = node_49.clone().await;
		let node_51 = node_51.clone().await;
		let node_52 = node_52.clone().await;
		let node_53 = node_53.clone().await;
		let node_57 = node_57.clone().await;
		let node_58 = node_58.clone().await;
		let node_60 = node_60.clone().await;


		let result : Data = [node_5, node_6, node_12, node_13, node_14, node_17, node_18, node_23, node_24, node_25, node_26, node_28, node_31, node_36, node_39, node_41, node_44, node_47, node_48, node_49, node_51, node_52, node_53, node_57, node_58, node_60].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_64 = async {
		let node_39 = node_39.clone().await;
		let node_42 = node_42.clone().await;
		let node_48 = node_48.clone().await;
		let node_50 = node_50.clone().await;
		let node_54 = node_54.clone().await;
		let node_61 = node_61.clone().await;


		let result : Data = [node_39, node_42, node_48, node_50, node_54, node_61].iter().cloned().sum();
		result
	}.shared();
	let node_65 = async {
		let node_5 = node_5.clone().await;
		let node_7 = node_7.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_16 = node_16.clone().await;
		let node_20 = node_20.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_25 = node_25.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_36 = node_36.clone().await;
		let node_40 = node_40.clone().await;
		let node_47 = node_47.clone().await;
		let node_48 = node_48.clone().await;
		let node_56 = node_56.clone().await;
		let node_61 = node_61.clone().await;
		let node_62 = node_62.clone().await;


		let result : Data = [node_5, node_7, node_10, node_11, node_16, node_20, node_21, node_22, node_25, node_29, node_30, node_34, node_35, node_36, node_40, node_47, node_48, node_56, node_61, node_62].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_66 = async {
		let node_9 = node_9.clone().await;
		let node_14 = node_14.clone().await;
		let node_19 = node_19.clone().await;
		let node_26 = node_26.clone().await;
		let node_42 = node_42.clone().await;
		let node_52 = node_52.clone().await;
		let node_55 = node_55.clone().await;
		let node_65 = node_65.clone().await;


		let result : Data = [node_9, node_14, node_19, node_26, node_42, node_52, node_55, node_65].iter().cloned().product();
		result
	}.shared();
	let node_67 = async {
		let node_1 = node_1.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_8 = node_8.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_19 = node_19.clone().await;
		let node_22 = node_22.clone().await;
		let node_26 = node_26.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_31 = node_31.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;
		let node_35 = node_35.clone().await;
		let node_36 = node_36.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;
		let node_40 = node_40.clone().await;
		let node_41 = node_41.clone().await;
		let node_43 = node_43.clone().await;
		let node_44 = node_44.clone().await;
		let node_45 = node_45.clone().await;
		let node_48 = node_48.clone().await;
		let node_49 = node_49.clone().await;
		let node_50 = node_50.clone().await;
		let node_51 = node_51.clone().await;
		let node_52 = node_52.clone().await;
		let node_58 = node_58.clone().await;
		let node_60 = node_60.clone().await;
		let node_62 = node_62.clone().await;
		let node_63 = node_63.clone().await;
		let node_64 = node_64.clone().await;
		let node_65 = node_65.clone().await;


		let result : Data = [node_1, node_3, node_4, node_8, node_11, node_12, node_13, node_14, node_15, node_16, node_19, node_22, node_26, node_27, node_28, node_29, node_31, node_32, node_33, node_35, node_36, node_38, node_39, node_40, node_41, node_43, node_44, node_45, node_48, node_49, node_50, node_51, node_52, node_58, node_60, node_62, node_63, node_64, node_65].iter().cloned().sum();
		result
	}.shared();
	let node_68 = async {
		let node_1 = node_1.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_9 = node_9.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_17 = node_17.clone().await;
		let node_18 = node_18.clone().await;
		let node_20 = node_20.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_26 = node_26.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_31 = node_31.clone().await;
		let node_36 = node_36.clone().await;
		let node_37 = node_37.clone().await;
		let node_40 = node_40.clone().await;
		let node_44 = node_44.clone().await;
		let node_48 = node_48.clone().await;
		let node_49 = node_49.clone().await;
		let node_53 = node_53.clone().await;
		let node_55 = node_55.clone().await;
		let node_57 = node_57.clone().await;
		let node_59 = node_59.clone().await;
		let node_62 = node_62.clone().await;
		let node_67 = node_67.clone().await;


		let result : Data = [node_1, node_3, node_4, node_6, node_8, node_9, node_12, node_13, node_17, node_18, node_20, node_22, node_23, node_26, node_28, node_29, node_31, node_36, node_37, node_40, node_44, node_48, node_49, node_53, node_55, node_57, node_59, node_62, node_67].iter().cloned().sum();
		result
	}.shared();

	let node_69 = async {
		let node_0 = node_0.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_7 = node_7.clone().await;
		let node_8 = node_8.clone().await;
		let node_9 = node_9.clone().await;
		let node_10 = node_10.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_17 = node_17.clone().await;
		let node_20 = node_20.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;
		let node_34 = node_34.clone().await;
		let node_37 = node_37.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;
		let node_40 = node_40.clone().await;
		let node_43 = node_43.clone().await;
		let node_44 = node_44.clone().await;
		let node_46 = node_46.clone().await;
		let node_48 = node_48.clone().await;
		let node_50 = node_50.clone().await;
		let node_51 = node_51.clone().await;
		let node_52 = node_52.clone().await;
		let node_53 = node_53.clone().await;
		let node_57 = node_57.clone().await;
		let node_58 = node_58.clone().await;
		let node_61 = node_61.clone().await;
		let node_65 = node_65.clone().await;
		let node_66 = node_66.clone().await;


		let result : Data = [node_0, node_4, node_5, node_7, node_8, node_9, node_10, node_12, node_13, node_15, node_16, node_17, node_20, node_22, node_23, node_24, node_25, node_26, node_28, node_29, node_30, node_32, node_33, node_34, node_37, node_38, node_39, node_40, node_43, node_44, node_46, node_48, node_50, node_51, node_52, node_53, node_57, node_58, node_61, node_65, node_66].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_70 = async {
		//No dependencies


		let result : Data = Data::new(0.2172826926933984);
		result
	}.shared();
	let node_71 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_16 = node_16.clone().await;
		let node_18 = node_18.clone().await;
		let node_19 = node_19.clone().await;
		let node_20 = node_20.clone().await;
		let node_21 = node_21.clone().await;
		let node_23 = node_23.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_37 = node_37.clone().await;
		let node_40 = node_40.clone().await;
		let node_41 = node_41.clone().await;
		let node_44 = node_44.clone().await;
		let node_48 = node_48.clone().await;
		let node_49 = node_49.clone().await;
		let node_56 = node_56.clone().await;
		let node_59 = node_59.clone().await;
		let node_62 = node_62.clone().await;
		let node_63 = node_63.clone().await;
		let node_67 = node_67.clone().await;
		let node_68 = node_68.clone().await;
		let node_69 = node_69.clone().await;
		let node_70 = node_70.clone().await;


		let result : Data = [node_0, node_1, node_2, node_3, node_10, node_11, node_16, node_18, node_19, node_20, node_21, node_23, node_24, node_25, node_28, node_29, node_30, node_31, node_37, node_40, node_41, node_44, node_48, node_49, node_56, node_59, node_62, node_63, node_67, node_68, node_69, node_70].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_72 = async {
		let node_13 = node_13.clone().await;
		let node_26 = node_26.clone().await;
		let node_28 = node_28.clone().await;
		let node_35 = node_35.clone().await;
		let node_50 = node_50.clone().await;
		let node_58 = node_58.clone().await;
		let node_60 = node_60.clone().await;
		let node_66 = node_66.clone().await;
		let node_67 = node_67.clone().await;
		let node_71 = node_71.clone().await;


		let result : Data = [node_13, node_26, node_28, node_35, node_50, node_58, node_60, node_66, node_67, node_71].iter().cloned().product();
		result
	}.shared();
	let node_73 = async {
		let node_7 = node_7.clone().await;
		let node_16 = node_16.clone().await;
		let node_21 = node_21.clone().await;
		let node_25 = node_25.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;
		let node_38 = node_38.clone().await;
		let node_47 = node_47.clone().await;
		let node_51 = node_51.clone().await;
		let node_56 = node_56.clone().await;
		let node_57 = node_57.clone().await;
		let node_63 = node_63.clone().await;
		let node_66 = node_66.clone().await;
		let node_71 = node_71.clone().await;


		let result : Data = [node_7, node_16, node_21, node_25, node_32, node_33, node_38, node_47, node_51, node_56, node_57, node_63, node_66, node_71].iter().cloned().sum();
		result
	}.shared();
	let node_74 = async {
		let node_6 = node_6.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_15 = node_15.clone().await;
		let node_17 = node_17.clone().await;
		let node_19 = node_19.clone().await;
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_33 = node_33.clone().await;
		let node_34 = node_34.clone().await;
		let node_37 = node_37.clone().await;
		let node_40 = node_40.clone().await;
		let node_45 = node_45.clone().await;
		let node_52 = node_52.clone().await;
		let node_59 = node_59.clone().await;
		let node_60 = node_60.clone().await;
		let node_71 = node_71.clone().await;
		let node_72 = node_72.clone().await;


		let result : Data = [node_6, node_10, node_11, node_15, node_17, node_19, node_25, node_26, node_29, node_30, node_31, node_33, node_34, node_37, node_40, node_45, node_52, node_59, node_60, node_71, node_72].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_75 = async {
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_7 = node_7.clone().await;
		let node_17 = node_17.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_26 = node_26.clone().await;
		let node_32 = node_32.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_41 = node_41.clone().await;
		let node_44 = node_44.clone().await;
		let node_46 = node_46.clone().await;
		let node_48 = node_48.clone().await;
		let node_50 = node_50.clone().await;
		let node_55 = node_55.clone().await;
		let node_57 = node_57.clone().await;
		let node_63 = node_63.clone().await;
		let node_66 = node_66.clone().await;
		let node_74 = node_74.clone().await;


		let result : Data = [node_4, node_5, node_7, node_17, node_21, node_22, node_26, node_32, node_34, node_35, node_41, node_44, node_46, node_48, node_50, node_55, node_57, node_63, node_66, node_74].iter().cloned().product();
		result
	}.shared();
	let node_76 = async {
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_7 = node_7.clone().await;
		let node_8 = node_8.clone().await;
		let node_9 = node_9.clone().await;
		let node_11 = node_11.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_17 = node_17.clone().await;
		let node_18 = node_18.clone().await;
		let node_21 = node_21.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_37 = node_37.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;
		let node_40 = node_40.clone().await;
		let node_45 = node_45.clone().await;
		let node_46 = node_46.clone().await;
		let node_47 = node_47.clone().await;
		let node_50 = node_50.clone().await;
		let node_51 = node_51.clone().await;
		let node_52 = node_52.clone().await;
		let node_54 = node_54.clone().await;
		let node_55 = node_55.clone().await;
		let node_56 = node_56.clone().await;
		let node_59 = node_59.clone().await;
		let node_61 = node_61.clone().await;
		let node_62 = node_62.clone().await;
		let node_63 = node_63.clone().await;
		let node_64 = node_64.clone().await;
		let node_65 = node_65.clone().await;
		let node_66 = node_66.clone().await;
		let node_67 = node_67.clone().await;
		let node_68 = node_68.clone().await;
		let node_69 = node_69.clone().await;
		let node_70 = node_70.clone().await;
		let node_71 = node_71.clone().await;
		let node_73 = node_73.clone().await;
		let node_74 = node_74.clone().await;
		let node_75 = node_75.clone().await;


		let result : Data = [node_4, node_5, node_7, node_8, node_9, node_11, node_13, node_14, node_17, node_18, node_21, node_28, node_29, node_30, node_31, node_37, node_38, node_39, node_40, node_45, node_46, node_47, node_50, node_51, node_52, node_54, node_55, node_56, node_59, node_61, node_62, node_63, node_64, node_65, node_66, node_67, node_68, node_69, node_70, node_71, node_73, node_74, node_75].iter().cloned().sum();
		result
	}.shared();
	let node_77 = async {
		//No dependencies


		let result : Data = Data::new(0.6421954161381782);
		result
	}.shared();
	let node_78 = async {
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_8 = node_8.clone().await;
		let node_11 = node_11.clone().await;
		let node_16 = node_16.clone().await;
		let node_18 = node_18.clone().await;
		let node_19 = node_19.clone().await;
		let node_22 = node_22.clone().await;
		let node_26 = node_26.clone().await;
		let node_31 = node_31.clone().await;
		let node_33 = node_33.clone().await;
		let node_35 = node_35.clone().await;
		let node_40 = node_40.clone().await;
		let node_44 = node_44.clone().await;
		let node_55 = node_55.clone().await;
		let node_56 = node_56.clone().await;
		let node_62 = node_62.clone().await;
		let node_70 = node_70.clone().await;
		let node_71 = node_71.clone().await;


		let result : Data = [node_4, node_5, node_8, node_11, node_16, node_18, node_19, node_22, node_26, node_31, node_33, node_35, node_40, node_44, node_55, node_56, node_62, node_70, node_71].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_79 = async {
		let node_0 = node_0.clone().await;
		let node_2 = node_2.clone().await;
		let node_4 = node_4.clone().await;
		let node_6 = node_6.clone().await;
		let node_10 = node_10.clone().await;
		let node_12 = node_12.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_18 = node_18.clone().await;
		let node_19 = node_19.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_26 = node_26.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_30 = node_30.clone().await;
		let node_33 = node_33.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_39 = node_39.clone().await;
		let node_40 = node_40.clone().await;
		let node_41 = node_41.clone().await;
		let node_43 = node_43.clone().await;
		let node_48 = node_48.clone().await;
		let node_49 = node_49.clone().await;
		let node_50 = node_50.clone().await;
		let node_51 = node_51.clone().await;
		let node_52 = node_52.clone().await;
		let node_59 = node_59.clone().await;
		let node_63 = node_63.clone().await;
		let node_64 = node_64.clone().await;
		let node_65 = node_65.clone().await;
		let node_68 = node_68.clone().await;
		let node_69 = node_69.clone().await;
		let node_73 = node_73.clone().await;
		let node_74 = node_74.clone().await;
		let node_75 = node_75.clone().await;


		let result : Data = [node_0, node_2, node_4, node_6, node_10, node_12, node_14, node_15, node_16, node_18, node_19, node_21, node_22, node_26, node_27, node_28, node_30, node_33, node_34, node_35, node_39, node_40, node_41, node_43, node_48, node_49, node_50, node_51, node_52, node_59, node_63, node_64, node_65, node_68, node_69, node_73, node_74, node_75].iter().cloned().sum();
		result
	}.shared();
	let node_80 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_9 = node_9.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_16 = node_16.clone().await;
		let node_20 = node_20.clone().await;
		let node_26 = node_26.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_36 = node_36.clone().await;
		let node_37 = node_37.clone().await;
		let node_38 = node_38.clone().await;
		let node_42 = node_42.clone().await;
		let node_46 = node_46.clone().await;
		let node_48 = node_48.clone().await;
		let node_49 = node_49.clone().await;
		let node_52 = node_52.clone().await;
		let node_53 = node_53.clone().await;
		let node_54 = node_54.clone().await;
		let node_56 = node_56.clone().await;
		let node_57 = node_57.clone().await;
		let node_61 = node_61.clone().await;
		let node_63 = node_63.clone().await;
		let node_64 = node_64.clone().await;
		let node_65 = node_65.clone().await;
		let node_67 = node_67.clone().await;
		let node_68 = node_68.clone().await;
		let node_70 = node_70.clone().await;
		let node_71 = node_71.clone().await;
		let node_72 = node_72.clone().await;
		let node_73 = node_73.clone().await;
		let node_74 = node_74.clone().await;
		let node_75 = node_75.clone().await;
		let node_79 = node_79.clone().await;


		let result : Data = [node_0, node_1, node_2, node_4, node_5, node_6, node_7, node_9, node_11, node_12, node_13, node_14, node_16, node_20, node_26, node_29, node_30, node_31, node_34, node_35, node_36, node_37, node_38, node_42, node_46, node_48, node_49, node_52, node_53, node_54, node_56, node_57, node_61, node_63, node_64, node_65, node_67, node_68, node_70, node_71, node_72, node_73, node_74, node_75, node_79].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_81 = async {
		let node_0 = node_0.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_9 = node_9.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_19 = node_19.clone().await;
		let node_23 = node_23.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_31 = node_31.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;
		let node_40 = node_40.clone().await;
		let node_42 = node_42.clone().await;
		let node_44 = node_44.clone().await;
		let node_47 = node_47.clone().await;
		let node_48 = node_48.clone().await;
		let node_53 = node_53.clone().await;
		let node_54 = node_54.clone().await;
		let node_56 = node_56.clone().await;
		let node_57 = node_57.clone().await;
		let node_61 = node_61.clone().await;
		let node_64 = node_64.clone().await;
		let node_65 = node_65.clone().await;
		let node_67 = node_67.clone().await;
		let node_69 = node_69.clone().await;
		let node_70 = node_70.clone().await;
		let node_71 = node_71.clone().await;
		let node_73 = node_73.clone().await;
		let node_79 = node_79.clone().await;


		let result : Data = [node_0, node_6, node_8, node_9, node_12, node_13, node_14, node_15, node_19, node_23, node_24, node_25, node_26, node_28, node_29, node_31, node_34, node_35, node_38, node_39, node_40, node_42, node_44, node_47, node_48, node_53, node_54, node_56, node_57, node_61, node_64, node_65, node_67, node_69, node_70, node_71, node_73, node_79].iter().cloned().product();
		result
	}.shared();
	let node_82 = async {
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_19 = node_19.clone().await;
		let node_20 = node_20.clone().await;
		let node_22 = node_22.clone().await;
		let node_24 = node_24.clone().await;
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_33 = node_33.clone().await;
		let node_35 = node_35.clone().await;
		let node_38 = node_38.clone().await;
		let node_41 = node_41.clone().await;
		let node_43 = node_43.clone().await;
		let node_46 = node_46.clone().await;
		let node_48 = node_48.clone().await;
		let node_49 = node_49.clone().await;
		let node_51 = node_51.clone().await;
		let node_54 = node_54.clone().await;
		let node_55 = node_55.clone().await;
		let node_58 = node_58.clone().await;
		let node_59 = node_59.clone().await;
		let node_60 = node_60.clone().await;
		let node_61 = node_61.clone().await;
		let node_62 = node_62.clone().await;
		let node_63 = node_63.clone().await;
		let node_64 = node_64.clone().await;
		let node_66 = node_66.clone().await;
		let node_68 = node_68.clone().await;
		let node_70 = node_70.clone().await;
		let node_71 = node_71.clone().await;
		let node_72 = node_72.clone().await;
		let node_73 = node_73.clone().await;
		let node_74 = node_74.clone().await;
		let node_76 = node_76.clone().await;
		let node_77 = node_77.clone().await;


		let result : Data = [node_3, node_4, node_6, node_8, node_10, node_11, node_12, node_15, node_16, node_19, node_20, node_22, node_24, node_25, node_26, node_27, node_28, node_30, node_31, node_33, node_35, node_38, node_41, node_43, node_46, node_48, node_49, node_51, node_54, node_55, node_58, node_59, node_60, node_61, node_62, node_63, node_64, node_66, node_68, node_70, node_71, node_72, node_73, node_74, node_76, node_77].iter().cloned().sum();
		result
	}.shared();
	let node_83 = async {
		let node_1 = node_1.clone().await;
		let node_3 = node_3.clone().await;
		let node_8 = node_8.clone().await;
		let node_14 = node_14.clone().await;
		let node_32 = node_32.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_36 = node_36.clone().await;
		let node_37 = node_37.clone().await;
		let node_40 = node_40.clone().await;
		let node_43 = node_43.clone().await;
		let node_46 = node_46.clone().await;
		let node_47 = node_47.clone().await;
		let node_51 = node_51.clone().await;
		let node_52 = node_52.clone().await;
		let node_53 = node_53.clone().await;
		let node_54 = node_54.clone().await;
		let node_56 = node_56.clone().await;
		let node_60 = node_60.clone().await;
		let node_62 = node_62.clone().await;
		let node_64 = node_64.clone().await;
		let node_66 = node_66.clone().await;
		let node_69 = node_69.clone().await;
		let node_70 = node_70.clone().await;
		let node_75 = node_75.clone().await;
		let node_76 = node_76.clone().await;
		let node_78 = node_78.clone().await;
		let node_79 = node_79.clone().await;
		let node_81 = node_81.clone().await;


		let result : Data = [node_1, node_3, node_8, node_14, node_32, node_34, node_35, node_36, node_37, node_40, node_43, node_46, node_47, node_51, node_52, node_53, node_54, node_56, node_60, node_62, node_64, node_66, node_69, node_70, node_75, node_76, node_78, node_79, node_81].iter().cloned().product();
		result
	}.shared();
	let node_84 = async {
		let node_1 = node_1.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_16 = node_16.clone().await;
		let node_17 = node_17.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_25 = node_25.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_31 = node_31.clone().await;
		let node_32 = node_32.clone().await;
		let node_37 = node_37.clone().await;
		let node_40 = node_40.clone().await;
		let node_45 = node_45.clone().await;
		let node_47 = node_47.clone().await;
		let node_48 = node_48.clone().await;
		let node_50 = node_50.clone().await;
		let node_54 = node_54.clone().await;
		let node_55 = node_55.clone().await;
		let node_59 = node_59.clone().await;
		let node_60 = node_60.clone().await;
		let node_62 = node_62.clone().await;
		let node_63 = node_63.clone().await;
		let node_68 = node_68.clone().await;
		let node_69 = node_69.clone().await;
		let node_70 = node_70.clone().await;
		let node_79 = node_79.clone().await;
		let node_80 = node_80.clone().await;
		let node_81 = node_81.clone().await;
		let node_82 = node_82.clone().await;
		let node_83 = node_83.clone().await;


		let result : Data = [node_1, node_6, node_7, node_10, node_11, node_12, node_16, node_17, node_22, node_23, node_25, node_27, node_28, node_29, node_31, node_32, node_37, node_40, node_45, node_47, node_48, node_50, node_54, node_55, node_59, node_60, node_62, node_63, node_68, node_69, node_70, node_79, node_80, node_81, node_82, node_83].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_85 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_9 = node_9.clone().await;
		let node_14 = node_14.clone().await;
		let node_21 = node_21.clone().await;
		let node_29 = node_29.clone().await;
		let node_35 = node_35.clone().await;
		let node_56 = node_56.clone().await;
		let node_58 = node_58.clone().await;
		let node_59 = node_59.clone().await;
		let node_65 = node_65.clone().await;
		let node_72 = node_72.clone().await;
		let node_74 = node_74.clone().await;
		let node_75 = node_75.clone().await;
		let node_77 = node_77.clone().await;
		let node_80 = node_80.clone().await;
		let node_81 = node_81.clone().await;


		let result : Data = [node_0, node_1, node_2, node_9, node_14, node_21, node_29, node_35, node_56, node_58, node_59, node_65, node_72, node_74, node_75, node_77, node_80, node_81].iter().cloned().sum();
		result
	}.shared();
	let node_86 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_7 = node_7.clone().await;
		let node_8 = node_8.clone().await;
		let node_9 = node_9.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_14 = node_14.clone().await;
		let node_16 = node_16.clone().await;
		let node_19 = node_19.clone().await;
		let node_20 = node_20.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_26 = node_26.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;
		let node_43 = node_43.clone().await;
		let node_47 = node_47.clone().await;
		let node_48 = node_48.clone().await;
		let node_49 = node_49.clone().await;
		let node_50 = node_50.clone().await;
		let node_51 = node_51.clone().await;
		let node_54 = node_54.clone().await;
		let node_55 = node_55.clone().await;
		let node_56 = node_56.clone().await;
		let node_57 = node_57.clone().await;
		let node_58 = node_58.clone().await;
		let node_59 = node_59.clone().await;
		let node_60 = node_60.clone().await;
		let node_61 = node_61.clone().await;
		let node_63 = node_63.clone().await;
		let node_64 = node_64.clone().await;
		let node_65 = node_65.clone().await;
		let node_66 = node_66.clone().await;
		let node_67 = node_67.clone().await;
		let node_68 = node_68.clone().await;
		let node_69 = node_69.clone().await;
		let node_70 = node_70.clone().await;
		let node_71 = node_71.clone().await;
		let node_72 = node_72.clone().await;
		let node_73 = node_73.clone().await;
		let node_75 = node_75.clone().await;
		let node_77 = node_77.clone().await;
		let node_78 = node_78.clone().await;
		let node_80 = node_80.clone().await;
		let node_81 = node_81.clone().await;
		let node_82 = node_82.clone().await;
		let node_83 = node_83.clone().await;
		let node_84 = node_84.clone().await;
		let node_85 = node_85.clone().await;


		let result : Data = [node_0, node_1, node_2, node_3, node_4, node_5, node_6, node_7, node_8, node_9, node_10, node_11, node_12, node_14, node_16, node_19, node_20, node_21, node_22, node_26, node_27, node_28, node_29, node_30, node_32, node_33, node_38, node_39, node_43, node_47, node_48, node_49, node_50, node_51, node_54, node_55, node_56, node_57, node_58, node_59, node_60, node_61, node_63, node_64, node_65, node_66, node_67, node_68, node_69, node_70, node_71, node_72, node_73, node_75, node_77, node_78, node_80, node_81, node_82, node_83, node_84, node_85].iter().cloned().product();
		result
	}.shared();
	let node_87 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_9 = node_9.clone().await;
		let node_11 = node_11.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_16 = node_16.clone().await;
		let node_17 = node_17.clone().await;
		let node_21 = node_21.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_32 = node_32.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_42 = node_42.clone().await;
		let node_44 = node_44.clone().await;
		let node_45 = node_45.clone().await;
		let node_46 = node_46.clone().await;
		let node_47 = node_47.clone().await;
		let node_48 = node_48.clone().await;
		let node_51 = node_51.clone().await;
		let node_53 = node_53.clone().await;
		let node_54 = node_54.clone().await;
		let node_55 = node_55.clone().await;
		let node_56 = node_56.clone().await;
		let node_57 = node_57.clone().await;
		let node_60 = node_60.clone().await;
		let node_61 = node_61.clone().await;
		let node_64 = node_64.clone().await;
		let node_65 = node_65.clone().await;
		let node_68 = node_68.clone().await;
		let node_69 = node_69.clone().await;
		let node_70 = node_70.clone().await;
		let node_71 = node_71.clone().await;
		let node_72 = node_72.clone().await;
		let node_74 = node_74.clone().await;
		let node_76 = node_76.clone().await;
		let node_77 = node_77.clone().await;
		let node_80 = node_80.clone().await;
		let node_81 = node_81.clone().await;
		let node_82 = node_82.clone().await;
		let node_83 = node_83.clone().await;
		let node_85 = node_85.clone().await;


		let result : Data = [node_0, node_1, node_2, node_3, node_5, node_6, node_9, node_11, node_13, node_14, node_15, node_16, node_17, node_21, node_22, node_23, node_25, node_26, node_27, node_28, node_29, node_32, node_34, node_35, node_42, node_44, node_45, node_46, node_47, node_48, node_51, node_53, node_54, node_55, node_56, node_57, node_60, node_61, node_64, node_65, node_68, node_69, node_70, node_71, node_72, node_74, node_76, node_77, node_80, node_81, node_82, node_83, node_85].iter().cloned().max().unwrap();
		result
	}.shared();

	let node_88 = async {
		//No dependencies


		let result : Data = Data::new(0.45433525633747296);
		result
	}.shared();
	let node_89 = async {
		let node_59 = node_59.clone().await;
		let node_63 = node_63.clone().await;
		let node_65 = node_65.clone().await;
		let node_66 = node_66.clone().await;
		let node_67 = node_67.clone().await;
		let node_86 = node_86.clone().await;


		let result : Data = [node_59, node_63, node_65, node_66, node_67, node_86].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_90 = async {
		let node_1 = node_1.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_16 = node_16.clone().await;
		let node_24 = node_24.clone().await;
		let node_26 = node_26.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_33 = node_33.clone().await;
		let node_34 = node_34.clone().await;
		let node_41 = node_41.clone().await;
		let node_46 = node_46.clone().await;
		let node_48 = node_48.clone().await;
		let node_55 = node_55.clone().await;
		let node_56 = node_56.clone().await;
		let node_57 = node_57.clone().await;
		let node_58 = node_58.clone().await;
		let node_63 = node_63.clone().await;
		let node_65 = node_65.clone().await;
		let node_69 = node_69.clone().await;
		let node_71 = node_71.clone().await;
		let node_73 = node_73.clone().await;
		let node_81 = node_81.clone().await;
		let node_84 = node_84.clone().await;
		let node_86 = node_86.clone().await;
		let node_89 = node_89.clone().await;


		let result : Data = [node_1, node_6, node_8, node_16, node_24, node_26, node_28, node_29, node_33, node_34, node_41, node_46, node_48, node_55, node_56, node_57, node_58, node_63, node_65, node_69, node_71, node_73, node_81, node_84, node_86, node_89].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_91 = async {
		//No dependencies


		let result : Data = Data::new(0.9384973871984157);
		result
	}.shared();
	let node_92 = async {
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_10 = node_10.clone().await;
		let node_12 = node_12.clone().await;
		let node_14 = node_14.clone().await;
		let node_17 = node_17.clone().await;
		let node_19 = node_19.clone().await;
		let node_22 = node_22.clone().await;
		let node_26 = node_26.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_37 = node_37.clone().await;
		let node_39 = node_39.clone().await;
		let node_41 = node_41.clone().await;
		let node_43 = node_43.clone().await;
		let node_44 = node_44.clone().await;
		let node_45 = node_45.clone().await;
		let node_48 = node_48.clone().await;
		let node_54 = node_54.clone().await;
		let node_55 = node_55.clone().await;
		let node_56 = node_56.clone().await;
		let node_57 = node_57.clone().await;
		let node_58 = node_58.clone().await;
		let node_61 = node_61.clone().await;
		let node_62 = node_62.clone().await;
		let node_63 = node_63.clone().await;
		let node_65 = node_65.clone().await;
		let node_66 = node_66.clone().await;
		let node_68 = node_68.clone().await;
		let node_69 = node_69.clone().await;
		let node_70 = node_70.clone().await;
		let node_72 = node_72.clone().await;
		let node_79 = node_79.clone().await;
		let node_81 = node_81.clone().await;
		let node_82 = node_82.clone().await;
		let node_83 = node_83.clone().await;
		let node_85 = node_85.clone().await;
		let node_86 = node_86.clone().await;


		let result : Data = [node_2, node_3, node_10, node_12, node_14, node_17, node_19, node_22, node_26, node_27, node_28, node_30, node_31, node_32, node_33, node_34, node_35, node_37, node_39, node_41, node_43, node_44, node_45, node_48, node_54, node_55, node_56, node_57, node_58, node_61, node_62, node_63, node_65, node_66, node_68, node_69, node_70, node_72, node_79, node_81, node_82, node_83, node_85, node_86].iter().cloned().max().unwrap();
		result
	}.shared();
	let node_93 = async {
		let node_0 = node_0.clone().await;
		let node_1 = node_1.clone().await;
		let node_2 = node_2.clone().await;
		let node_3 = node_3.clone().await;
		let node_4 = node_4.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_9 = node_9.clone().await;
		let node_11 = node_11.clone().await;
		let node_13 = node_13.clone().await;
		let node_15 = node_15.clone().await;
		let node_17 = node_17.clone().await;
		let node_18 = node_18.clone().await;
		let node_21 = node_21.clone().await;
		let node_24 = node_24.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_31 = node_31.clone().await;
		let node_32 = node_32.clone().await;
		let node_33 = node_33.clone().await;
		let node_34 = node_34.clone().await;
		let node_38 = node_38.clone().await;
		let node_41 = node_41.clone().await;
		let node_46 = node_46.clone().await;
		let node_47 = node_47.clone().await;
		let node_52 = node_52.clone().await;
		let node_55 = node_55.clone().await;
		let node_57 = node_57.clone().await;
		let node_58 = node_58.clone().await;
		let node_59 = node_59.clone().await;
		let node_60 = node_60.clone().await;
		let node_62 = node_62.clone().await;
		let node_63 = node_63.clone().await;
		let node_64 = node_64.clone().await;
		let node_65 = node_65.clone().await;
		let node_67 = node_67.clone().await;
		let node_68 = node_68.clone().await;
		let node_69 = node_69.clone().await;
		let node_71 = node_71.clone().await;
		let node_73 = node_73.clone().await;
		let node_74 = node_74.clone().await;
		let node_75 = node_75.clone().await;
		let node_79 = node_79.clone().await;
		let node_81 = node_81.clone().await;
		let node_83 = node_83.clone().await;
		let node_85 = node_85.clone().await;
		let node_86 = node_86.clone().await;
		let node_87 = node_87.clone().await;
		let node_88 = node_88.clone().await;
		let node_89 = node_89.clone().await;
		let node_90 = node_90.clone().await;
		let node_92 = node_92.clone().await;


		let result : Data = [node_0, node_1, node_2, node_3, node_4, node_5, node_6, node_8, node_9, node_11, node_13, node_15, node_17, node_18, node_21, node_24, node_27, node_28, node_29, node_30, node_31, node_32, node_33, node_34, node_38, node_41, node_46, node_47, node_52, node_55, node_57, node_58, node_59, node_60, node_62, node_63, node_64, node_65, node_67, node_68, node_69, node_71, node_73, node_74, node_75, node_79, node_81, node_83, node_85, node_86, node_87, node_88, node_89, node_90, node_92].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_94 = async {
		let node_3 = node_3.clone().await;
		let node_5 = node_5.clone().await;
		let node_6 = node_6.clone().await;
		let node_9 = node_9.clone().await;
		let node_11 = node_11.clone().await;
		let node_12 = node_12.clone().await;
		let node_13 = node_13.clone().await;
		let node_14 = node_14.clone().await;
		let node_21 = node_21.clone().await;
		let node_23 = node_23.clone().await;
		let node_25 = node_25.clone().await;
		let node_26 = node_26.clone().await;
		let node_27 = node_27.clone().await;
		let node_28 = node_28.clone().await;
		let node_29 = node_29.clone().await;
		let node_30 = node_30.clone().await;
		let node_34 = node_34.clone().await;
		let node_36 = node_36.clone().await;
		let node_37 = node_37.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;
		let node_49 = node_49.clone().await;
		let node_52 = node_52.clone().await;
		let node_54 = node_54.clone().await;
		let node_57 = node_57.clone().await;
		let node_59 = node_59.clone().await;
		let node_62 = node_62.clone().await;
		let node_64 = node_64.clone().await;
		let node_65 = node_65.clone().await;
		let node_68 = node_68.clone().await;
		let node_72 = node_72.clone().await;
		let node_74 = node_74.clone().await;
		let node_77 = node_77.clone().await;
		let node_78 = node_78.clone().await;
		let node_80 = node_80.clone().await;
		let node_81 = node_81.clone().await;
		let node_82 = node_82.clone().await;
		let node_85 = node_85.clone().await;
		let node_88 = node_88.clone().await;
		let node_91 = node_91.clone().await;


		let result : Data = [node_3, node_5, node_6, node_9, node_11, node_12, node_13, node_14, node_21, node_23, node_25, node_26, node_27, node_28, node_29, node_30, node_34, node_36, node_37, node_38, node_39, node_49, node_52, node_54, node_57, node_59, node_62, node_64, node_65, node_68, node_72, node_74, node_77, node_78, node_80, node_81, node_82, node_85, node_88, node_91].iter().cloned().sum();
		result
	}.shared();
	let node_95 = async {
		//No dependencies


		let result : Data = Data::zero();
		result
	}.shared();
	let node_96 = async {
		let node_1 = node_1.clone().await;
		let node_3 = node_3.clone().await;
		let node_6 = node_6.clone().await;
		let node_8 = node_8.clone().await;
		let node_14 = node_14.clone().await;
		let node_15 = node_15.clone().await;
		let node_17 = node_17.clone().await;
		let node_22 = node_22.clone().await;
		let node_23 = node_23.clone().await;
		let node_25 = node_25.clone().await;
		let node_27 = node_27.clone().await;
		let node_32 = node_32.clone().await;
		let node_34 = node_34.clone().await;
		let node_35 = node_35.clone().await;
		let node_36 = node_36.clone().await;
		let node_38 = node_38.clone().await;
		let node_40 = node_40.clone().await;
		let node_41 = node_41.clone().await;
		let node_42 = node_42.clone().await;
		let node_44 = node_44.clone().await;
		let node_45 = node_45.clone().await;
		let node_46 = node_46.clone().await;
		let node_51 = node_51.clone().await;
		let node_52 = node_52.clone().await;
		let node_53 = node_53.clone().await;
		let node_55 = node_55.clone().await;
		let node_56 = node_56.clone().await;
		let node_57 = node_57.clone().await;
		let node_59 = node_59.clone().await;
		let node_60 = node_60.clone().await;
		let node_63 = node_63.clone().await;
		let node_66 = node_66.clone().await;
		let node_68 = node_68.clone().await;
		let node_70 = node_70.clone().await;
		let node_72 = node_72.clone().await;
		let node_75 = node_75.clone().await;
		let node_79 = node_79.clone().await;
		let node_82 = node_82.clone().await;
		let node_83 = node_83.clone().await;
		let node_84 = node_84.clone().await;
		let node_87 = node_87.clone().await;
		let node_89 = node_89.clone().await;
		let node_91 = node_91.clone().await;
		let node_95 = node_95.clone().await;


		let result : Data = [node_1, node_3, node_6, node_8, node_14, node_15, node_17, node_22, node_23, node_25, node_27, node_32, node_34, node_35, node_36, node_38, node_40, node_41, node_42, node_44, node_45, node_46, node_51, node_52, node_53, node_55, node_56, node_57, node_59, node_60, node_63, node_66, node_68, node_70, node_72, node_75, node_79, node_82, node_83, node_84, node_87, node_89, node_91, node_95].iter().cloned().sum();
		result
	}.shared();
	let node_97 = async {
		let node_7 = node_7.clone().await;
		let node_13 = node_13.clone().await;
		let node_23 = node_23.clone().await;
		let node_32 = node_32.clone().await;
		let node_38 = node_38.clone().await;
		let node_39 = node_39.clone().await;
		let node_45 = node_45.clone().await;
		let node_51 = node_51.clone().await;
		let node_56 = node_56.clone().await;
		let node_66 = node_66.clone().await;
		let node_68 = node_68.clone().await;
		let node_69 = node_69.clone().await;
		let node_70 = node_70.clone().await;
		let node_71 = node_71.clone().await;
		let node_72 = node_72.clone().await;
		let node_73 = node_73.clone().await;
		let node_76 = node_76.clone().await;
		let node_77 = node_77.clone().await;
		let node_84 = node_84.clone().await;
		let node_90 = node_90.clone().await;
		let node_93 = node_93.clone().await;
		let node_94 = node_94.clone().await;


		let result : Data = [node_7, node_13, node_23, node_32, node_38, node_39, node_45, node_51, node_56, node_66, node_68, node_69, node_70, node_71, node_72, node_73, node_76, node_77, node_84, node_90, node_93, node_94].iter().cloned().min().unwrap();
		result
	}.shared();
	let node_98 = async {
		//No dependencies


		let result : Data = Data::new(0.0413379000422045);
		result
	}.shared();
	let node_99 = async {
		let node_4 = node_4.clone().await;
		let node_7 = node_7.clone().await;
		let node_10 = node_10.clone().await;
		let node_11 = node_11.clone().await;
		let node_38 = node_38.clone().await;
		let node_73 = node_73.clone().await;
		let node_87 = node_87.clone().await;


		let result : Data = [node_4, node_7, node_10, node_11, node_38, node_73, node_87].iter().cloned().min().unwrap();
		result
	}.shared();

// Wait for results
	node_0.await;
	node_1.await;
	node_2.await;
	node_3.await;
	node_4.await;
	node_5.await;
	node_6.await;
	node_7.await;
	node_8.await;
	node_9.await;
	node_10.await;
	node_11.await;
	node_12.await;
	node_13.await;
	node_14.await;
	node_15.await;
	node_16.await;
	node_17.await;
	node_18.await;
	node_19.await;
	node_20.await;
	node_21.await;
	node_22.await;
	node_23.await;
	node_24.await;
	node_25.await;
	node_26.await;
	node_27.await;
	node_28.await;
	node_29.await;
	node_30.await;
	node_31.await;
	node_32.await;
	node_33.await;
	node_34.await;
	node_35.await;
	node_36.await;
	node_37.await;
	node_38.await;
	node_39.await;
	node_40.await;
	node_41.await;
	node_42.await;
	node_43.await;
	node_44.await;
	node_45.await;
	node_46.await;
	node_47.await;
	node_48.await;
	node_49.await;
	node_50.await;
	node_51.await;
	node_52.await;
	node_53.await;
	node_54.await;
	node_55.await;
	node_56.await;
	node_57.await;
	node_58.await;
	node_59.await;
	node_60.await;
	node_61.await;
	node_62.await;
	node_63.await;
	node_64.await;
	node_65.await;
	node_66.await;
	node_67.await;
	node_68.await;
	node_69.await;
	node_70.await;
	node_71.await;
	node_72.await;
	node_73.await;
	node_74.await;
	node_75.await;
	node_76.await;
	node_77.await;
	node_78.await;
	node_79.await;
	node_80.await;
	node_81.await;
	node_82.await;
	node_83.await;
	node_84.await;
	node_85.await;
	node_86.await;
	node_87.await;
	node_88.await;
	node_89.await;
	node_90.await;
	node_91.await;
	node_92.await;
	node_93.await;
	node_94.await;
	node_95.await;
	node_96.await;
	node_97.await;
	node_98.await;
	node_99.await;

*/
}

