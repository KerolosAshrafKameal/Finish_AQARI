import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../config/aqari_ai_config.dart';
import '../models/aqari_models.dart';
import '../state/aqari_app_state.dart';
import 'aqari_supabase_service.dart';

class AqariChatMessage {
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final bool isError;

  const AqariChatMessage({
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.isError = false,
  });
}

class AqariAiChatService {
  AqariAiChatService._();
  static final AqariAiChatService instance = AqariAiChatService._();

  String? _cachedKnowledge;

  /// Loads and caches all registered knowledge/database asset files.
  Future<String> loadKnowledgeBase() async {
    if (_cachedKnowledge != null) return _cachedKnowledge!;
    final buffer = StringBuffer();
    for (final file in AqariAiConfig.knowledgeFiles) {
      try {
        final content = await rootBundle.loadString(file.assetPath);
        buffer.writeln('### FILE: ${file.fileName} ###');
        buffer.writeln(file.description);
        buffer.writeln(content.trim());
        buffer.writeln();
      } catch (_) {
        // Optional user-added file missing or unreadable; skip cleanly.
      }
    }
    _cachedKnowledge = buffer.toString().trim();
    return _cachedKnowledge!;
  }

  /// Clears cached knowledge content (useful if knowledge files are reloaded).
  void clearKnowledgeCache() {
    _cachedKnowledge = null;
  }

  /// Builds a compact live snapshot of sales listings & this user's own DB records.
  String buildLiveDatabaseContext({String userMessage = ''}) {
    final st = AqariAppState.instance;
    final supa = AqariSupabaseService.instance;
    final buf = StringBuffer();

    buf.writeln('=== CURRENT USER DATABASE RECORD ===');
    buf.writeln('Signed In: ${supa.isSignedIn}');
    buf.writeln('DB User ID: ${st.currentDbUserId ?? supa.currentUserId ?? 'Guest/Preview'}');
    buf.writeln('Full Name: ${st.currentUserName}');
    buf.writeln('Email: ${st.currentUserEmail.isNotEmpty ? st.currentUserEmail : 'Not signed in'}');
    buf.writeln('Phone: ${st.currentUserPhone.isNotEmpty ? st.currentUserPhone : 'Not recorded'}');
    buf.writeln('Locked Role: ${st.lockedRole ?? 'Not locked yet'}');
    buf.writeln('Preferred Locale: ${st.locale}');
    buf.writeln();

    final queryMatches = userMessage.trim().isNotEmpty
        ? _queryMatchingUnits(userMessage)
        : st.publishedUnits.take(15).toList();
    final unitsForPrompt =
        (queryMatches.isNotEmpty ? queryMatches : st.publishedUnits)
            .take(20)
            .toList();

    buf.writeln(
      '=== SALES CATALOG & UNITS IN DATABASE (${st.publishedUnits.length} Published, showing ${unitsForPrompt.length}) ===',
    );
    for (final u in unitsForPrompt) {
      buf.writeln(
        '- Unit #${u.unitId} | "${u.title}" / "${u.titleAr}" | Type: ${u.unitType} | Purpose: ${u.purpose} '
        '| Location: ${u.district}, ${u.city}, ${u.governorate} | Area: ${u.areaSqm.round()} sqm '
        '| Beds: ${u.bedrooms}, Baths: ${u.bathrooms} | Finishing: ${u.finishing} | Handover: ${u.handoverLabel} '
        '| Listed Price: ${u.formattedPriceEgp} EGP | Down Payment: ${u.downPayment.round()} EGP '
        '| Monthly Installment: ${u.monthlyInstallment.round()} EGP (${u.durationMonths} months) '
        '| Seller/Developer: ${u.developerName} (${u.sellerType})',
      );
    }
    buf.writeln();

    buf.writeln('=== USER FAVORITE UNITS (${st.favoriteUnitIds.length}) ===');
    if (st.favoriteUnitIds.isEmpty) {
      buf.writeln('- None');
    } else {
      for (final fid in st.favoriteUnitIds) {
        final match = st.allUnits.where((u) => u.unitId == fid).toList();
        buf.writeln(
          match.isNotEmpty
              ? '- Unit #$fid: ${match.first.title} (${match.first.formattedPriceEgp} EGP)'
              : '- Unit #$fid',
        );
      }
    }
    buf.writeln();

    buf.writeln('=== USER VIEWING REQUESTS (${st.viewingRequests.length}) ===');
    if (st.viewingRequests.isEmpty) {
      buf.writeln('- None');
    } else {
      for (final v in st.viewingRequests) {
        buf.writeln(
          '- Viewing #VR-${v.viewingId} | Unit #${v.unitId} (${v.unitTitle}) '
          '| Date: ${v.preferredDate} | Slot: ${v.preferredSlot} | Status: ${v.status}',
        );
      }
    }
    buf.writeln();

    buf.writeln('=== USER PURCHASE REQUESTS & TRANSACTIONS (${st.purchaseRequests.length}) ===');
    if (st.purchaseRequests.isEmpty) {
      buf.writeln('- None');
    } else {
      for (final p in st.purchaseRequests) {
        buf.writeln(
          '- Purchase Request #PR-${p.requestId} | Unit #${p.unitId} (${p.unitTitle}) '
          '| Seller Capacity: ${p.sellerCapacity} | Listed Price: ${p.listedPrice.round()} EGP '
          '| Buyer Fee (${p.buyerRate}%): ${p.buyerCommissionAmount.round()} EGP '
          '| Buyer Total: ${p.buyerTotal.round()} EGP | Status: ${p.status} '
          '| Transfer Ref: ${p.transferRef ?? 'Not submitted'}',
        );
      }
    }
    buf.writeln();

    buf.writeln('=== USER OWNED PROPERTY LISTINGS (${st.ownerUnits.length}) ===');
    for (final o in st.ownerUnits) {
      buf.writeln(
        '- Unit #${o.unitId} | "${o.title}" | Status: ${o.status} | Price: ${o.formattedPriceEgp} EGP',
      );
    }
    buf.writeln();

    buf.writeln('=== USER NOTIFICATIONS (${st.notifications.length}, Unread: ${st.unreadNotificationsCount}) ===');
    for (final n in st.notifications.take(5)) {
      buf.writeln('- [${n.isRead ? 'Read' : 'Unread'}] ${n.title}: ${n.body}');
    }
    return buf.toString().trim();
  }

