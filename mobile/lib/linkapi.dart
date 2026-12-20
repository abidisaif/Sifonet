class AppLink {
  static const String server = "http://192.168.1.100:8080/sifonet";
  static const String imageststatic = "$server/upload";
  //========================== Image ============================//
  static const String imagestCategories = "$imageststatic/categories/";
  static const String imagestItems = "$imageststatic/items/";
  static const String imagestProducers = "$imageststatic/producers/";

  static const String test = "$server/test.php";
  static const String notification = "$server/notification.php";
  // ================================= Auth ========================== //
  static const String signUp = "$server/auth/signup.php";
  static const String login = "$server/auth/login.php";
  static const String verifycodessignup = "$server/auth/verify-code.php";
  // ================================= ForgetPassword ========================== //
  static const String checkmail = "$server/forgetpassword/checkmail.php";
  static const String resetPassword =
      "$server/forgetpassword/resetpassword.php";
  static const String verifycodeforgetpassword =
      "$server/forgetpassword/verifycode.php";
  // Home
  static const String homepage = "$server/home.php";
  static const String itemscount = "$server/items/count.php";
  // items
  static const String items = "$server/items/items.php";
  static const String searchitems = "$server/items/search.php";
  // Favorite
  static const String favoriteAdd = "$server/favorite/add.php";
  static const String favoriteRemove = "$server/favorite/remove.php";
  static const String favoriteView = "$server/favorite/view.php";
  static const String deletefromfavroite =
      "$server/favorite/deletefromfavroite.php";
  // Resend Verify Code
  static const String resendVerifyCode = "$server/auth/resend_verify_code.php";
  // Cart
  static const String cartview = "$server/cart/view.php";
  static const String cartadd = "$server/cart/add.php";
  static const String cartdelete = "$server/cart/delete.php";
  static const String cartgetcountitems = "$server/cart/getcountitems.php";

  // Profile
  static const String profileUpdate = "$server/auth/update_profile.php";

  // Address
  static const String addressView = "$server/address/view.php";
  static const String addressAdd = "$server/address/add.php";
  static const String addressEdit = "$server/address/edit.php";
  static const String addressDelete = "$server/address/delete.php";

  // Coupon
  static const String checkcoupon = "$server/admin/coupon/checkcoupon.php";
  static const String couponview = "$server/admin/coupon/view.php";

  // AI Decision
  static const String aiDecision = "$server/admin/ia/decision.php";
  static const String analyticsInsights =
      "$server/admin/analytics/insights.php";

  // Checkout
  static const String checkout = "$server/orders/checkout.php";
  static const String pendingorders = "$server/orders/pending.php";
  static const String ordersarchive = "$server/orders/archive.php";
  static const String ordersdetails = "$server/orders/details.php";
  static const String ordersdelete = "$server/orders/delete.php";
  //
  static const String offers = "$server/offers.php";
  //
  static const String rating = "$server/rating.php";

  // Producers (Mise en avant)
  static const String producersview = "$server/admin/producers/view.php";
  static const String producersadd = "$server/admin/producers/add.php";
  static const String producersedit = "$server/admin/producers/edit.php";
  static const String producersdelete = "$server/admin/producers/delete.php";
}
