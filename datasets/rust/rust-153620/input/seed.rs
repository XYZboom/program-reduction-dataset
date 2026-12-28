async fn l1()  { l2().await }
async fn l2()  { l3().await }
async fn l3()  { l4().await }
async fn l4()  { l5().await }
async fn l5()  { l6().await }
async fn l6()  { l7().await }
async fn l7()  { l8().await }
async fn l8()  { l9().await }
async fn l9()  { l10().await }
async fn l10() { l11().await }
async fn l11() { l12().await }
async fn l12() { l13().await }
async fn l13() { l14().await }
async fn l14() { l15().await }
async fn l15() { l16().await }
async fn l16() { l17().await }
async fn l17() { l18().await }
async fn l18() { l19().await }
async fn l19() { l20().await }
async fn l20() { l21().await }
async fn l21() { l22().await }
async fn l22() { l23().await }
async fn l23() { l24().await }
async fn l24() { l25().await }
async fn l25() { l26().await }
async fn l26() { l27().await }
async fn l27() { l28().await }
async fn l28() { l29().await }
async fn l29() { l30().await }
async fn l30() { l31().await }
async fn l31() { l32().await }
async fn l32() { l33().await }
async fn l33() { l34().await }
async fn l34() { l35().await }
async fn l35() {}

fn main() { let _ = l1(); }