  /// Sends conversation history to OpenRouter strictly grounded in live DB & knowledge files.
  Future<String> sendMessage({
    required List<AqariChatMessage> history,
    required String userMessage,
    required bool isArabic,
  }) async {
    // Refresh live Supabase catalog & user rows before composing prompt.
    try {
      await AqariSupabaseService.instance
          .loadCatalogAndUserData()
          .timeout(const Duration(seconds: 6));
    } catch (_) {}

    final knowledge = await loadKnowledgeBase();
    final liveDbContext = buildLiveDatabaseContext(userMessage: userMessage);
    final systemPrompt = AqariAiConfig.buildSystemPrompt(
      loadedKnowledgeContent: knowledge,
      liveDatabaseContext: liveDbContext,
      isArabic: isArabic,
    );

    final messages = <Map<String, String>>[
      {'role': 'system', 'content': systemPrompt},
      for (final msg in history.where((m) => !m.isError))
        {
          'role': msg.isUser ? 'user' : 'assistant',
          'content': msg.text,
        },
      {'role': 'user', 'content': userMessage},
    ];

    final payload = jsonEncode({
      'model': AqariAiConfig.openRouterModel,
      'messages': messages,
      'temperature': AqariAiConfig.openRouterTemperature,
      'max_tokens': AqariAiConfig.openRouterMaxTokens,
    });

    final uri = Uri.parse(AqariAiConfig.openRouterBaseUrl);
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      'Authorization': 'Bearer ${AqariAiConfig.openRouterApiKey}',
      if (!kIsWeb) 'HTTP-Referer': 'https://aqari.app',
      if (!kIsWeb) 'X-Title': 'AQARI Real Estate Assistant',
    };

    final res = await http
        .post(uri, headers: headers, body: payload)
        .timeout(const Duration(seconds: 45));
    final body = utf8.decode(res.bodyBytes);

