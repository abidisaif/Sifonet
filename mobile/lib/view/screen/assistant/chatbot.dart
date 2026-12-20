import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:sifonet/data/datasource/remote/home_data.dart';
import 'package:sifonet/data/datasource/remote/myfavorite_data.dart';
import 'package:sifonet/data/datasource/remote/cart_data.dart';
import 'package:sifonet/data/datasource/remote/items_data.dart';
import 'package:sifonet/data/datasource/remote/orders/details_data.dart';
import 'package:sifonet/data/datasource/remote/offers_data.dart';
import 'package:sifonet/data/datasource/remote/address_data.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/constant/routes.dart';

String _localizedText({
  required String ar,
  required String en,
  required String fr,
}) {
  switch (Get.locale?.languageCode) {
    case 'ar':
      return ar;
    case 'fr':
      return fr;
    default:
      return en;
  }
}

class ChatBotScreen extends StatefulWidget {
  const ChatBotScreen({super.key});

  @override
  State<ChatBotScreen> createState() => _ChatBotScreenState();
}

class _ChatBotScreenState extends State<ChatBotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [
    _ChatMessage(
      text: _localizedText(
        ar: 'مرحبًا، أنا مساعد Sifonet. أخبرني عن المنتج أو الطلب أو التوصيل وسأساعدك.',
        en: 'Hello, I am the Sifonet assistant. Tell me about a product, an order, or delivery and I will help you.',
        fr: 'Bonjour, je suis l’assistant Sifonet. Parlez-moi d’un produit, d’une commande ou de la livraison et je vous aiderai.',
      ),
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];
  bool _isSending = false;

  List<Map<String, String>> get _quickPrompts => [
    {
      'label': _localizedText(
        ar: 'كيف أطلب منتجًا؟',
        en: 'How do I order a product?',
        fr: 'Comment commander un produit ?',
      ),
      'value': 'order',
    },
    {
      'label': _localizedText(
        ar: 'أين أجد طلبي؟',
        en: 'Where can I find my order?',
        fr: 'Où trouver ma commande ?',
      ),
      'value': 'where_is_my_order',
    },
    {
      'label': _localizedText(
        ar: 'كيف تتم عملية التوصيل؟',
        en: 'How does delivery work?',
        fr: 'Comment fonctionne la livraison ?',
      ),
      'value': 'delivery',
    },
    {
      'label': _localizedText(
        ar: 'هل يوجد دعم للدفع؟',
        en: 'Is payment supported?',
        fr: 'Le paiement est-il pris en charge ?',
      ),
      'value': 'payment',
    },
    {
      'label': _localizedText(
        ar: 'كم عدد المنتجات؟',
        en: 'How many products are there?',
        fr: 'Combien y a-t-il de produits ?',
      ),
      'value': 'product_count',
    },
    {
      'label': _localizedText(
        ar: 'ما هي العروض الحالية؟',
        en: 'What are the current offers?',
        fr: 'Quelles sont les offres actuelles ?',
      ),
      'value': 'offers',
    },
    {
      'label': _localizedText(
        ar: 'كيف أستخدم كود خصم؟',
        en: 'How do I use a discount code?',
        fr: 'Comment utiliser un code promo ?',
      ),
      'value': 'discount_code',
    },
    {
      'label': _localizedText(
        ar: 'كيف أسترجع طلبًا؟',
        en: 'How do I return an order?',
        fr: 'Comment retourner une commande ?',
      ),
      'value': 'return_order',
    },
    {
      'label': _localizedText(
        ar: 'كيف ألغي الطلب؟',
        en: 'How do I cancel an order?',
        fr: 'Comment annuler une commande ?',
      ),
      'value': 'cancel_order',
    },
    {
      'label': _localizedText(
        ar: 'أين المفضلة الخاصة بي؟',
        en: 'Where are my favorites?',
        fr: 'Où sont mes favoris ?',
      ),
      'value': 'favorites',
    },
    {
      'label': _localizedText(
        ar: 'ما هي طرق الدفع المتاحة؟',
        en: 'What payment methods are available?',
        fr: 'Quels moyens de paiement sont disponibles ?',
      ),
      'value': 'payment_methods',
    },
    {
      'label': _localizedText(
        ar: 'كم تستغرق عملية التوصيل؟',
        en: 'How long does delivery take?',
        fr: 'Combien de temps prend la livraison ?',
      ),
      'value': 'delivery_time',
    },
    {
      'label': _localizedText(
        ar: 'تكلفة الشحن؟',
        en: 'What is the shipping cost?',
        fr: 'Quel est le coût de livraison ?',
      ),
      'value': 'shipping_cost',
    },
    {
      'label': _localizedText(
        ar: 'هل يوجد ضمان للمنتجات؟',
        en: 'Is there a warranty for products?',
        fr: 'Y a-t-il une garantie pour les produits ?',
      ),
      'value': 'warranty',
    },
    {
      'label': _localizedText(
        ar: 'كيفية تتبع الشحنة؟',
        en: 'How can I track my shipment?',
        fr: 'Comment suivre mon colis ?',
      ),
      'value': 'track_shipment',
    },
    {
      'label': _localizedText(
        ar: 'كيف أستفيد من العروض؟',
        en: 'How do I benefit from offers?',
        fr: 'Comment profiter des offres ?',
      ),
      'value': 'offers',
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  late final HomeData _homeData = HomeData(Get.find());
  late final MyFavoriteData _myFavoriteData = MyFavoriteData(Get.find());
  late final CartData _cartData = CartData(Get.find());
  late final ItemsData _itemsData = ItemsData(Get.find());
  late final OrdersDetailsData _ordersDetailsData = OrdersDetailsData(
    Get.find(),
  );
  late final OfferData _offerData = OfferData(Get.find());
  late final AddressData _addressData = AddressData(Get.find());

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? quickText]) async {
    final String text = (quickText ?? _messageController.text).trim();
    if (text.isEmpty || _isSending) {
      return;
    }

    setState(() {
      _isSending = true;
      _messages.add(
        _ChatMessage(text: text, isUser: true, timestamp: DateTime.now()),
      );
      _messageController.clear();
    });
    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 450));

    String reply;
    try {
      final r = await _handleServerQuestion(text);
      if (r != null && r.isNotEmpty) {
        reply = r;
      } else {
        final enhanced = await _buildEnhancedReply(text);
        reply = enhanced.isNotEmpty ? enhanced : _buildReply(text);
      }
    } catch (_) {
      reply = _buildReply(text);
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _messages.add(
        _ChatMessage(text: reply, isUser: false, timestamp: DateTime.now()),
      );
      _isSending = false;
    });
    _scrollToBottom();
  }

  String? _currentUserId() {
    if (!Get.isRegistered<MyServices>()) return null;
    final String? id = Get.find<MyServices>().sharedPreferences.getString('id');
    if (id == null || id.trim().isEmpty) return null;
    return id.trim();
  }

  Future<String?> _handleServerQuestion(String input) async {
    final String normalized = input.toLowerCase();

    // quick intent tokens from quick prompts
    switch (normalized.trim()) {
      case 'product_count':
        try {
          final res = await _homeData.countItemsData();
          if (res is Map && res.containsKey('items_count')) {
            return _localizedText(
              ar: 'عدد المنتجات المتاحة هو ${res['items_count']}. [[ACTION:open_items]]',
              en: 'The number of available products is ${res['items_count']}. [[ACTION:open_items]]',
              fr: 'Le nombre de produits disponibles est ${res['items_count']}. [[ACTION:open_items]]',
            );
          }
        } catch (_) {}
        return _localizedText(
          ar: 'تعذر جلب عدد المنتجات الآن. يمكنك فتح المتجر وعرض المنتجات المتاحة. [[ACTION:open_items]]',
          en: 'I could not fetch the product count right now. You can open the store to view the available products. [[ACTION:open_items]]',
          fr: 'Je ne peux pas récupérer le nombre de produits pour le moment. Vous pouvez ouvrir la boutique pour voir les produits disponibles. [[ACTION:open_items]]',
        );
      case 'offers':
        try {
          final String _uid = _currentUserId() ?? '';
          final offers = await _offerData.getData(_uid);
          if (offers is Map &&
              offers['data'] is List &&
              (offers['data'] as List).isNotEmpty) {
            final names = (offers['data'] as List)
                .take(5)
                .map(
                  (e) => (e is Map && e.containsKey('items_name'))
                      ? e['items_name']
                      : e.toString(),
                )
                .toList();
            return _localizedText(
              ar: 'العروض الحالية: ${names.join(', ')}. [[ACTION:open_offers]]',
              en: 'Current offers: ${names.join(', ')}. [[ACTION:open_offers]]',
              fr: 'Offres actuelles : ${names.join(', ')}. [[ACTION:open_offers]]',
            );
          }
        } catch (_) {}
        return _localizedText(
          ar: 'تعذر جلب العروض الآن. يمكنك فتح قسم العروض والمحاولة مرة أخرى. [[ACTION:open_offers]]',
          en: 'I could not fetch the offers right now. You can open the offers section and try again. [[ACTION:open_offers]]',
          fr: 'Je ne peux pas récupérer les offres pour le moment. Vous pouvez ouvrir la section des offres et réessayer. [[ACTION:open_offers]]',
        );
      case 'favorites':
        final String? uid = _currentUserId();
        if (uid == null) {
          return _localizedText(
            ar: 'عليك تسجيل الدخول لعرض المفضلة.',
            en: 'You need to sign in to view favorites.',
            fr: 'Vous devez vous connecter pour voir les favoris.',
          );
        }
        try {
          final res = await _myFavoriteData.getData(uid);
          if (res is Map &&
              res['data'] is List &&
              (res['data'] as List).isNotEmpty) {
            final names = (res['data'] as List)
                .take(5)
                .map(
                  (e) => (e is Map && e.containsKey('items_name'))
                      ? e['items_name']
                      : e.toString(),
                )
                .toList();
            return _localizedText(
              ar: 'لديك ${(res['data'] as List).length} منتجًا في المفضلة. أمثلة: ${names.join(', ')} [[ACTION:open_favorites]]',
              en: 'You have ${(res['data'] as List).length} products in favorites. Examples: ${names.join(', ')} [[ACTION:open_favorites]]',
              fr: 'Vous avez ${(res['data'] as List).length} produits dans les favoris. Exemples : ${names.join(', ')} [[ACTION:open_favorites]]',
            );
          }
          return _localizedText(
            ar: 'قائمة المفضلة فارغة.',
            en: 'Your favorites list is empty. [[ACTION:open_favorites]]',
            fr: 'Votre liste de favoris est vide. [[ACTION:open_favorites]]',
          );
        } catch (_) {
          return null;
        }
      case 'cart':
        final String? uid = _currentUserId();
        if (uid == null) {
          return _localizedText(
            ar: 'عليك تسجيل الدخول لعرض محتوى سلتك.',
            en: 'You need to sign in to view your cart.',
            fr: 'Vous devez vous connecter pour voir votre panier.',
          );
        }
        try {
          final res = await _cartData.viewCart(uid);
          if (res is Map && res['data'] is List) {
            final count = (res['data'] as List).length;
            return _localizedText(
              ar: 'سلتك تحتوي على $count عنصرًا. افتح صفحة السلة لمراجعة المنتجات. [[ACTION:open_cart]]',
              en: 'Your cart contains $count items. Open the cart page to review the products. [[ACTION:open_cart]]',
              fr: 'Votre panier contient $count articles. Ouvrez la page du panier pour vérifier les produits. [[ACTION:open_cart]]',
            );
          }
          return _localizedText(
            ar: 'سلتك فارغة. [[ACTION:open_cart]]',
            en: 'Your cart is empty. [[ACTION:open_cart]]',
            fr: 'Votre panier est vide. [[ACTION:open_cart]]',
          );
        } catch (_) {
          return null;
        }
      case 'where_is_my_order':
        return _localizedText(
          ar: 'يمكنك تتبع الطلب من صفحة الطلبات. إذا أردت، أخبرني برقم الطلب أو نوع المشكلة وسأرشدك للخطوة المناسبة. [[ACTION:open_orders]]',
          en: 'You can track orders from the orders page. If you want, send me the order number or the issue type and I will guide you to the right step. [[ACTION:open_orders]]',
          fr: 'Vous pouvez suivre les commandes depuis la page des commandes. Si vous voulez, envoyez-moi le numéro de commande ou le type de problème et je vous guiderai. [[ACTION:open_orders]]',
        );
      case 'order':
        return _localizedText(
          ar: 'لطلب منتج: اختر المنتج، اضغط على إضافة إلى السلة، افتح سلتك وراجع الطلب، ثم اضغط على إتمام الطلب وأدخل معلومات التوصيل واختر طريقة الدفع وأكّد الطلب. يمكنك بعد ذلك متابعة حالته من حسابك. [[ACTION:open_items]]',
          en: 'To order a product: choose the product, tap Add to Cart, open your cart and review the order, then tap Checkout, enter your delivery details, choose a payment method, and confirm the order. You can then track its status from your account. [[ACTION:open_items]]',
          fr: 'Pour commander un produit : recherchez le produit souhaité, consultez sa fiche et choisissez la quantité, puis cliquez sur « Ajouter au panier ». Ouvrez votre panier et vérifiez votre commande, cliquez sur « Commander », renseignez vos informations de livraison, choisissez votre mode de paiement et confirmez la commande. Vous pourrez ensuite suivre son état depuis votre compte. [[ACTION:open_items]]',
        );
      case 'delivery':
        return _localizedText(
          ar: 'التوصيل يعتمد على منطقتك وحالة الطلب. إذا كان لديك طلب مفتوح، افحص شاشة الطلبات أو تواصل مع الدعم. [[ACTION:open_orders]]',
          en: 'Delivery depends on your area and the order status. If you have an active order, check the orders screen or contact support. [[ACTION:open_orders]]',
          fr: 'La livraison dépend de votre zone et du statut de la commande. Si vous avez une commande en cours, vérifiez l’écran des commandes ou contactez le support. [[ACTION:open_orders]]',
        );
      case 'payment':
        return _localizedText(
          ar: 'نعم، يمكنك إتمام الشراء من خلال صفحة الدفع عند توفر السلة والطلب. إذا واجهت مشكلة أخبرني بالتفاصيل. [[ACTION:open_cart]]',
          en: 'Yes, you can complete the purchase through the checkout page when the cart and order are available. If you face a problem, tell me the details. [[ACTION:open_cart]]',
          fr: 'Oui, vous pouvez finaliser l’achat via la page de paiement lorsque le panier et la commande sont disponibles. Si vous avez un problème, donnez-moi les détails. [[ACTION:open_cart]]',
        );
      case 'payment_methods':
        return _localizedText(
          ar: 'طريقة الدفع المتاحة حاليًا هي الدفع نقدًا عند التوصيل. الدفع الإلكتروني غير متاح في الوقت الحالي. [[ACTION:open_cart]]',
          en: 'The only payment method currently available is cash on delivery. Online payment is not available at the moment. [[ACTION:open_cart]]',
          fr: 'Le seul moyen de paiement actuellement disponible est le paiement en espèces à la livraison. Le paiement en ligne n’est pas disponible pour le moment. [[ACTION:open_cart]]',
        );
      case 'delivery_time':
        return _localizedText(
          ar: 'مدة التوصيل عادة 2–7 أيام عمل حسب المنطقة ونوع الشحنة. بالنسبة لأوقات دقيقة، تحقق من تفاصيل الشحنة في صفحة الطلبات. [[ACTION:open_orders]]',
          en: 'Delivery time is usually 2–7 business days depending on the region and shipment type. For exact timing, check the shipment details on the orders page. [[ACTION:open_orders]]',
          fr: 'Le délai de livraison est généralement de 2 à 7 jours ouvrables selon la zone et le type d’envoi. Pour une estimation précise, consultez les détails de l’envoi dans la page des commandes. [[ACTION:open_orders]]',
        );
      case 'shipping_cost':
        return _localizedText(
          ar: 'تكلفة الشحن تظهر في صفحة السلة أو عند إدخال عنوان الشحن قبل تأكيد الطلب. تعتمد على الوزن والمنطقة. [[ACTION:open_cart]]',
          en: 'Shipping cost appears on the cart page or when entering the shipping address before confirming the order. It depends on weight and region. [[ACTION:open_cart]]',
          fr: 'Le coût de livraison apparaît sur la page du panier ou lors de la saisie de l’adresse de livraison avant la confirmation. Il dépend du poids et de la zone. [[ACTION:open_cart]]',
        );
      case 'warranty':
        return _localizedText(
          ar: 'تفاصيل الضمان تختلف حسب المنتج والبائع. افتح صفحة المنتج وابحث عن قسم المعلومات أو راجع شروط الضمان في صفحة المساعدة. [[ACTION:open_items]]',
          en: 'Warranty details vary by product and seller. Open the product page and look for the information section or check the warranty terms on the help page. [[ACTION:open_items]]',
          fr: 'Les détails de garantie varient selon le produit et le vendeur. Ouvrez la page du produit et cherchez la section d’informations ou consultez les conditions de garantie sur la page d’aide. [[ACTION:open_items]]',
        );
      case 'track_shipment':
        return _localizedText(
          ar: 'يمكنك تتبع الشحنة من صفحة الطلبات بعد إرسالها؛ افتح الطلب وابحث عن رابط أو رقم التتبع.',
          en: 'You can check the shipment status from the orders page after it is sent; open the order and look for the shipment number or status.',
          fr: 'Vous pouvez suivre l’envoi depuis la page des commandes après son envoi ; ouvrez la commande et cherchez le lien ou le numéro de suivi. [[ACTION:open_orders]]',
        );
      case 'discount_code':
        return _localizedText(
          ar: 'تُعرض العروض الحالية في قسم العروض ضمن التطبيق. يمكنك أيضًا إدخال كود الخصم في شاشة الدفع أثناء إتمام الطلب. [[ACTION:open_offers]]',
          en: 'Current offers are shown in the offers section of the app. You can also enter a discount code on the checkout screen while completing the order. [[ACTION:open_offers]]',
          fr: 'Les offres actuelles sont affichées dans la section des offres de l’application. Vous pouvez aussi saisir un code promo sur l’écran de paiement lors de la commande. [[ACTION:open_offers]]',
        );
      case 'return_order':
        return _localizedText(
          ar: 'سياسة الإرجاع متاحة في صفحة المساعدة. عمومًا يمكنك طلب إرجاع من تفاصيل الطلب إذا كانت الحالة تسمح بذلك، وسيتم شرح خطوات الإرجاع هناك. [[ACTION:open_orders]]',
          en: 'The return policy is available in the help page. In general, you can request a return from the order details if the status allows it, and the return steps will be explained there. [[ACTION:open_orders]]',
          fr: 'La politique de retour est disponible sur la page d’aide. En général, vous pouvez demander un retour depuis les détails de la commande si le statut le permet, et les étapes y seront expliquées. [[ACTION:open_orders]]',
        );
      case 'cancel_order':
        return _localizedText(
          ar: 'لإلغاء طلب، افتح صفحة الطلبات واختر الطلب المراد ثم اضغط زر الإلغاء إن أمكن. بعض الطلبات لا تقبل الإلغاء بعد الشحن. [[ACTION:open_orders]]',
          en: 'To cancel an order, open the orders page, choose the order, and press the cancel button if available. Some orders cannot be cancelled after shipping. [[ACTION:open_orders]]',
          fr: 'Pour annuler une commande, ouvrez la page des commandes, choisissez la commande puis appuyez sur le bouton d’annulation si possible. Certaines commandes ne peuvent pas être annulées après l’expédition. [[ACTION:open_orders]]',
        );
    }

    // products count
    if (normalized.contains('كم عدد') || normalized.contains('عدد المنتجات')) {
      try {
        final res = await _homeData.countItemsData();
        if (res is Map && res.containsKey('items_count')) {
          return _localizedText(
            ar: 'عدد المنتجات المتاحة هو ${res['items_count']}. ملاحظة: هذا العدد يأتي من الخادم.',
            en: 'The number of available products is ${res['items_count']}. Note: this count comes from the server.',
            fr: 'Le nombre de produits disponibles est ${res['items_count']}. Remarque : ce chiffre provient du serveur.',
          );
        }
        if (res is Map && res.containsKey('data')) {
          final data = res['data'];
          if (data is List) {
            return _localizedText(
              ar: 'عدد المنتجات المتاحة هو ${data.length}.',
              en: 'The number of available products is ${data.length}.',
              fr: 'Le nombre de produits disponibles est ${data.length}.',
            );
          }
        }
        // fallback to homepage
        final res2 = await _homeData.getData();
        if (res2 is Map && res2.containsKey('data') && res2['data'] is List) {
          return _localizedText(
            ar: 'عدد المنتجات المتاحة هو ${(res2['data'] as List).length}.',
            en: 'The number of available products is ${(res2['data'] as List).length}.',
            fr: 'Le nombre de produits disponibles est ${(res2['data'] as List).length}.',
          );
        }
        return null;
      } catch (e) {
        return null;
      }
    }

    // favorites
    if (normalized.contains('مفضل') || normalized.contains('المفضلة')) {
      final String? uid = _currentUserId();
      if (uid == null) {
        return _localizedText(
          ar: 'عليك تسجيل الدخول لعرض المفضلة.',
          en: 'You need to sign in to view favorites.',
          fr: 'Vous devez vous connecter pour voir les favoris.',
        );
      }
      try {
        final res = await _myFavoriteData.getData(uid);
        if (res is Map &&
            res['data'] is List &&
            (res['data'] as List).isNotEmpty) {
          final names = (res['data'] as List).take(5).map((e) {
            if (e is Map && e.containsKey('items_name')) return e['items_name'];
            return e.toString();
          }).toList();
          return _localizedText(
            ar: 'لديك ${(res['data'] as List).length} منتجًا في المفضلة. أمثلة: ${names.join(', ')} [[ACTION:open_favorites]]',
            en: 'You have ${(res['data'] as List).length} products in favorites. Examples: ${names.join(', ')} [[ACTION:open_favorites]]',
            fr: 'Vous avez ${(res['data'] as List).length} produits dans les favoris. Exemples : ${names.join(', ')} [[ACTION:open_favorites]]',
          );
        }
        return _localizedText(
          ar: 'قائمة المفضلة فارغة.',
          en: 'Your favorites list is empty.',
          fr: 'Votre liste de favoris est vide.',
        );
      } catch (e) {
        return null;
      }
    }

    // cart summary
    if (normalized.contains('سلة') || normalized.contains('cart')) {
      final String? uid = _currentUserId();
      if (uid == null) {
        return _localizedText(
          ar: 'عليك تسجيل الدخول لعرض محتوى سلتك.',
          en: 'You need to sign in to view your cart.',
          fr: 'Vous devez vous connecter pour voir votre panier.',
        );
      }
      try {
        final res = await _cartData.viewCart(uid);
        if (res is Map && res['data'] is List) {
          final count = (res['data'] as List).length;
          return _localizedText(
            ar: 'سلتك تحتوي على $count عنصرًا. افتح صفحة السلة لمراجعة المنتجات. [[ACTION:open_cart]]',
            en: 'Your cart contains $count items. Open the cart page to review the products. [[ACTION:open_cart]]',
            fr: 'Votre panier contient $count articles. Ouvrez la page du panier pour vérifier les produits. [[ACTION:open_cart]]',
          );
        }
        return _localizedText(
          ar: 'سلتك فارغة.',
          en: 'Your cart is empty.',
          fr: 'Votre panier est vide.',
        );
      } catch (e) {
        return null;
      }
    }

    // top products
    if (normalized.contains('الأكثر مبيع') ||
        normalized.contains('الأكثر مبيعا') ||
        normalized.contains('top')) {
      try {
        final res = await _homeData.getData();
        if (res is Map && res.containsKey('items_top_selling')) {
          final list = res['items_top_selling'];
          if (list is List && list.isNotEmpty) {
            final names = list
                .take(4)
                .map(
                  (e) => (e is Map && e.containsKey('items_name'))
                      ? e['items_name']
                      : e.toString(),
                )
                .toList();
            return _localizedText(
              ar: 'الأكثر مبيعًا: ${names.join(', ')}.',
              en: 'Top selling: ${names.join(', ')}.',
              fr: 'Meilleures ventes : ${names.join(', ')}.',
            );
          }
        }
        // fallback: try offers or homepage data
        final String _uid = _currentUserId() ?? '';
        final offers = await _offerData.getData(_uid);
        if (offers is Map &&
            offers['data'] is List &&
            (offers['data'] as List).isNotEmpty) {
          final names = (offers['data'] as List)
              .take(4)
              .map(
                (e) => (e is Map && e.containsKey('items_name'))
                    ? e['items_name']
                    : e.toString(),
              )
              .toList();
          return _localizedText(
            ar: 'أمثلة لعروض/منتجات رائجة: ${names.join(', ')}.',
            en: 'Examples of offers/trending products: ${names.join(', ')}.',
            fr: 'Exemples d’offres/produits tendance : ${names.join(', ')}.',
          );
        }
        return null;
      } catch (e) {
        return null;
      }
    }

    // offers explicit
    if (normalized.contains('عروض') ||
        normalized.contains('عرض') ||
        normalized.contains('تخفيض')) {
      try {
        final String _uid = _currentUserId() ?? '';
        final offers = await _offerData.getData(_uid);
        if (offers is Map &&
            offers['data'] is List &&
            (offers['data'] as List).isNotEmpty) {
          final names = (offers['data'] as List)
              .take(5)
              .map(
                (e) => (e is Map && e.containsKey('items_name'))
                    ? e['items_name']
                    : e.toString(),
              )
              .toList();
          return _localizedText(
            ar: 'العروض الحالية: ${names.join(', ')}. افتح قسم العروض لمزيد من التفاصيل.',
            en: 'Current offers: ${names.join(', ')}. Open the offers section for more details.',
            fr: 'Offres actuelles : ${names.join(', ')}. Ouvrez la section des offres pour plus de détails.',
          );
        }
        return _localizedText(
          ar: 'لا توجد عروض حالية.',
          en: 'There are no current offers.',
          fr: 'Il n’y a pas d’offres en cours.',
        );
      } catch (e) {
        return null;
      }
    }

    // addresses
    if (normalized.contains('عنوان') || normalized.contains('العنوان')) {
      final String? uid = _currentUserId();
      if (uid == null) {
        return _localizedText(
          ar: 'عليك تسجيل الدخول لعرض عناوينك.',
          en: 'You need to sign in to view your addresses.',
          fr: 'Vous devez vous connecter pour voir vos adresses.',
        );
      }
      try {
        final res = await _addressData.getData(uid);
        if (res is Map &&
            res['data'] is List &&
            (res['data'] as List).isNotEmpty) {
          final first = (res['data'] as List).first;
          final addr = (first is Map && first.containsKey('address'))
              ? first['address']
              : first.toString();
          return _localizedText(
            ar: 'أحد عناوينك المسجلة: $addr. افتح صفحة العناوين لإدارة العناوين. [[ACTION:open_addresses]]',
            en: 'One of your saved addresses: $addr. Open the addresses page to manage them. [[ACTION:open_addresses]]',
            fr: 'Une de vos adresses enregistrées : $addr. Ouvrez la page des adresses pour les gérer. [[ACTION:open_addresses]]',
          );
        }
        return _localizedText(
          ar: 'لم تقم بإضافة عناوين شحن بعد.',
          en: 'You have not added any shipping addresses yet.',
          fr: 'Vous n’avez pas encore ajouté d’adresse de livraison.',
        );
      } catch (e) {
        return null;
      }
    }

    // order details by number
    final orderIdMatch = RegExp(r"\b(\d{4,})\b").firstMatch(input);
    if (orderIdMatch != null && normalized.contains('طلب')) {
      final id = orderIdMatch.group(1)!;
      try {
        final res = await _ordersDetailsData.getData(id);
        if (res is Map && res['data'] is Map) {
          final order = res['data'];
          return _localizedText(
            ar: 'تفاصيل الطلب #$id: الحالة: ${order['status'] ?? 'غير متوفر'}، عدد البنود: ${order['items_count'] ?? '؟'}. [[ACTION:open_orders]]',
            en: 'Order #$id details: status: ${order['status'] ?? 'N/A'}, item count: ${order['items_count'] ?? '?'}. [[ACTION:open_orders]]',
            fr: 'Détails de la commande #$id : statut : ${order['status'] ?? 'N/D'}, nombre d’articles : ${order['items_count'] ?? '?'}. [[ACTION:open_orders]]',
          );
        }
        return _localizedText(
          ar: 'لم أجد تفاصيل للطلب رقم $id.',
          en: 'I could not find details for order number $id.',
          fr: 'Je n’ai pas trouvé les détails de la commande numéro $id.',
        );
      } catch (e) {
        return null;
      }
    }

    return null;
  }

  String _buildReply(String input) {
    final String normalized = input.toLowerCase();

    if (normalized.contains('مرحبا') || normalized.contains('hello')) {
      return _localizedText(
        ar: 'أهلًا بك. أستطيع مساعدتك في المنتجات، الطلبات، التوصيل، والدفع.',
        en: 'Welcome. I can help you with products, orders, delivery, and payment.',
        fr: 'Bienvenue. Je peux vous aider pour les produits, les commandes, la livraison et le paiement.',
      );
    }

    if ((normalized.contains('طلب') ||
            normalized.contains('order') ||
            normalized.contains('commande')) &&
        !normalized.contains('كيف أطلب') &&
        !normalized.contains('commander') &&
        !normalized.contains('how do i order') &&
        !normalized.contains('order a') &&
        !normalized.contains('buy') &&
        !normalized.contains('إلغاء') &&
        !normalized.contains('الغاء') &&
        !normalized.contains('أُلغي') &&
        !normalized.contains('annul') &&
        !normalized.contains('cancel') &&
        !normalized.contains('ارجاع') &&
        !normalized.contains('استرجاع') &&
        !normalized.contains('retour') &&
        !normalized.contains('return')) {
      return _localizedText(
        ar: 'يمكنك تتبع الطلب من صفحة الطلبات. إذا أردت، أخبرني برقم الطلب أو نوع المشكلة وسأرشدك للخطوة المناسبة. [[ACTION:open_orders]]',
        en: 'You can track orders from the orders page. If you want, send me the order number or the issue type and I will guide you to the right step. [[ACTION:open_orders]]',
        fr: 'Vous pouvez suivre les commandes depuis la page des commandes. Si vous voulez, envoyez-moi le numéro de commande ou le type de problème et je vous guiderai. [[ACTION:open_orders]]',
      );
    }

    if ((normalized.contains('توصيل') ||
            normalized.contains('delivery') ||
            normalized.contains('livraison')) &&
        !normalized.contains('مدة') &&
        !normalized.contains('كم تستغرق') &&
        !normalized.contains('وقت التوصيل') &&
        !normalized.contains('combien de temps') &&
        !normalized.contains('délai') &&
        !normalized.contains('how long') &&
        !normalized.contains('delivery time')) {
      return _localizedText(
        ar: 'التوصيل يعتمد على منطقتك وحالة الطلب. إذا كان لديك طلب مفتوح، افحص شاشة الطلبات أو تواصل مع الدعم. [[ACTION:open_orders]]',
        en: 'Delivery depends on your area and the order status. If you have an active order, check the orders screen or contact support. [[ACTION:open_orders]]',
        fr: 'La livraison dépend de votre zone et du statut de la commande. Si vous avez une commande en cours, vérifiez l’écran des commandes ou contactez le support. [[ACTION:open_orders]]',
      );
    }

    if ((normalized.contains('دفع') ||
            normalized.contains('payment') ||
            normalized.contains('paiement')) &&
        !normalized.contains('طرق الدفع') &&
        !normalized.contains('moyens de paiement') &&
        !normalized.contains('payment methods')) {
      return _localizedText(
        ar: 'نعم، يمكنك إتمام الشراء من خلال صفحة الدفع عند توفر السلة والطلب. إذا واجهت مشكلة أخبرني بالتفاصيل. [[ACTION:open_cart]]',
        en: 'Yes, you can complete the purchase through the checkout page when the cart and order are available. If you face a problem, tell me the details. [[ACTION:open_cart]]',
        fr: 'Oui, vous pouvez finaliser l’achat via la page de paiement lorsque le panier et la commande sont disponibles. Si vous avez un problème, donnez-moi les détails. [[ACTION:open_cart]]',
      );
    }

    if ((normalized.contains('منتج') ||
            normalized.contains('product') ||
            normalized.contains('produit') ||
            normalized.contains('سلة') ||
            normalized.contains('cart') ||
            normalized.contains('panier')) &&
        !normalized.contains('كم عدد') &&
        !normalized.contains('عدد المنتجات') &&
        !normalized.contains('كم المنتجات') &&
        !normalized.contains('combien de produits') &&
        !normalized.contains('nombre de produits') &&
        !normalized.contains('how many products') &&
        !normalized.contains('commander') &&
        !normalized.contains('how do i order') &&
        !normalized.contains('order a') &&
        !normalized.contains('buy') &&
        !normalized.contains('acheter')) {
      return _localizedText(
        ar: 'يمكنك البحث عن المنتجات من الصفحة الرئيسية، ثم فتح صفحة التفاصيل وإضافتها إلى السلة. هل تريد إرشادًا لبحث محدد أو فلترة؟ [[ACTION:open_items]]',
        en: 'You can search products from the home page, then open the details page and add them to the cart. Do you want help with a specific search or filter? [[ACTION:open_items]]',
        fr: 'Vous pouvez rechercher des produits depuis la page d’accueil, puis ouvrir la page des détails et les ajouter au panier. Voulez-vous de l’aide pour une recherche ou un filtre précis ? [[ACTION:open_items]]',
      );
    }

    if (normalized.contains('كم عدد') ||
        normalized.contains('عدد المنتجات') ||
        normalized.contains('كم المنتجات') ||
        normalized.contains('كم عدد المنتجات') ||
        normalized.contains('combien de produits') ||
        normalized.contains('nombre de produits') ||
        normalized.contains('how many products') ||
        normalized.contains('number of products')) {
      return _localizedText(
        ar: 'يمكنك معرفة عدد المنتجات الإجمالي من شاشة المتجر. إذا أردت يمكنني إحضار العدد الآن (يتطلب اتصال بالخادم). [[ACTION:open_items]]',
        en: 'You can see the total number of products from the store screen. If you want, I can fetch the count now (server connection required). [[ACTION:open_items]]',
        fr: 'Vous pouvez voir le nombre total de produits depuis l’écran de la boutique. Si vous voulez, je peux récupérer le nombre maintenant (connexion au serveur requise). [[ACTION:open_items]]',
      );
    }

    if (normalized.contains('الأكثر مبيع') ||
        normalized.contains('top') ||
        normalized.contains('الأكثر مبيعا') ||
        normalized.contains('best')) {
      return _localizedText(
        ar: 'لدينا قائمة بالمنتجات الأكثر مبيعًا في الصفحة الرئيسية ضمن قسم "الأكثر مبيعًا". هل تريد عرض أمثلة لأفضل المنتجات؟ [[ACTION:open_items]]',
        en: 'We have a list of top-selling products on the home page in the “Top Selling” section. Would you like examples of the best products? [[ACTION:open_items]]',
        fr: 'Nous avons une liste des produits les plus vendus sur la page d’accueil dans la section « Meilleures ventes ». Voulez-vous des exemples des meilleurs produits ? [[ACTION:open_items]]',
      );
    }

    if (normalized.contains('عرض') ||
        normalized.contains('تخفيض') ||
        normalized.contains('خصم') ||
        normalized.contains('كود') ||
        normalized.contains('offre') ||
        normalized.contains('promo') ||
        normalized.contains('offer') ||
        normalized.contains('discount') ||
        normalized.contains('coupon')) {
      return _localizedText(
        ar: 'تُعرض العروض الحالية في قسم العروض ضمن التطبيق. يمكنك أيضًا إدخال كود الخصم في شاشة الدفع أثناء إتمام الطلب. [[ACTION:open_offers]]',
        en: 'Current offers are shown in the offers section of the app. You can also enter a discount code on the checkout screen while completing the order. [[ACTION:open_offers]]',
        fr: 'Les offres actuelles sont affichées dans la section des offres de l’application. Vous pouvez aussi saisir un code promo sur l’écran de paiement lors de la commande. [[ACTION:open_offers]]',
      );
    }

    if (normalized.contains('إلغاء') ||
        normalized.contains('الغاء') ||
        normalized.contains('أُلغي') ||
        normalized.contains('annul') ||
        normalized.contains('cancel')) {
      return _localizedText(
        ar: 'لإلغاء طلب، افتح صفحة الطلبات واختر الطلب المراد ثم اضغط زر الإلغاء إن أمكن. بعض الطلبات لا تقبل الإلغاء بعد الشحن. [[ACTION:open_orders]]',
        en: 'To cancel an order, open the orders page, choose the order, and press the cancel button if available. Some orders cannot be cancelled after shipping. [[ACTION:open_orders]]',
        fr: 'Pour annuler une commande, ouvrez la page des commandes, choisissez la commande puis appuyez sur le bouton d’annulation si possible. Certaines commandes ne peuvent pas être annulées après l’expédition. [[ACTION:open_orders]]',
      );
    }

    if (normalized.contains('ارجاع') ||
        normalized.contains('استرجاع') ||
        normalized.contains('استعادة') ||
        normalized.contains('retour') ||
        normalized.contains('return')) {
      return _localizedText(
        ar: 'سياسة الإرجاع متاحة في صفحة المساعدة. عمومًا يمكنك طلب إرجاع من تفاصيل الطلب إذا كانت الحالة تسمح بذلك، وسيتم شرح خطوات الإرجاع هناك.',
        en: 'The return policy is available in the help page. In general, you can request a return from the order details if the status allows it, and the return steps will be explained there.',
        fr: 'La politique de retour est disponible sur la page d’aide. En général, vous pouvez demander un retour depuis les détails de la commande si le statut le permet, et les étapes y seront expliquées.',
      );
    }

    if (normalized.contains('مفضل') ||
        normalized.contains('المفضلة') ||
        normalized.contains('favorit')) {
      return _localizedText(
        ar: 'المفضلات موجودة في صفحة "المفضلة" حيث يمكنك إدارة المنتجات التي حفظتها للعودة إليها لاحقًا. [[ACTION:open_favorites]]',
        en: 'Favorites are in the “Favorites” page where you can manage products you saved for later. [[ACTION:open_favorites]]',
        fr: 'Les favoris se trouvent dans la page « Favoris », où vous pouvez gérer les produits enregistrés pour plus tard. [[ACTION:open_favorites]]',
      );
    }

    if (normalized.contains('سعر الشحن') ||
        normalized.contains('تكلفة الشحن') ||
        normalized.contains('الشحن') ||
        normalized.contains('coût de livraison') ||
        normalized.contains('frais de livraison') ||
        normalized.contains('shipping cost') ||
        normalized.contains('shipping fee')) {
      return _localizedText(
        ar: 'تكلفة الشحن تظهر في صفحة السلة أو عند إدخال عنوان الشحن قبل تأكيد الطلب. تعتمد على الوزن والمنطقة. [[ACTION:open_cart]]',
        en: 'Shipping cost appears on the cart page or when entering the shipping address before confirming the order. It depends on weight and region. [[ACTION:open_cart]]',
        fr: 'Le coût de livraison apparaît sur la page du panier ou lors de la saisie de l’adresse de livraison avant la confirmation. Il dépend du poids et de la zone. [[ACTION:open_cart]]',
      );
    }

    if (normalized.contains('مدة') ||
        normalized.contains('كم تستغرق') ||
        normalized.contains('وقت التوصيل') ||
        normalized.contains('combien de temps') ||
        normalized.contains('délai de livraison') ||
        normalized.contains('how long') ||
        normalized.contains('delivery time')) {
      return _localizedText(
        ar: 'مدة التوصيل عادة 2–7 أيام عمل حسب المنطقة ونوع الشحنة. بالنسبة لأوقات دقيقة، تحقق من تفاصيل الشحنة في صفحة الطلبات. [[ACTION:open_orders]]',
        en: 'Delivery time is usually 2–7 business days depending on the region and shipment type. For exact timing, check the shipment details on the orders page. [[ACTION:open_orders]]',
        fr: 'Le délai de livraison est généralement de 2 à 7 jours ouvrables selon la zone et le type d’envoi. Pour une estimation précise, consultez les détails de l’envoi dans la page des commandes. [[ACTION:open_orders]]',
      );
    }

    if (normalized.contains('طرق الدفع') ||
        normalized.contains('دفع') ||
        normalized.contains('moyens de paiement') ||
        normalized.contains('méthodes de paiement') ||
        normalized.contains('payment methods')) {
      return _localizedText(
        ar: 'طريقة الدفع المتاحة حاليًا هي الدفع نقدًا عند التوصيل. الدفع الإلكتروني غير متاح في الوقت الحالي. [[ACTION:open_cart]]',
        en: 'The only payment method currently available is cash on delivery. Online payment is not available at the moment. [[ACTION:open_cart]]',
        fr: 'Le seul moyen de paiement actuellement disponible est le paiement en espèces à la livraison. Le paiement en ligne n’est pas disponible pour le moment. [[ACTION:open_cart]]',
      );
    }

    if (normalized.contains('تتبع') ||
        normalized.contains('رقم تتبع') ||
        normalized.contains('track') ||
        normalized.contains('suivre') ||
        normalized.contains('suivi') ||
        normalized.contains('tracking')) {
      return _localizedText(
        ar: 'يمكنك تتبع الشحنة من صفحة الطلبات بعد إرسالها؛ افتح الطلب وابحث عن رابط أو رقم التتبع. [[ACTION:open_orders]]',
        en: 'You can check the shipment status from the orders page after it is sent; open the order and look for the shipment number or status. [[ACTION:open_orders]]',
        fr: 'Vous pouvez suivre l’envoi depuis la page des commandes après son envoi ; ouvrez la commande et cherchez le lien ou le numéro de suivi.',
      );
    }

    if (normalized.contains('شكوى') ||
        normalized.contains('دعم') ||
        normalized.contains('اتصل') ||
        normalized.contains('support') ||
        normalized.contains('contact') ||
        normalized.contains('help')) {
      return _localizedText(
        ar: 'إذا واجهت مشكلة تواصل مع دعم العملاء عبر صفحة الاتصال أو استخدم خيار الدردشة/البريد المتوفر في التطبيق وسيتم توجيه طلبك. [[ACTION:open_orders]]',
        en: 'If you encounter a problem, contact customer support through the contact page or use the chat/email option available in the app and your request will be routed. [[ACTION:open_orders]]',
        fr: 'Si vous rencontrez un problème, contactez le support client via la page de contact ou utilisez l’option chat/e-mail disponible dans l’application et votre demande sera orientée. [[ACTION:open_orders]]',
      );
    }

    if (normalized.contains('ضمان') ||
        normalized.contains('كفالة') ||
        normalized.contains('garantie')) {
      return _localizedText(
        ar: 'تفاصيل الضمان تختلف حسب المنتج والبائع. افتح صفحة المنتج وابحث عن قسم المعلومات أو راجع شروط الضمان في صفحة المساعدة.',
        en: 'Warranty details vary by product and seller. Open the product page and look for the information section or check the warranty terms on the help page.',
        fr: 'Les détails de garantie varient selon le produit et le vendeur. Ouvrez la page du produit et cherchez la section d’informations ou consultez les conditions de garantie sur la page d’aide.',
      );
    }

    if (normalized.contains('كيف') && normalized.contains('ترتيب') ||
        normalized.contains('كيف أطلب') ||
        (normalized.contains('أطلب') && normalized.contains('كذلك')) ||
        (normalized.contains('commander') && normalized.contains('produit')) ||
        (normalized.contains('commander') && normalized.contains('article')) ||
        normalized.contains('how do i order') ||
        normalized.contains('order a') ||
        normalized.contains('buy a') ||
        normalized.contains('acheter') ||
        normalized.contains('commander')) {
      return _localizedText(
        ar: 'للطلب: اختر المنتج -> اضغط إضافة إلى السلة -> اذهب إلى السلة -> أتمم عملية الدفع واملأ العنوان ووسيلة الشحن. [[ACTION:open_items]]',
        en: 'To order: choose the product -> tap Add to Cart -> go to the cart -> complete checkout and fill in the address and shipping method. [[ACTION:open_items]]',
        fr: 'Pour commander un produit : recherchez le produit souhaité, consultez sa fiche et choisissez la quantité, puis cliquez sur « Ajouter au panier ». Ouvrez votre panier et vérifiez votre commande, cliquez sur « Commander », renseignez vos informations de livraison, choisissez votre mode de paiement et confirmez la commande. Vous pourrez ensuite suivre son état depuis votre compte. [[ACTION:open_items]]',
      );
    }

    if (normalized.contains('مشكلة') ||
        normalized.contains('support') ||
        normalized.contains('help')) {
      return _localizedText(
        ar: 'صف لي المشكلة باختصار (مثلاً: فشل الدفع، خطأ في العنوان، أو منتج تالف) وسأرشدك للخطوات أو الشاشة المناسبة. [[ACTION:open_orders]]',
        en: 'Describe the issue briefly (for example: payment failure, address error, or damaged product) and I will guide you to the right steps or screen. [[ACTION:open_orders]]',
        fr: 'Décrivez brièvement le problème (par exemple : échec du paiement, erreur d’adresse ou produit endommagé) et je vous guiderai vers les bonnes étapes ou l’écran approprié. [[ACTION:open_orders]]',
      );
    }

    return _localizedText(
      ar: 'أستطيع المساعدة في البحث عن منتجات، متابعة الطلبات، العروض، والدفع. صِف سؤالك أو اكتب اختصارًا مثل "كم عدد المنتجات" أو "كيف أُلغي طلبًا".',
      en: 'I can help with product search, order updates, offers, and payment. Describe your question or type a shortcut like “how many products” or “how do I cancel an order”.',
      fr: 'Je peux vous aider pour la recherche de produits, le suivi des commandes, les offres et le paiement. Décrivez votre question ou tapez un raccourci comme « combien de produits » ou « comment annuler une commande ».',
    );
  }

  Future<String> _buildEnhancedReply(String input) async {
    final String normalized = input.toLowerCase();

    try {
      final dynamic homeResp = await _homeData.getData();
      final Map<String, dynamic>? home =
          (homeResp is Map && homeResp['status'] == 'success')
          ? Map<String, dynamic>.from(homeResp)
          : null;

      // product count + categories
      if (normalized.contains('كم عدد') ||
          normalized.contains('عدد المنتجات')) {
        if (home != null && home.containsKey('items')) {
          final List items = home['items'] is List ? home['items'] : [];
          final List cats = home['categories'] is List
              ? home['categories']
              : [];
          final String topCats = cats
              .take(3)
              .map(
                (c) => (c is Map)
                    ? (c['categories_name'] ?? c['categoriesName'] ?? '')
                    : c.toString(),
              )
              .where((s) => (s ?? '').toString().isNotEmpty)
              .join('، ');
          return _localizedText(
            ar: 'لدينا ${items.length} منتجًا متاحًا${topCats.isNotEmpty ? ' — أبرز الأقسام: $topCats.' : '.'} يمكنك فتح المتجر لعرضها. [[ACTION:open_items]]',
            en: 'We have ${items.length} available products${topCats.isNotEmpty ? ' - top categories: $topCats.' : '.'} You can open the store to view them. [[ACTION:open_items]]',
            fr: 'Nous avons ${items.length} produits disponibles${topCats.isNotEmpty ? ' - principales catégories : $topCats.' : '.'} Vous pouvez ouvrir la boutique pour les voir. [[ACTION:open_items]]',
          );
        }
      }

      // top products
      if (normalized.contains('الأكثر مبيع') ||
          normalized.contains('top') ||
          normalized.contains('best')) {
        if (home != null && home.containsKey('items_top_selling')) {
          final List top = home['items_top_selling'] is List
              ? home['items_top_selling']
              : [];
          if (top.isNotEmpty) {
            final names = top
                .take(4)
                .map(
                  (e) => (e is Map)
                      ? (e['items_name'] ?? e['itemsName'] ?? '')
                      : e.toString(),
                )
                .where((s) => (s ?? '').toString().isNotEmpty)
                .join('، ');
            return _localizedText(
              ar: 'أكثر المنتجات طلبًا حاليًا: $names. افتح صفحة "الأكثر مبيعًا" لرؤية التفاصيل. [[ACTION:open_items]]',
              en: 'Top requested products right now: $names. Open the “Top Selling” page to see details. [[ACTION:open_items]]',
              fr: 'Produits les plus demandés actuellement : $names. Ouvrez la page « Meilleures ventes » pour voir les détails. [[ACTION:open_items]]',
            );
          }
        }
      }

      // offers
      if (normalized.contains('عرض') ||
          normalized.contains('عروض') ||
          normalized.contains('تخفيض')) {
        final String _uid = _currentUserId() ?? '';
        final dynamic offersResp = await _offerData.getData(_uid);
        if (offersResp is Map &&
            offersResp['status'] == 'success' &&
            offersResp['data'] is List &&
            (offersResp['data'] as List).isNotEmpty) {
          final List data = offersResp['data'];
          final names = data
              .take(4)
              .map(
                (e) => (e is Map)
                    ? (e['offers_title'] ?? e['title'] ?? '')
                    : e.toString(),
              )
              .where((s) => (s ?? '').toString().isNotEmpty)
              .join('، ');
          return _localizedText(
            ar: 'العروض الحالية: $names. يمكنك مراجعة قسم العروض للحصول على التفاصيل. [[ACTION:open_offers]]',
            en: 'Current offers: $names. You can review the offers section for details. [[ACTION:open_offers]]',
            fr: 'Offres actuelles : $names. Vous pouvez consulter la section des offres pour plus de détails. [[ACTION:open_offers]]',
          );
        }
      }

      // favorites, cart, addresses, orders fallback (use existing handlers via _handleServerQuestion)
      // if none matched, return empty to allow canned reply
    } catch (_) {
      // ignore and fallback
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColor.backgroundcolor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColor.black,
        centerTitle: false,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColor.primaryColor, AppColor.thirdColor],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.smart_toy_outlined, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _localizedText(
                      ar: 'مساعد Sifonet',
                      en: 'Sifonet Assistant',
                      fr: 'Assistant Sifonet',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColor.black,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _localizedText(
                      ar: 'ردود فورية داخل التطبيق',
                      en: 'Instant in-app answers',
                      fr: 'Réponses instantanées dans l’application',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColor.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xfff6f7fb), AppColor.backgroundcolor],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColor.thirdColor.withOpacity(0.12),
                        child: Icon(
                          Icons.question_answer,
                          color: AppColor.secondColor,
                          size: 18,
                        ),
                      ),
                      title: Text(
                        _localizedText(
                          ar: 'أسئلة سريعة',
                          en: 'Quick Questions',
                          fr: 'Questions rapides',
                        ),
                        style: TextStyle(
                          color: AppColor.grey2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      children: [
                        SizedBox(
                          height: _quickPrompts.length * 56.0 > 220
                              ? 220
                              : _quickPrompts.length * 56.0,
                          child: ListView.separated(
                            itemCount: _quickPrompts.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 8),
                            itemBuilder: (context, i) {
                              final prompt = _quickPrompts[i];
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                title: Text(
                                  prompt['label']!,
                                  style: TextStyle(
                                    color: AppColor.black,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.chevron_right,
                                  color: AppColor.grey,
                                ),
                                onTap: () => _sendMessage(prompt['value']),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final _ChatMessage message = _messages[index];
                  return _MessageBubble(message: message);
                },
              ),
            ),
            if (_isSending)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  _localizedText(
                    ar: 'المساعد يكتب...',
                    en: 'Assistant is typing...',
                    fr: 'L’assistant est en train d’écrire...',
                  ),
                  style: TextStyle(color: AppColor.grey, fontSize: 12),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: _localizedText(
                              ar: 'اكتب سؤالك هنا...',
                              en: 'Type your question here...',
                              fr: 'Tapez votre question ici...',
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: AppColor.primaryColor,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: _isSending ? null : _sendMessage,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Icon(
                              _isSending
                                  ? Icons.hourglass_top
                                  : Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  _ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final Alignment alignment = message.isUser
        ? Alignment.centerRight
        : Alignment.centerLeft;
    final Color bubbleColor = message.isUser
        ? AppColor.primaryColor
        : Colors.white;
    // detect action marker like [[ACTION:open_favorites]] or [[ACTION:open_order:1234]]
    final actionRegex = RegExp(r"\[\[ACTION:([^\]]+)\]\]");
    final match = actionRegex.firstMatch(message.text);
    String displayText = message.text;
    String? action;
    String? payload;
    if (match != null) {
      final actionFull = match.group(1)!;
      final parts = actionFull.split(':');
      action = parts.first;
      if (parts.length > 1) payload = parts.sublist(1).join(':');
      displayText = message.text.replaceAll(match.group(0)!, '').trim();
    }

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(message.isUser ? 18 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayText,
              style: TextStyle(
                color: message.isUser ? Colors.white : AppColor.black,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            if (action != null) ...[
              Wrap(
                spacing: 8,
                children: [
                  if (action == 'open_offers')
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColor.primaryColor.withOpacity(0.12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () => Get.toNamed(AppRoute.offers),
                      child: Text(
                        _localizedText(
                          ar: 'العروض',
                          en: 'Offers',
                          fr: 'Offres',
                        ),
                        style: TextStyle(color: AppColor.primaryColor),
                      ),
                    ),
                  if (action == 'open_items')
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColor.primaryColor.withOpacity(0.12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () => Get.toNamed(AppRoute.items),
                      child: Text(
                        _localizedText(
                          ar: 'المتجر',
                          en: 'Store',
                          fr: 'Boutique',
                        ),
                        style: TextStyle(color: AppColor.primaryColor),
                      ),
                    ),
                  if (action == 'open_favorites')
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColor.primaryColor.withOpacity(0.12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () => Get.toNamed(AppRoute.myfavroite),
                      child: Text(
                        _localizedText(
                          ar: 'فتح المفضلة',
                          en: 'Open favorites',
                          fr: 'Ouvrir les favoris',
                        ),
                        style: TextStyle(color: AppColor.primaryColor),
                      ),
                    ),
                  if (action == 'open_cart')
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColor.primaryColor.withOpacity(0.12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () => Get.toNamed(AppRoute.cart),
                      child: Text(
                        _localizedText(
                          ar: 'فتح السلة',
                          en: 'Open cart',
                          fr: 'Ouvrir le panier',
                        ),
                        style: TextStyle(color: AppColor.primaryColor),
                      ),
                    ),
                  if (action == 'open_addresses')
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColor.primaryColor.withOpacity(0.12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () => Get.toNamed(AppRoute.addressview),
                      child: Text(
                        _localizedText(
                          ar: 'عناويني',
                          en: 'My addresses',
                          fr: 'Mes adresses',
                        ),
                        style: TextStyle(color: AppColor.primaryColor),
                      ),
                    ),
                  if (action == 'open_orders')
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColor.primaryColor.withOpacity(0.12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () => Get.toNamed(AppRoute.orderspending),
                      child: Text(
                        _localizedText(
                          ar: 'الطلبات',
                          en: 'Orders',
                          fr: 'Commandes',
                        ),
                        style: TextStyle(color: AppColor.primaryColor),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Text(
              '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                color: message.isUser ? Colors.white70 : AppColor.grey,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
