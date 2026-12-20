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
  static const String signUp = "$server/admin/auth/signup.php";
  static const String login = "$server/admin/auth/login.php";
  static const String verifycodessignup = "$server/admin/auth/verify-code.php";

  // ================================= ForgetPassword ========================== //
  static const String checkmail = "$server/admin/forgetpassword/checkmail.php";
  static const String resetPassword =
      "$server/admin/forgetpassword/resetpassword.php";
  static const String verifycodeforgetpassword =
      "$server/admin/forgetpassword/verifycode.php";

  // Home
  static const String homepage = "$server/home.php";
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

  // Address
  static const String addressView = "$server/address/view.php";
  static const String addressAdd = "$server/address/add.php";
  static const String addressEdit = "$server/address/edit.php";
  static const String addressDelete = "$server/address/delete.php";

  // Coupon
  static const String checkcoupon = "$server/admin/coupon/checkcoupon.php";

  // Admin coupon management
  static const String couponview = "$server/admin/coupon/view.php";
  static const String couponadd = "$server/admin/coupon/add.php";
  static const String couponedit = "$server/admin/coupon/edit.php";
  static const String coupondelete = "$server/admin/coupon/delete.php";

  // Checkout
  static const String checkout = "$server/orders/checkout.php";

  //
  static const String offers = "$server/offers.php";
  //
  static const String rating = "$server/rating.php";

  ////////// Orders ////////////////////////////
  static const String approvedOrders = "$server/admin/orders/approve.php";
  static const String prepare = "$server/admin/orders/prepare.php";
  static const String archiveOrders = "$server/admin/orders/archive.php";
  static const String viewacceptedOrders =
      "$server/admin/orders/viewaccepted.php";
  static const String viewpendingOrders =
      "$server/admin/orders/viewpending.php";
  static const String detailsOrders = "$server/admin/orders/details.php";
  ////////// Categories ////////////////////////////
  static const String categoriesview = "$server/admin/categories/view.php";
  static const String categoriesadd = "$server/admin/categories/add.php";
  static const String categoriesedit = "$server/admin/categories/edit.php";
  static const String categoriesdelete = "$server/admin/categories/delete.php";
  ////////// Items ////////////////////////////
  static const String itemsview = "$server/admin/items/view.php";
  static const String itemsadd = "$server/admin/items/add.php";
  static const String itemsedit = "$server/admin/items/edit.php";
  static const String itemsdelete = "$server/admin/items/delete.php";

  ////////// Delivery ////////////////////////////
  static const String deliveryview = "$server/admin/delivery/view.php";
  static const String deliveryadd = "$server/admin/delivery/add.php";
  static const String deliveryedit = "$server/admin/delivery/edit.php";
  static const String deliverydelete = "$server/admin/delivery/delete.php";
  static const String deliveryapprove = "$server/admin/delivery/approve.php";

  ////////// Users //////////////////////////////
  static const String usersview = "$server/admin/users/view.php";
  static const String usersdelete = "$server/admin/users/delete.php";

  ////////// Dashboard ////////////////////////////
  static const String dashboardStats = "$server/admin/dashboard/stats.php";

  ////////// Reports ////////////////////////////
  static const String reportStats = "$server/admin/report/stats.php";
  static const String analyticsInsights =
      "$server/admin/analytics/insights.php";
  ////////// Producers (Producteurs locaux) //////////////////////////
  static const String producersview = "$server/admin/producers/view.php";
  static const String producersadd = "$server/admin/producers/add.php";
  static const String producersedit = "$server/admin/producers/edit.php";
  static const String producersdelete = "$server/admin/producers/delete.php";
}
