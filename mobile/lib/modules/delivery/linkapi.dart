class AppLink {
  // Pass at build/run time: --dart-define=GOOGLE_DIRECTIONS_API_KEY=YOUR_KEY
  static const String googleDirectionsApiKey = String.fromEnvironment(
    'GOOGLE_DIRECTIONS_API_KEY',
    defaultValue: '',
  );

  static const String server = "http://192.168.1.100:8080/sifonet";
  static const String imageststatic = "$server/upload";
  //========================== Image ============================//
  static const String imagestCategories = "$imageststatic/categories/";
  static const String imagestItems = "$imageststatic/items/";

  static const String test = "$server/test.php";
  static const String notification = "$server/notification.php";

  // ================================= Auth ========================== //
  static const String signUp = "$server/delivery/auth/signup.php";
  static const String login = "$server/delivery/auth/login.php";
  static const String verifycodessignup =
      "$server/delivery/auth/verify-code.php";

  // ================================= ForgetPassword ========================== //
  static const String checkmail =
      "$server/delivery/forgetpassword/checkmail.php";
  static const String resetPassword =
      "$server/delivery/forgetpassword/resetpassword.php";
  static const String verifycodeforgetpassword =
      "$server/delivery/forgetpassword/verifycode.php";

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

  // Checkout
  static const String checkout = "$server/orders/checkout.php";

  //
  static const String offers = "$server/offers.php";
  //
  static const String rating = "$server/rating.php";

  ////////// Orders ////////////////////////////
  static const String viewacceptedOrders =
      "$server/delivery/orders/accepted.php";
  static const String approvedOrders = "$server/delivery/orders/approve.php";
  static const String archiveOrders = "$server/delivery/orders/archive.php";
  static const String detailsOrders = "$server/delivery/orders/details.php";
  static const String doneOrders = "$server/delivery/orders/done.php";
  static const String viewpendingOrders = "$server/delivery/orders/pending.php";
}