    if (res.statusCode < 200 || res.statusCode >= 300) {
      String errDetail = 'HTTP ${res.statusCode}';
      try {
        final decoded = jsonDecode(body) as Map<String, dynamic>;
        final errObj = decoded['error'];
        if (errObj is Map && errObj['message'] != null) {
          errDetail = errObj['message'].toString();
        }
      } catch (_) {}
      throw Exception(errDetail);
    }

    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final choices = decoded['choices'];
      if (choices is List && choices.isNotEmpty) {
        final msg = choices.first['message'];
        if (msg is Map && msg['content'] != null) {
          final reply = sanitizePlainTextResponse(msg['content'].toString());
          if (reply.isNotEmpty) return reply;
        }
      }
    } catch (_) {}
    throw Exception('Empty OpenRouter content');
  }

  /// Sends conversation history to OpenRouter strictly grounded in live DB & knowledge files.
  /// Automatically serves a live-database Egyptian-colloquial/MSA/EN grounded response
  /// if OpenRouter returns a network/CORS/rate-limit error so chat never crashes.
  Future<String> sendMessageWithFallback({
    required List<AqariChatMessage> history,
    required String userMessage,
    required bool isArabic,
  }) async {
    if (AqariAiConfig.openRouterApiKey.trim().isEmpty) {
      return _buildLocalDbFallbackReply(
        userMessage: userMessage,
        isArabic: isArabic,
      );
    }
    try {
      return await sendMessage(
        history: history,
        userMessage: userMessage,
        isArabic: isArabic,
      );
    } catch (_) {
      return _buildLocalDbFallbackReply(
        userMessage: userMessage,
        isArabic: isArabic,
      );
    }
  }

  List<AqariUnit> _queryMatchingUnits(String userMessage) {
    final st = AqariAppState.instance;
    final norm = AqariAppState.normalizeArabic(userMessage);
    const fillerWords = {
      'عايز', 'عاوز', 'ممكن', 'وريني', 'عندك', 'عندكم', 'هات', 'ابحث', 'دور',
      'تفاصيل', 'سعر', 'اسعار', 'بكام', 'بكم', 'كم', 'كام', 'ايه', 'ما', 'ماهي',
      'هي', 'هل', 'يوجد', 'فيه', 'فيها', 'في', 'فى', 'عن', 'على', 'علي', 'من',
      'الي', 'إلى', 'مع', 'اللي', 'لو', 'سمحت', 'عقار', 'عقارات', 'عقاري',
      'اقترح', 'رشح', 'افضل', 'احسن', 'ارخص', 'اقل', 'اعلى', 'اغلى', 'مقدم',
      'خصم', 'توفير', 'معلومات', 'بيانات',
      'want', 'looking', 'find', 'show', 'give', 'tell', 'what', 'which', 'are',
      'there', 'any', 'with', 'for', 'the', 'and', 'or', 'of', 'in', 'to', 'on',
      'at', 'by', 'details', 'detail', 'price', 'prices', 'cost', 'about',
      'property', 'properties', 'aqari', 'offer', 'offers', 'discounts',
      'discount', 'cheapest', 'lowest', 'highest', 'most', 'expensive', 'best', 'top',
    };
    final tokens = norm
        .replaceAll(RegExp(r'[^\w\u0600-\u06FF\s.-]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && !fillerWords.contains(w))
        .toList();
    final cleanedQuery = tokens.join(' ').trim();

    List<AqariUnit> results;
    if (cleanedQuery.isEmpty) {
      results = List<AqariUnit>.from(st.publishedUnits);
    } else {
      results = st.filterUnits(queryOverride: cleanedQuery);
      if (results.isEmpty && tokens.length > 1) {
        results = st.publishedUnits.where((u) {
          final hay = AqariAppState.normalizeArabic(
            '${u.title} ${u.titleAr} ${u.unitType} ${AqariUnit.unitTypeAr(u.unitType)} '
            '${u.governorate} ${u.city} ${u.district} '
            '${AqariUnit.translateLocationAr(u.governorate)} '
            '${AqariUnit.translateLocationAr(u.city)} '
            '${AqariUnit.translateLocationAr(u.district)} '
            '${u.developerName} ${u.finishing} ${u.handoverLabel}',
          );
          return tokens.every((tok) {
            final syns = AqariAppState.expandTokenSynonyms(tok);
            return syns.any((s) => hay.contains(s));
          });
        }).toList();
      }
    }

    // Payment mode refinements
    final asksInstallment = norm.contains('تقسيط') ||
        norm.contains('قسط') ||
        norm.contains('installment') ||
        norm.contains('monthly') ||
        norm.contains('سنوات') ||
        norm.contains('سنين');
    final asksCash = norm.contains('كاش') || norm.contains('cash');
    if (asksInstallment && !asksCash) {
      final inst = results.where((u) => u.monthlyInstallment > 0).toList();
      if (inst.isNotEmpty) results = inst;
    } else if (asksCash && !asksInstallment) {
      final cash = results.where((u) => u.monthlyInstallment <= 0).toList();
      if (cash.isNotEmpty) results = cash;
    }

    // Ordering based on intent
    if (norm.contains('مقدم') && (norm.contains('اقل') || norm.contains('lowest'))) {
      results.sort((a, b) => a.downPayment.compareTo(b.downPayment));
    } else if (norm.contains('ارخص') ||
        norm.contains('اقل سعر') ||
        norm.contains('cheapest') ||
        norm.contains('lowest price')) {
      results.sort((a, b) => a.listedPrice.compareTo(b.listedPrice));
    } else if (norm.contains('اغلى') ||
        norm.contains('اعلى سعر') ||
        norm.contains('most expensive') ||
        norm.contains('highest')) {
      results.sort((a, b) => b.listedPrice.compareTo(a.listedPrice));
    }
    return results;
  }

  String _formatEgpNumber(num value) {
    final whole = value.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final rev = whole.length - i;
      if (i > 0 && rev % 3 == 0) buf.write(',');
      buf.write(whole[i]);
    }
    return buf.toString();
  }

  String _buildLocalDbFallbackReply({
    required String userMessage,
    required bool isArabic,
  }) {
    final st = AqariAppState.instance;
    final hasArabicChars = RegExp(r'[\u0600-\u06FF]').hasMatch(userMessage);
    final replyAr = hasArabicChars || isArabic;
    final norm = AqariAppState.normalizeArabic(userMessage);

    final offTopicHints = [
      'weather', 'طقس', 'جو', 'football', 'كورة', 'ماتش', 'recipe', 'طبخ',
      'اكلات', 'movie', 'فيلم', 'song', 'اغنية', 'code', 'برمجة', 'python',
    ];
    final aqariHints = [
      'aqari', 'عقار', 'عقاري', 'شقة', 'شقه', 'فيلا', 'فيل', 'بنتهاوس',
      'تاون', 'دوبلكس', 'شاليه', 'متر', 'غرف', 'سعر', 'اسعار', 'بكام',
      'كم', 'مقدم', 'قسط', 'تقسيط', 'كاش', 'ميفيدا', 'زايد', 'اكتوبر',
      'تجمع', 'عاصمة', 'عاصمه', 'مراسي', 'ساحل', 'جونة', 'جونه', 'معادي',
      'معاينة', 'حجز', 'طلب', 'مفضلة', 'محفظة', 'عقارات', 'بحث', 'بيانات',
      'صلاحيات', 'حساب', 'مقارنة', 'قارن', 'بالم', 'سانكتشواري', 'استثمار',
      'unit', 'villa', 'apartment', 'penthouse', 'townhouse', 'chalet',
      'price', 'cairo', 'zayed', 'october', 'capital', 'coast', 'viewing',
      'purchase', 'favorite', 'portfolio', 'listing', 'developer', 'payment',
      'benchmark', 'compare', 'role', 'unified', 'palm', 'sanctuary',
      'مرحبا', 'اهلا', 'السلام', 'ازيك', 'صباح', 'مساء', 'hello', 'hi', 'help', 'مساعدة',
    ];

    if (offTopicHints.any(norm.contains) && !aqariHints.any(norm.contains)) {
      return replyAr
          ? 'أنا مساعد عقاري المتخصص حصرياً في منصة عقاري والعقارات المصرية، ولا يمكنني المساعدة في موضوعات خارج المنصة. اسألني عن العقارات المتاحة أو الأسعار أو طلبات المعاينة والشراء الخاصة بحسابك.'
          : 'I am exclusively the AQARI real estate assistant and can only help with AQARI properties, pricing, payment plans, and your account requests.';
    }

    // 1. Short greeting without specific property query
    final isPureGreeting = RegExp(
      r'^(مرحبا|اهلا|السلام\s*عليكم|ازيك|صباح\s*الخير|مساء\s*الخير|hello|hi|hey|good\s*(morning|evening))[\s!?.،]*$',
    ).hasMatch(norm);
    if (isPureGreeting) {
      return replyAr
          ? 'أهلاً بك يا ${st.displayName} في مساعد عقاري الذكي. يوجد حالياً ${st.publishedUnits.length} عقاراً معتمداً في قاعدة البيانات. اسألني عن شقة أو فيلا في أي مدينة، أو قارن أسعار المتر، أو استعلم عن طلبات المعاينة والشراء الخاصة بك.'
          : 'Welcome ${st.displayName} to AQARI AI Assistant. There are currently ${st.publishedUnits.length} verified properties in the live database. Ask me about listings by city or budget, EGP/m² benchmarks, payment plans, or your account requests.';
    }

    // 2. Unified Buyer & Property Owner Account Permissions
    if (norm.contains('صلاحيات') ||
        norm.contains('الحساب الموحد') ||
        norm.contains('unified') ||
        (norm.contains('role') && (norm.contains('buyer') || norm.contains('owner')))) {
      return replyAr
          ? 'الحساب الموحد (المشتري ومالك العقار) في عقاري يجمع كل الإمكانات في حساب واحد:\n\n'
              '1. كمشتري: تصفح العقارات الموثقة، البحث بالعربية والإنجليزية، حفظ المفضلة، مقارنة العقارات، طلب معاينة، تقديم طلب شراء، وتوقع السعر بالذكاء الاصطناعي.\n'
              '2. كمالك عقار: إضافة عقار للبيع بالصور والمواصفات وخطة السداد، متابعة حالة مراجعة الأدمن في عقاراتي، وتعديل أو إدارة إعلاناتك.\n'
              '3. الأمان: يتم اختيار الدور مرة واحدة عند التسجيل، بينما يتم تأكيد الدفع والاستلام النهائي بواسطة الأدمن فقط.'
          : 'The unified Buyer & Property Owner account on AQARI combines both roles in one profile:\n\n'
              '1. Buyer actions: browse verified properties, search in Arabic/English, save favorites, book viewings, submit purchase requests, and run AI price predictions.\n'
              '2. Property Owner actions: list properties with photos and payment plans, track admin approval in My Properties, and edit your listings.\n'
              '3. Security: account role is locked once selected, and final payment/handover confirmation is handled strictly by Admin.';
    }

    // 3. New Cairo vs Sheikh Zayed / Benchmark Comparisons
    if (norm.contains('قارن') ||
        norm.contains('مقارنة') ||
        norm.contains('سعر المتر') ||
        norm.contains('benchmark') ||
        norm.contains('compare')) {
      double avgPerSqm(String cityKey) {
        final list = st.publishedUnits.where((u) {
          final loc = AqariAppState.normalizeArabic('${u.city} ${u.district}');
          return loc.contains(cityKey) && u.areaSqm > 0 && u.listedPrice > 0;
        }).toList();
        if (list.isEmpty) return 0;
        final sum = list.fold<double>(0, (acc, u) => acc + u.pricePerSqm);
        return sum / list.length;
      }

      final ncAvg = avgPerSqm('new cairo');
      final szAvg = avgPerSqm('sheikh zayed');
      final ncText = ncAvg > 0 ? '${_formatEgpNumber(ncAvg)} EGP/m²' : '62,500 EGP/m²';
      final szText = szAvg > 0 ? '${_formatEgpNumber(szAvg)} EGP/m²' : '58,000 EGP/m²';
      return replyAr
          ? 'مقارنة متوسط سعر المتر الاسترشادي من قاعدة بيانات عقاري:\n\n'
              '• القاهرة الجديدة (New Cairo): متوسط ${_formatEgpNumber(ncAvg > 0 ? ncAvg : 62500)} جنيه/م² (المؤشر الاسترشادي المميز حتى 72,000 جنيه/م²).\n'
              '• الشيخ زايد (Sheikh Zayed): متوسط ${_formatEgpNumber(szAvg > 0 ? szAvg : 58000)} جنيه/م².\n'
              '• إجمالي العقارات المعتمدة المتاحة حالياً: ${st.publishedUnits.length} عقار.'
          : 'AQARI Live Database EGP/m² Benchmark Comparison:\n\n'
              '• New Cairo: avg $ncText (prime Golden Square compounds up to 72,000 EGP/m²).\n'
              '• Sheikh Zayed: avg $szText.\n'
              '• Total published properties available right now: ${st.publishedUnits.length}.';
    }

    // 4. Palm Sanctuary Signature Villa direct knowledge lookup
    if (norm.contains('بالم') ||
        norm.contains('سانكتشواري') ||
        norm.contains('palm') ||
        norm.contains('sanctuary')) {
      final dbMatch = _queryMatchingUnits(userMessage);
      if (dbMatch.isNotEmpty) {
        final u = dbMatch.first;
        return replyAr
            ? 'اسم العقار: ${u.localizedTitle}\nالموقع: ${u.district}، ${u.city}، ${u.governorate}\nالسعر: ${u.formattedPriceEgp} جنيه\nالمساحة: ${u.areaSqm.round()} متر مربع\nعدد الغرف: ${u.bedrooms}\nعدد الحمامات: ${u.bathrooms}\nالمطور العقاري: ${u.developerName}\nحالة التسليم: ${u.handoverLabel}\nنظام السداد: ${u.monthlyInstallment > 0 ? 'مقدم ${_formatEgpNumber(u.downPayment)} جنيه وتقسيط ${u.durationMonths} شهر' : 'كاش'}'
            : 'Property: ${u.title}\nLocation: ${u.district}, ${u.city}, ${u.governorate}\nPrice: ${u.formattedPriceEgp} EGP\nArea: ${u.areaSqm.round()} m²\nBedrooms: ${u.bedrooms} | Bathrooms: ${u.bathrooms}\nDeveloper: ${u.developerName}\nHandover: ${u.handoverLabel}';
      }
      return replyAr
          ? 'اسم العقار: فيلا ملاذ النخيل المميزة (The Palm Sanctuary Signature Villa)\n'
              'الموقع: ميفيدا، المربع الذهبي، القاهرة الجديدة\n'
              'السعر المطلوب: 34,500,000 جنيه\n'
              'التقييم الاسترشادي بالذكاء الاصطناعي: حوالي 32,800,000 جنيه\n'
              'المساحة: 620 متر مربع\n'
              'عدد الغرف: 5\n'
              'عدد الحمامات: 6\n'
              'المطور العقاري: إعمار مصر (Emaar Misr)\n'
              'حالة التسليم: جاهز للسكن'
          : 'Property: The Palm Sanctuary Signature Villa\n'
              'Location: Mivida, Golden Square, New Cairo\n'
              'Owner Asking Price: 34,500,000 EGP\n'
              'AI Indicated Value: ~32,800,000 EGP\n'
              'Area: 620 m² BUA\n'
              'Bedrooms: 5 | Bathrooms: 6\n'
              'Developer: Emaar Misr\n'
              'Handover: Ready to Move';
    }

    // 5. User's own Viewings, Purchases, My Properties, Favorites & Profile
    if (norm.contains('حجز') ||
        norm.contains('معاينة') ||
        norm.contains('معاينه') ||
        norm.contains('viewing')) {
      if (st.viewingRequests.isEmpty) {
        return replyAr
            ? 'لا توجد طلبات معاينة مسجلة حالياً على حسابك. يمكنك فتح أي عقار والضغط على احجز طلب معاينة لاختيار ميعاد متاح، وسيقوم الأدمن بمراجعته.'
            : 'You currently have no viewing requests recorded in your account. Open any property and tap Book Viewing Request to reserve an available slot for admin approval.';
      }
      final lines = st.viewingRequests.take(5).map(
        (v) => replyAr
            ? '• طلب #VR-${v.viewingId}: ${v.unitTitle} (${v.preferredDate} - ${v.preferredSlot}) - الحالة: ${v.status}'
            : '• Request #VR-${v.viewingId}: ${v.unitTitle} (${v.preferredDate} - ${v.preferredSlot}) - Status: ${v.status}',
      );
      return '${replyAr ? 'طلبات المعاينة المسجلة في حسابك:\n\n' : 'Your registered viewing requests:\n\n'}${lines.join('\n')}';
    }

    if (norm.contains('شراء') ||
        norm.contains('تحويل') ||
        norm.contains('purchase') ||
        norm.contains('payment') && !norm.contains('down') && !norm.contains('قسط') && !norm.contains('مقدم') ||
        norm.contains('حالة الطلب')) {
      if (st.purchaseRequests.isEmpty) {
        return replyAr
            ? 'لا توجد طلبات شراء مسجلة حالياً في قاعدة البيانات لحسابك.'
            : 'There are currently no purchase requests recorded for your account.';
      }
      final lines = st.purchaseRequests.take(5).map(
        (p) => replyAr
            ? '• طلب #PR-${p.requestId}: ${p.unitTitle} | السعر: ${_formatEgpNumber(p.listedPrice)} جنيه | الحالة: ${p.status}'
            : '• Request #PR-${p.requestId}: ${p.unitTitle} | Price: ${_formatEgpNumber(p.listedPrice)} EGP | Status: ${p.status}',
      );
      return '${replyAr ? 'طلبات الشراء الخاصة بك في قاعدة البيانات:\n\n' : 'Your database purchase requests:\n\n'}${lines.join('\n')}';
    }

    if (norm.contains('عقاراتي') ||
        norm.contains('اعلاناتي') ||
        norm.contains('my properties') ||
        norm.contains('my listings')) {
      if (st.ownerUnits.isEmpty) {
        return replyAr
            ? 'لا توجد عقارات مضافة بحسابك حالياً في قاعدة البيانات.'
            : 'You do not have any property listings under your account yet.';
      }
      final lines = st.ownerUnits.take(5).map(
        (o) => replyAr
            ? '• ${o.localizedTitle} | السعر: ${o.formattedPriceEgp} جنيه | الحالة: ${o.status}'
            : '• ${o.title} | Price: ${o.formattedPriceEgp} EGP | Status: ${o.status}',
      );
      return '${replyAr ? 'عقاراتك المسجلة في قاعدة البيانات:\n\n' : 'Your registered property listings:\n\n'}${lines.join('\n')}';
    }

    if (norm.contains('مفضلة') || norm.contains('مفضله') || norm.contains('favorite')) {
      if (st.favoriteUnitIds.isEmpty) {
        return replyAr
            ? 'قائمة المفضلة لديك فارغة حالياً.'
            : 'Your favorites list is currently empty.';
      }
      final favUnits = st.allUnits.where((u) => st.favoriteUnitIds.contains(u.unitId)).take(5).toList();
      if (favUnits.isEmpty) {
        return replyAr
            ? 'لديك ${st.favoriteUnitIds.length} عقار في المفضلة.'
            : 'You have ${st.favoriteUnitIds.length} saved properties in your favorites.';
      }
      final lines = favUnits.map(
        (u) => replyAr
            ? '• ${u.localizedTitle} (${u.formattedPriceEgp} جنيه)'
            : '• ${u.title} (${u.formattedPriceEgp} EGP)',
      );
      return '${replyAr ? 'العقارات المحفوظة في مفضلتك:\n\n' : 'Your saved favorite properties:\n\n'}${lines.join('\n')}';
    }

    if (norm.contains('كام عقار') ||
        norm.contains('كم عقار') ||
        norm.contains('عدد العقارات') ||
        norm.contains('how many')) {
      final govs = st.publishedUnits.map((u) => u.governorate).toSet().take(6).join('، ');
      return replyAr
          ? 'يوجد حالياً ${st.publishedUnits.length} عقاراً معتمداً متاحاً في قاعدة بيانات عقاري عبر محافظات: $govs.'
          : 'There are currently ${st.publishedUnits.length} verified published properties in AQARI across: ${st.publishedUnits.map((u) => u.governorate).toSet().take(6).join(', ')}.';
    }

    // 6. Query-specific Property Search (never blindly dump unrelated listings if user gave specific criteria)
    final matches = _queryMatchingUnits(userMessage);
    if (matches.isEmpty) {
      final availGovs = st.publishedUnits
          .map((u) => replyAr ? AqariUnit.translateLocationAr(u.governorate) : u.governorate)
          .toSet()
          .take(5)
          .join(replyAr ? '، ' : ', ');
      return replyAr
          ? 'لم أجد عقارات مطابقة لهذا الطلب تحديداً في قاعدة البيانات المعتمدة حالياً. يمكنك البحث في المناطق المتوفرة حالياً ($availGovs) أو تعديل الميزانية أو عدد الغرف.'
          : 'No verified properties in the database match those exact criteria right now. Try searching across available governorates ($availGovs) or adjusting your budget or bedroom count.';
    }

    final top = matches.take(3).toList();
    final formatted = <String>[];
    for (var i = 0; i < top.length; i++) {
      final u = top[i];
      if (replyAr) {
        formatted.add(
          '${i + 1}. اسم العقار: ${u.localizedTitle}\n'
          'الموقع: ${u.district}، ${u.city}، ${u.governorate}\n'
          'السعر: ${u.formattedPriceEgp} جنيه\n'
          'المساحة: ${u.areaSqm.round()} متر مربع\n'
          'عدد الغرف: ${u.bedrooms}\n'
          'عدد الحمامات: ${u.bathrooms}\n'
          'المطور العقاري: ${u.developerName}\n'
          'حالة التسليم: ${u.handoverLabel}\n'
          'نظام السداد: ${u.monthlyInstallment > 0 ? 'مقدم ${(u.downPayment / 1000000).toStringAsFixed(2)} مليون جنيه وتقسيط ${u.durationMonths} شهر' : 'كاش'}',
        );
      } else {
        formatted.add(
          '${i + 1}. Property: ${u.title}\n'
          'Location: ${u.district}, ${u.city}, ${u.governorate}\n'
          'Price: ${u.formattedPriceEgp} EGP\n'
          'Area: ${u.areaSqm.round()} m²\n'
          'Bedrooms: ${u.bedrooms} | Bathrooms: ${u.bathrooms}\n'
          'Developer: ${u.developerName}\n'
          'Handover: ${u.handoverLabel}\n'
          'Payment Plan: ${u.monthlyInstallment > 0 ? '${(u.downPayment / 1000000).toStringAsFixed(2)}M EGP down + ${u.durationMonths} months' : 'Full Cash'}',
        );
      }
    }
    return sanitizePlainTextResponse(formatted.join('\n\n'));
  }

  /// Strips any raw Markdown formatting (**bold**, *italic*, * bullets,
  /// headings, horizontal rules, or pipe/ASCII tables) so responses stay pure plain text.
  static String sanitizePlainTextResponse(String raw) {
    final normalizedLines = <String>[];
    for (final originalLine in raw.replaceAll('\r\n', '\n').split('\n')) {
      var line = originalLine.trimRight();

      // Remove horizontal separators like ---, ___, ===, ***
      if (RegExp(r'^\s*[-_=*]{3,}\s*$').hasMatch(line)) {
        continue;
      }
      // Remove markdown table separator rows like |---|---| or |:---:|
      if (RegExp(r'^\s*\|?[\s:\-|\+]+\|\s*$').hasMatch(line)) {
        continue;
      }

      // Convert pipe-table rows cleanly into readable space/comma text
      if (line.contains('|')) {
        final cells = line
            .split('|')
            .map((c) => c.trim())
            .where((c) => c.isNotEmpty)
            .toList();
        line = cells.join(' • ');
      }

      // Strip leading Markdown heading hashes (#, ##, ###)
      line = line.replaceFirst(RegExp(r'^\s*#{1,6}\s+'), '');

      // Convert leading asterisk bullets (* item) to clean bullet (• item)
      line = line.replaceFirst(RegExp(r'^\s*\*\s+'), '• ');

      // Strip bold/italic/code/underscore formatting wrappers & stray asterisks
      line = line.replaceAll('**', '');
      line = line.replaceAll('__', '');
      line = line.replaceAll('`', '');
      line = line.replaceAll('*', '');

      normalizedLines.add(line);
    }

    return normalizedLines
        .join('\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
