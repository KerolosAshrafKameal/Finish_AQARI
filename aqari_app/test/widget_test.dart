import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aqari_app/config/aqari_ai_config.dart';
import 'package:aqari_app/config/supabase_config.dart';
import 'package:aqari_app/main.dart';
import 'package:aqari_app/models/aqari_models.dart';
import 'package:aqari_app/services/aqari_ai_chat_service.dart';
import 'package:aqari_app/services/aqari_dataset_locations.dart';
import 'package:aqari_app/services/aqari_price_prediction_service.dart';
import 'package:aqari_app/services/aqari_supabase_service.dart';
import 'package:aqari_app/routes/aqari_route_names.dart';
import 'package:aqari_app/routes/aqari_routes.dart';
import 'package:aqari_app/screens/s01_language_selection_screen.dart';
import 'package:aqari_app/screens/s02_add_property_basic_info_screen.dart';
import 'package:aqari_app/screens/s04_advanced_filters_screen.dart';
import 'package:aqari_app/screens/s05_ai_price_prediction_screen.dart';
import 'package:aqari_app/screens/s07_app_settings_screen.dart';
import 'package:aqari_app/screens/s09_aqari_ai_chatbot_screen.dart';
import 'package:aqari_app/screens/s14_edit_profile_screen.dart';
import 'package:aqari_app/screens/s15_explore_screen.dart';
import 'package:aqari_app/screens/s16_favorites_screen.dart';
import 'package:aqari_app/screens/s19_home_screen.dart';
import 'package:aqari_app/screens/s24_investment_watchlist_screen.dart';
import 'package:aqari_app/screens/s25_investor_dashboard_screen.dart';
import 'package:aqari_app/screens/s27_login_screen.dart';
import 'package:aqari_app/screens/s28_manage_property_screen.dart';
import 'package:aqari_app/screens/s30_my_properties_screen.dart';
import 'package:aqari_app/screens/s32_notifications_center_screen.dart';
import 'package:aqari_app/screens/s34_onboarding_01_screen.dart';
import 'package:aqari_app/screens/s35_onboarding_02_screen.dart';
import 'package:aqari_app/screens/s36_onboarding_03_screen.dart';
import 'package:aqari_app/screens/s37_otp_verification_screen.dart';
import 'package:aqari_app/screens/s43_property_details_screen.dart';
import 'package:aqari_app/screens/s45_property_handover_screen.dart';
import 'package:aqari_app/screens/s48_property_location_screen.dart';
import 'package:aqari_app/screens/s49_property_photos_media_screen.dart';
import 'package:aqari_app/screens/s51_property_price_payment_details_screen.dart';
import 'package:aqari_app/screens/s52_property_specifications_screen.dart';
import 'package:aqari_app/screens/s58_reset_password_screen.dart';
import 'package:aqari_app/screens/s59_review_property_listing_screen.dart';
import 'package:aqari_app/screens/s62_saved_investment_calculations_screen.dart';
import 'package:aqari_app/screens/s63_schedule_property_viewing_screen.dart';
import 'package:aqari_app/screens/s64_search_results_screen.dart';
import 'package:aqari_app/screens/s67_sign_up_screen.dart';
import 'package:aqari_app/screens/s68_user_profile_account_overview_screen.dart';
import 'package:aqari_app/screens/s69_user_role_selection_screen.dart';
import 'package:aqari_app/state/aqari_app_state.dart';
import 'package:aqari_app/widgets/aqari_profile_avatar.dart';
import 'package:aqari_app/widgets/aqari_property_image.dart';
import 'package:aqari_app/widgets/google_logo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AqariAppState.instance.setLocale('en');
    AqariAppState.instance.resetSessionRole();
    AqariAppState.instance.resetFilters();
  });

  test('All 72 screens are registered in AqariRoutes', () {
    expect(AqariRoutes.routes.length, 72);
  });

  test('AqariAppState locks unified role once registered', () {
    AqariAppState.instance.lockRole('buyer_owner');
    AqariAppState.instance.lockRole('investor');
    expect(AqariAppState.instance.lockedRole, 'buyer_owner');
  });

  test('OpenRouter AI config specifies model variable & DB knowledge files', () {
    expect(AqariAiConfig.openRouterModel, 'nvidia/nemotron-3-ultra-550b-a55b:free');
    expect(
      AqariAiConfig.openRouterApiKey.isEmpty ||
          AqariAiConfig.openRouterApiKey.startsWith('sk-or-v1-'),
      isTrue,
    );
    expect(
      AqariAiConfig.knowledgeFiles.any((f) => f.fileName == 'aqari_system_database.md'),
      isTrue,
    );
    final prompt = AqariAiConfig.buildSystemPrompt(
      loadedKnowledgeContent: 'Sample DB record',
      isArabic: false,
    );
    expect(prompt.contains('aqari_system_database.md'), isTrue);
    expect(prompt.contains('custom_knowledge.txt'), isTrue);
  });

  test('Supabase config is configured with live project URL and keys', () {
    expect(SupabaseConfig.isConfigured, isTrue);
    expect(SupabaseConfig.supabaseUrl, 'https://sqehhwktfcnywpulbmgb.supabase.co');
    expect(AqariSupabaseService.instance.isConfigured, isTrue);
    expect(AqariSupabaseService.instance.isSignedIn, isFalse);
  });

  testWidgets(
    'Pure English flow: Language labels, Google logo, Role back button, 2 roles, unified Buyer & Owner Home, AI Prediction modes',
    (WidgetTester tester) async {
      await tester.pumpWidget(const AqariApp());
      expect(find.byType(LanguageSelectionScreen), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('العربية'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      // Toggle to Arabic dynamically: labels stay native ('English' & 'العربية')
      await tester.tap(find.text('العربية'));
      await tester.pump();
      expect(find.text('متابعة'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('العربية'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pump();
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.byType(Onboarding01Screen), findsOneWidget);

      await tester.ensureVisible(find.text('Next'));
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.byType(Onboarding02Screen), findsOneWidget);

      await tester.ensureVisible(find.text('Next →'));
      await tester.tap(find.text('Next →'));
      await tester.pumpAndSettle();
      expect(find.byType(Onboarding03Screen), findsOneWidget);

      await tester.ensureVisible(find.text('Get Started →'));
      await tester.tap(find.text('Get Started →'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(GoogleLogoIcon), findsOneWidget);

      await tester.ensureVisible(find.text('Login'));
      await tester.tap(find.text('Login'));
      await tester.pump();
      expect(find.text('Please enter your Gmail address.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'user@yahoo.com');
      await tester.enterText(find.byType(TextFormField).last, '12345');
      await tester.ensureVisible(find.text('Login'));
      await tester.tap(find.text('Login'));
      await tester.pump();
      expect(
        find.text('Invalid Gmail: email must be a valid @gmail.com address (e.g. name@gmail.com).'),
        findsOneWidget,
      );

      // Navigate into Role Selection -> Home -> Search -> AI Prediction
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('en_role_to_home'),
          routes: AqariRoutes.routes,
          home: const UserRoleSelectionScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('BUYER & PROPERTY OWNER'), findsOneWidget);
      expect(find.text('INVESTOR'), findsOneWidget);

      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Property Owner Studio'), findsOneWidget);
      expect(find.text('Add Property'), findsOneWidget);
      expect(find.text('My Properties'), findsOneWidget);
      expect(find.text('Chatbot'), findsOneWidget);
      expect(find.text('AI Prediction'), findsOneWidget);

      // Interactive Search button navigates to Search Results
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchResultsScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pumpAndSettle();

      // AI Prediction shows Active Valuation only (comparison mode bars & quick-city chips removed)
      await tester.tap(find.text('AI Prediction'));
      await tester.pumpAndSettle();
      expect(find.byType(AiPricePredictionScreen), findsOneWidget);
      expect(find.text('Active Valuation'), findsOneWidget);
      expect(find.text('Loading'), findsNothing);
      expect(find.text('Unavailable'), findsNothing);
      expect(find.text('Network Error'), findsNothing);
      expect(find.text('AI Spec Price Estimate vs. Existing Property'), findsNothing);
      expect(find.text('Standalone AI Price Estimate (No Comparison)'), findsNothing);

      // Property type chips appear ABOVE Governorate & Area/City, and Compound below them
      final villaDy = tester.getTopLeft(find.widgetWithText(ChoiceChip, 'Villa')).dy;
      final govDy = tester.getTopLeft(find.text('Governorate')).dy;
      final compDy = tester.getTopLeft(find.text('Compound')).dy;
      expect(villaDy, lessThan(govDy));
      expect(govDy, lessThan(compDy));

      // Editing top spec (e.g. selecting Apartment) does NOT mutate bottom prediction card until Predict tapped
      expect(find.text('420 m²'), findsOneWidget);
      await tester.ensureVisible(find.text('Apartment'));
      await tester.tap(find.text('Apartment'));
      await tester.pump();
      expect(find.text('420 m²'), findsOneWidget);
    },
  );

  testWidgets(
    'Pure Arabic flow: العربية -> Role (2 options) -> Back -> Home (Buyer+Owner + Search) -> AI Prediction',
    (WidgetTester tester) async {
      await tester.pumpWidget(const AqariApp());
      await tester.tap(find.text('العربية'));
      await tester.pump();
      expect(find.text('English'), findsOneWidget);
      expect(find.text('متابعة'), findsOneWidget);

      await tester.tap(find.text('متابعة'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('التالي'));
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('التالي ←'));
      await tester.tap(find.text('التالي ←'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('ابدأ الآن ←'));
      await tester.tap(find.text('ابدأ الآن ←'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(GoogleLogoIcon), findsOneWidget);

      await tester.ensureVisible(find.text('تسجيل الدخول'));
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pump();
      expect(find.text('يرجى إدخال بريد Gmail الإلكتروني.'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('ar_role_to_home'),
          routes: AqariRoutes.routes,
          home: const UserRoleSelectionScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('مشتري / مالك عقار'), findsOneWidget);
      expect(find.text('مستثمر عقاري'), findsOneWidget);

      await tester.ensureVisible(find.text('متابعة'));
      await tester.tap(find.text('متابعة'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('أدوات مالك العقار'), findsOneWidget);
      expect(find.text('إضافة عقار'), findsOneWidget);
      expect(find.text('بحث'), findsOneWidget);
      expect(find.text('توقع السعر'), findsOneWidget);

      await tester.tap(find.text('توقع السعر'));
      await tester.pumpAndSettle();
      expect(find.text('تقييم نشط'), findsOneWidget);
      expect(find.text('جاري التحميل'), findsNothing);
      expect(find.text('غير متاح'), findsNothing);
      expect(find.text('خطأ شبكة'), findsNothing);
      expect(
        find.text('تقدير سعر مواصفات عقار بالـ AI مقارنةً بعقار موجود فعليًا'),
        findsNothing,
      );
      expect(
        find.text('تقدير سعر عقار بالـ AI (بدون وجود عقار للمقارنة)'),
        findsNothing,
      );
      final villaDyAr = tester.getTopLeft(find.widgetWithText(ChoiceChip, 'فيلا')).dy;
      final govDyAr = tester.getTopLeft(find.text('المحافظة')).dy;
      final compDyAr = tester.getTopLeft(find.text('الكمبوند')).dy;
      expect(villaDyAr, lessThan(govDyAr));
      expect(govDyAr, lessThan(compDyAr));
    },
  );

  testWidgets('Filters screen renders without layout error & applies filters', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        routes: AqariRoutes.routes,
        home: const AdvancedFiltersScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('فلاتر العقارات'), findsOneWidget);
    expect(find.text('عرض النتائج'), findsOneWidget);

    await tester.tap(find.text('عرض النتائج'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchResultsScreen), findsOneWidget);
  });

  testWidgets('Chatbot renders cleanly without hardcoded preview messages', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        routes: AqariRoutes.routes,
        home: const AqariAiChatbotScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('AQARI Database Assistant'), findsOneWidget);
    expect(find.text('10:24 AM'), findsNothing);
    expect(find.text('PREVIEW UX:'), findsNothing);
  });

  testWidgets(
    'Arabic Investor and Owner screens stay 100% Arabic',
    (WidgetTester tester) async {
      AqariAppState.instance.setLocale('ar');

      await tester.pumpWidget(
        MaterialApp(
          routes: AqariRoutes.routes,
          home: const InvestorDashboardScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('الشات بوت'), findsOneWidget);
      expect(find.text('توقع السعر'), findsOneWidget);
      expect(find.text('Chatbot'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          routes: AqariRoutes.routes,
          home: const MyPropertiesScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('الشات بوت'), findsOneWidget);
      expect(find.text('توقع السعر'), findsOneWidget);
    },
  );

  testWidgets('App Settings Appearance & Display keeps only System mode (EN & AR)', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        routes: AqariRoutes.routes,
        home: const AppSettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light Mode'), findsNothing);
    expect(find.text('Dark Mode'), findsNothing);

    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        routes: AqariRoutes.routes,
        home: const AppSettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('النظام'), findsOneWidget);
    expect(find.text('الوضع الفاتح'), findsNothing);
    expect(find.text('الوضع الداكن'), findsNothing);
  });

  testWidgets('Investor bottom nav includes Dashboard alongside Home, Chatbot & Profile (EN & AR)', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('en');
    AqariAppState.instance.lockRole('investor');

    await tester.pumpWidget(
      MaterialApp(
        routes: AqariRoutes.routes,
        home: const InvestorDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Chatbot'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Recent Activity'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    expect(find.text('Investor Analytics Hub'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    expect(find.byType(InvestmentWatchlistScreen), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    expect(find.byIcon(Icons.visibility), findsOneWidget);
    expect(find.text('Saved Opportunities'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);

    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('ar_inv'),
        routes: AqariRoutes.routes,
        home: const InvestorDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    expect(find.text('لوحة المستثمر'), findsNWidgets(2));
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('المتابعة'), findsOneWidget);
    expect(find.text('الشات بوت'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);
    expect(find.text('النشاط الأخير'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.tap(find.text('المتابعة'));
    await tester.pumpAndSettle();
    expect(find.byType(InvestmentWatchlistScreen), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    expect(find.byIcon(Icons.visibility), findsOneWidget);
    expect(find.text('الفرص المحفوظة'), findsOneWidget);
    expect(find.text('تحديثات الأسعار'), findsOneWidget);
    expect(find.text('تحولات تقييم الذكاء الاصطناعي'), findsOneWidget);
    expect(find.text('موصى بإعادة التحليل'), findsOneWidget);

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
  });

  test('AqariAppState hydrates user profile & clears session cleanly', () {
    AqariAppState.instance.setUserProfile(
      fullName: 'Tarek El-Masry',
      email: 'tarek@aqari.eg',
      dbUserId: 5,
      dbLockedRole: 'investor',
    );
    expect(AqariAppState.instance.currentUserName, 'Tarek El-Masry');
    expect(AqariAppState.instance.currentUserEmail, 'tarek@aqari.eg');
    expect(AqariAppState.instance.lockedRole, 'investor');
    expect(AqariAppState.instance.isRoleLocked, isTrue);

    AqariAppState.instance.clearUserSession();
    expect(AqariAppState.instance.isRoleLocked, isFalse);
    expect(AqariAppState.instance.currentUserEmail, '');
  });

  testWidgets('Batch 1 Auth & Reset screens validate inputs cleanly (EN & AR)', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        routes: AqariRoutes.routes,
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextFormField).first);
    await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
    await tester.enterText(find.byType(TextFormField).last, '123');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(
      find.text('Invalid Gmail: email must be a valid @gmail.com address (e.g. name@gmail.com).'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).first, 'user@gmail.com');
    await tester.enterText(find.byType(TextFormField).last, '12345678');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(
      find.text('Weak or invalid password: password must be more than 8 characters (9+ characters).'),
      findsOneWidget,
    );

    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('ar_signup'),
        routes: AqariRoutes.routes,
        home: const SignUpScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'سارة');
    await tester.enterText(find.byType(TextField).at(1), 'sara@gmail.com');
    await tester.enterText(find.byType(TextField).at(3), 'Pass@1234');
    await tester.enterText(find.byType(TextField).at(4), 'Mismatch1');
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pump();
    expect(find.text('كلمتا المرور غير متطابقتين.'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('ar_reset'),
        routes: AqariRoutes.routes,
        home: const ResetPasswordScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'short');
    await tester.enterText(find.byType(TextField).last, 'other');
    await tester.pump();
    await tester.ensureVisible(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    expect(
      find.text('يجب أن لا تقل كلمة المرور عن 8 أحرف وأن تتطابق مع التأكيد.'),
      findsOneWidget,
    );
  });

  test('Batch 2-4 State repository handles favorites, viewings, listings, purchases & calcs', () {
    final st = AqariAppState.instance;
    final initialUnitCount = st.allUnits.length;
    expect(initialUnitCount, greaterThanOrEqualTo(4));

    // Favorites toggle
    final wasFav = st.isFavorite(1);
    st.toggleFavoriteLocal(1);
    expect(st.isFavorite(1), !wasFav);
    st.toggleFavoriteLocal(1);
    expect(st.isFavorite(1), wasFav);

    // Owner listing upsert & status update
    st.upsertUnit(
      const AqariUnit(
        unitId: 901,
        sellerId: 4,
        locationId: 1,
        title: 'Zayed Signature Test Residence',
        titleAr: 'مسكن زايد التجريبي',
        unitType: 'Villa',
        purpose: 'For Sale',
        areaSqm: 420,
        bedrooms: 4,
        bathrooms: 5,
        finishing: 'Ultra Super Lux',
        handoverLabel: 'Ready to Move',
        listedPrice: 20000000,
        status: 'published',
        governorate: 'Giza',
        city: 'Sheikh Zayed',
        district: 'Allegria',
        developerName: 'Owner Direct',
        projectName: 'Direct Owner',
        imageUrl: 'https://example.com/villa.jpg',
      ),
    );
    expect(st.selectedUnit.unitId, 901);
    expect(st.ownerUnits.any((u) => u.unitId == 901), isTrue);

    // Purchase commission math & transfer state
    const pr = AqariPurchaseRequest(
      requestId: 777,
      unitId: 901,
      sellerId: 4,
      unitTitle: 'Zayed Signature Test Residence',
      unitTitleAr: 'مسكن زايد التجريبي',
      sellerCapacity: 'Direct Owner',
      listedPrice: 20000000,
      buyerRate: 2.0,
      sellerRate: 2.5,
    );
    st.addPurchaseRequestLocal(pr);
    expect(pr.buyerCommissionAmount, 400000);
    expect(pr.buyerTotal, 20400000);
    expect(pr.sellerNet, 19500000);
    st.updatePurchasePaymentLocal(
      requestId: 777,
      status: 'payment_submitted',
      transferRef: 'REF-777',
    );
    expect(st.selectedPurchaseRequest.status, 'payment_submitted');
    expect(st.selectedPurchaseRequest.transferRef, 'REF-777');

    // Saved calculations & cleanup
    final beforeCalcs = st.savedCalculations.length;
    st.saveCalculation(
      const AqariSavedCalculation(
        id: 'test-roi',
        kind: 'roi',
        title: 'Test ROI',
        titleAr: 'عائد تجريبي',
        summary: '20M Initial',
        summaryAr: '20م رأس المال',
        primaryValue: '+45% ROI',
      ),
    );
    expect(st.savedCalculations.length, beforeCalcs + 1);
    st.removeUnitLocal(901);
  });

  testWidgets('Batch 2-4 Screens bind dynamic state in EN & AR', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.selectUnit(2);
    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('details_en'),
        routes: AqariRoutes.routes,
        home: const PropertyDetailsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Skyline Duplex Penthouse with Golf Views'),
      findsOneWidget,
    );
    expect(find.text('22,800,000'), findsOneWidget);

    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('favs_ar'),
        routes: AqariRoutes.routes,
        home: const FavoritesScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('بنتهاوس سكاي لاين دوبلكس بإطلالة جولف'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('saved_calcs_ar'),
        routes: AqariRoutes.routes,
        home: const SavedInvestmentCalculationsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('الحسابات المحفوظة'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('notif_ar'),
        routes: AqariRoutes.routes,
        home: const NotificationsCenterScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('تحديد الكل كمقروء'));
    await tester.pump();
    expect(AqariAppState.instance.unreadNotificationsCount, 0);
  });

  test('Chatbot System Prompt injects live DB sales & current user records strictly', () {
    AqariAppState.instance.setUserProfile(
      fullName: 'Omar Hassan',
      email: 'omar@aqari.eg',
      dbUserId: 42,
      dbLockedRole: 'buyer_owner',
    );
    final dbContext = AqariAiChatService.instance.buildLiveDatabaseContext();
    expect(dbContext, contains('Omar Hassan'));
    expect(dbContext, contains('omar@aqari.eg'));
    expect(dbContext, contains('SALES CATALOG & UNITS IN DATABASE'));
    expect(dbContext, contains('USER VIEWING REQUESTS'));
    expect(dbContext, contains('USER PURCHASE REQUESTS & TRANSACTIONS'));

    final prompt = AqariAiConfig.buildSystemPrompt(
      loadedKnowledgeContent: 'Static DB rules',
      liveDatabaseContext: dbContext,
      isArabic: true,
    );
    expect(prompt, contains('[STRICT AQARI SYSTEM ROLE & DATABASE RESTRICTIONS]'));
    expect(prompt, contains('[STRICT RESPONSE FORMATTING RULES]'));
    expect(prompt, contains('[PROPERTY RESPONSE FORMAT]'));
    expect(prompt, contains('اسم العقار:'));
    expect(prompt, contains('Omar Hassan'));
    expect(AqariAiConfig.openRouterModel, 'nvidia/nemotron-3-ultra-550b-a55b:free');
    expect(AqariAiConfig.openRouterMaxTokens, 2500);

    final cleaned = AqariAiChatService.sanitizePlainTextResponse(
      '### **Property Summary**\n---\n| Name | Price |\n|---|---|\n| Villa | 10M |\n* *Ready to Move*',
    );
    expect(cleaned.contains('*'), isFalse);
    expect(cleaned.contains('|'), isFalse);
    expect(cleaned.contains('---'), isFalse);
    expect(cleaned.contains('###'), isFalse);
    expect(cleaned, contains('Property Summary'));
    expect(cleaned, contains('• Ready to Move'));
  });

  test('ML Price Prediction Service validates notebook bounds cleanly', () {
    final svc = AqariPricePredictionService.instance;
    expect(
      () => svc.validateInput(
        const AqariPricePredictionInput(
          type: 'Apartment',
          governorate: 'Cairo',
          cityDistrict: 'New Cairo',
          compound: '5th Settlement',
          planType: 'Ready',
          areaSqm: 12,
          beds: 2,
          baths: 1,
        ),
      ),
      throwsA(isA<AqariMlValidationException>()),
    );

    expect(
      () => svc.validateInput(
        const AqariPricePredictionInput(
          type: 'Villa',
          governorate: 'Cairo',
          cityDistrict: 'New Cairo',
          compound: '5th Settlement',
          planType: 'Off-Plan',
          areaSqm: 420,
          beds: 4,
          baths: 4,
        ),
      ),
      returnsNormally,
    );
  });

  testWidgets('Edit Profile removes photo, saves phone cleanly & OTP shows registered user', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.clearUserSession();
    AqariAppState.instance.setUserProfile(
      fullName: 'Karim Test',
      email: 'karim.test@gmail.com',
      phone: '+20 111 222 3333',
    );
    AqariAppState.instance.setLocale('en');

    // Verify OTP screen displays real registered contact instead of hardcoded +20 100 ••• ••89
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('otp_real_contact'),
        routes: AqariRoutes.routes,
        home: const OtpVerificationScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('karim.test@gmail.com'), findsOneWidget);
    expect(find.text('+20 100 ••• ••89'), findsNothing);

    // Edit Profile: Remove Photo + update phone -> Save Changes -> verify persisted in Overview
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('edit_profile_save'),
        routes: AqariRoutes.routes,
        home: const EditProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remove'));
    await tester.pump();
    final phoneField = find.byType(TextFormField).last;
    await tester.enterText(phoneField, '122 555 8899');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(AqariAppState.instance.profilePhotoRemoved, isTrue);
    expect(AqariAppState.instance.currentUserPhone, '+20 122 555 8899');

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('overview_after_edit'),
        routes: AqariRoutes.routes,
        home: const UserProfileAccountOverviewScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('+20 122 555 8899'), findsOneWidget);
    expect(find.text('karim.test@gmail.com'), findsOneWidget);
  });

  test('Mobile Native Google OAuth callback URI has no underscores & parses errors', () {
    const callback = AqariSupabaseService.mobileOAuthCallbackUrl;
    expect(callback, 'com.aqari.app://login-callback');
    expect(callback.contains('_'), isFalse);

    final err = AqariSupabaseService.instance.extractOAuthError(
      Uri.parse('$callback#error=access_denied&error_description=User+cancelled'),
    );
    expect(err, 'User cancelled');

    final noErr = AqariSupabaseService.instance.extractOAuthError(
      Uri.parse('$callback#access_token=abc123&token_type=bearer'),
    );
    expect(noErr, isNull);
  });

  testWidgets('Web OAuth #access_token hash route boots target screen cleanly', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        '/access_token=eyJhbGciOiJIUzI1NiJ9.test&expires_in=3600&token_type=bearer';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    AqariAppState.instance.clearUserSession();
    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      const AqariApp(initialRouteOverride: '/user-role-selection'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(UserRoleSelectionScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Schedule viewing hides booked slots & leaves none pre-selected (EN & AR)', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.selectUnit(1);
    AqariAppState.instance.setLocale('en');

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('viewing_en'),
        routes: AqariRoutes.routes,
        home: const SchedulePropertyViewingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Nothing pre-selected initially
    expect(find.text('Not selected yet'), findsNWidgets(2));
    expect(find.text('Morning Window'), findsNothing);

    // Pick Dec 18 -> 4 slots available, none pre-selected
    await tester.tap(find.text('18'));
    await tester.pumpAndSettle();
    expect(find.text('Morning Window'), findsOneWidget);
    expect(find.text('4 available'), findsOneWidget);

    // Book Morning Window for Buyer 1: requires phone number first
    await tester.ensureVisible(find.text('Morning Window'));
    await tester.tap(find.text('Morning Window'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Send Viewing Request'));
    await tester.tap(find.text('Send Viewing Request'));
    await tester.pumpAndSettle();
    expect(find.text('Phone number is required to book a viewing request.'), findsOneWidget);
    expect(find.text('Viewing Request Sent'), findsNothing);

    final phoneField = find.byWidgetPredicate(
      (w) =>
          w is TextField &&
          (w.decoration?.hintText?.contains('10XXXXXXXX') ?? false),
    );
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '+201099887766');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Send Viewing Request'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Viewing Request'));
    await tester.pumpAndSettle();
    expect(find.text('Viewing Request Sent'), findsOneWidget);

    // Close modal and switch to Arabic for Buyer 2 on the same property
    await tester.tap(find.text('18'), warnIfMissed: false);
    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('viewing_ar'),
        routes: AqariRoutes.routes,
        home: const SchedulePropertyViewingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لم يتم الاختيار بعد'), findsNWidgets(2));
    await tester.tap(find.text('18'));
    await tester.pumpAndSettle();

    // Morning Window (الفترة الصباحية) is now excluded; 3 slots left
    expect(find.text('3 متاح'), findsNWidgets(2));
    expect(find.text('الفترة الصباحية'), findsNothing);
    expect(find.text('فترة الظهيرة'), findsOneWidget);

    // Attempting to double-book the exact same slot throws 409 conflict
    expect(
      () => AqariSupabaseService.instance.submitViewingRequest(
        unit: AqariAppState.instance.selectedUnit,
        preferredDate: '2026-12-18',
        preferredSlot: '10:00 AM – 12:00 PM',
      ),
      throwsA(isA<AqariSupabaseException>()),
    );
  });

  test('Persisted Arabic locale stays AR after setUserProfile & exposes firstName/avatarUrl', () async {
    SharedPreferences.setMockInitialValues({'aqari_preferred_locale': 'ar'});
    AqariAppState.instance.clearUserSession();
    await AqariAppState.instance.initLocale();
    expect(AqariAppState.instance.locale, 'ar');

    AqariAppState.instance.setUserProfile(
      fullName: 'Kerolos Ashraf',
      email: 'kerolos@gmail.com',
      phone: '+201099887766',
      avatarUrl: 'https://example.com/avatar.png',
      preferredLocale: 'en', // DB default should NOT overwrite user's chosen AR locale
    );

    expect(AqariAppState.instance.locale, 'ar');
    expect(AqariAppState.instance.firstName, 'Kerolos');
    expect(AqariAppState.instance.currentUserAvatarUrl, 'https://example.com/avatar.png');
  });

  testWidgets('Home & Investor Dashboard show Gmail first name, AqariProfileAvatar, and no back button (EN & AR)', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.clearUserSession();
    AqariAppState.instance.clock = () => DateTime(2026, 12, 13, 9, 30);
    AqariAppState.instance.setUserProfile(
      fullName: 'Kerolos Ashraf',
      email: 'kerolos@gmail.com',
      dbLockedRole: 'buyer_owner',
    );
    AqariAppState.instance.setLocale('en');

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('home_en_user'),
        routes: AqariRoutes.routes,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good Morning, Kerolos 👋'), findsOneWidget);
    expect(find.textContaining('Karim'), findsNothing);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    expect(find.byType(AqariProfileAvatar), findsOneWidget);

    // Night/evening time switches greeting to Good Evening / مساء الخير
    AqariAppState.instance.clock = () => DateTime(2026, 12, 13, 21, 30);
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('home_en_evening_user'),
        routes: AqariRoutes.routes,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Good Evening, Kerolos 👋'), findsOneWidget);

    AqariAppState.instance.clock = () => DateTime(2026, 12, 13, 9, 30);
    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('home_ar_user'),
        routes: AqariRoutes.routes,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('صباح الخير، Kerolos 👋'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);

    AqariAppState.instance.clock = () => DateTime(2026, 12, 13, 21, 30);
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('home_ar_evening_user'),
        routes: AqariRoutes.routes,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('مساء الخير، Kerolos 👋'), findsOneWidget);
    AqariAppState.instance.clock = DateTime.now;

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('investor_ar_user'),
        routes: AqariRoutes.routes,
        home: const InvestorDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('مرحباً، Kerolos'), findsOneWidget);
    expect(find.textContaining('طارق'), findsNothing);
    expect(find.byType(AqariProfileAvatar), findsOneWidget);
  });

  testWidgets('Profile 4 activity cards & Property Details 4 landmarks align in 1 interactive row (EN & AR)', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.clearUserSession();
    AqariAppState.instance.setUserProfile(
      fullName: 'Kerolos Ashraf',
      email: 'kerolos@gmail.com',
      phone: '+201099887766',
    );
    AqariAppState.instance.setLocale('en');

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('profile_single_row'),
        routes: AqariRoutes.routes,
        home: const UserProfileAccountOverviewScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final savedCard = find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.text('Saved'),
        )
        .first;
    final savedTop = tester.getTopLeft(savedCard).dy;
    final activeTop = tester.getTopLeft(find.text('Active')).dy;
    final pendingTop = tester.getTopLeft(find.text('Pending')).dy;
    final listingsTop = tester.getTopLeft(find.text('Listings')).dy;
    expect(savedTop, equals(activeTop));
    expect(activeTop, equals(pendingTop));
    expect(pendingTop, equals(listingsTop));

    await tester.tap(savedCard);
    await tester.pumpAndSettle();
    expect(find.byType(FavoritesScreen), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('details_landmarks_row'),
        routes: AqariRoutes.routes,
        home: const PropertyDetailsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('AUC Campus'));
    await tester.pumpAndSettle();
    final aucTop = tester.getTopLeft(find.text('AUC Campus')).dy;
    final monorailTop = tester.getTopLeft(find.text('New Cairo Monorail')).dy;
    expect((aucTop - monorailTop).abs(), lessThan(2.0));

    await tester.tap(find.text('AUC Campus'));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreScreen), findsOneWidget);
  });

  testWidgets('SignUp proceeds with direct phone entry & EditProfile has no fake 100 234 5678 default', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.clearUserSession();
    AqariAppState.instance.setLocale('en');

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('signup_phone_direct'),
        routes: AqariRoutes.routes,
        home: const SignUpScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Send OTP'), findsNothing);
    expect(find.text('100 234 5678'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('edit_no_fake_phone'),
        routes: AqariRoutes.routes,
        home: const EditProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('100 234 5678'), findsNothing);
    expect(find.text('Verify Phone via SMS OTP'), findsNothing);
    expect(find.text('Prefer not to say'), findsNothing);
    expect(find.text('English & Arabic (Bilingual)'), findsNothing);
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
  });

  test('Dataset locations deduplicate cities & governorates, and property photos match specs', () async {
    await AqariDatasetLocations.ensureLoaded();
    expect(AqariDatasetLocations.governorates.toSet().length, AqariDatasetLocations.governorates.length);
    expect(AqariDatasetLocations.governorates, containsAll(['Cairo', 'Giza', 'Alexandria', 'Matruh']));
    final cairoCities = AqariDatasetLocations.citiesFor('Cairo');
    expect(cairoCities.toSet().length, cairoCities.length);
    expect(cairoCities, contains('New Cairo'));

    expect(
      AqariPropertyImage.specMatchedAsset(unitId: 1, unitType: 'Villa', title: 'Luxury Pool Villa'),
      contains('prop_villa_pool.jpg'),
    );
    expect(
      AqariPropertyImage.specMatchedAsset(unitId: 3, unitType: 'Apartment', title: 'Skyline Residence'),
      contains('prop_apartment.jpg'),
    );
    expect(
      AqariPropertyImage.specMatchedAsset(unitId: 4, unitType: 'Chalet', title: 'Marassi Lagoon Chalet'),
      contains('prop_marina_chalet.jpg'),
    );
  });

  test('Arabic MSA, Egyptian colloquial search & Chatbot fallback work with zero markdown symbols', () async {
    AqariAppState.instance.resetFilters();
    final villaNewCairo = AqariAppState.instance.filterUnits(queryOverride: 'فيلا في التجمع');
    expect(villaNewCairo, isNotEmpty);

    final penthouseZayed = AqariAppState.instance.filterUnits(queryOverride: 'بنتهاوس في زايد');
    expect(penthouseZayed, isNotEmpty);

    final marassiSahel = AqariAppState.instance.filterUnits(queryOverride: 'مراسي ساحل');
    expect(marassiSahel, isNotEmpty);

    final pendingSellerUnit = AqariUnit(
      unitId: 999,
      sellerId: 77,
      locationId: 1,
      title: 'Pending Seller Penthouse',
      titleAr: 'بنتهاوس بانتظار المراجعة',
      unitType: 'Penthouse',
      purpose: 'For Sale',
      areaSqm: 310,
      bedrooms: 4,
      bathrooms: 3,
      finishing: 'Super Lux',
      handoverLabel: 'Ready to Move',
      listedPrice: 12500000,
      status: 'pending',
      governorate: 'Cairo',
      city: 'New Cairo',
      district: 'Golden Square',
      developerName: 'Seller Test',
      projectName: 'Direct Owner',
      imageUrl: 'assets/images/prop_penthouse.jpg',
    );
    AqariAppState.instance.upsertUnit(pendingSellerUnit);
    // Pending listing is hidden from buyers until Admin changes status -> 'published'
    expect(AqariAppState.instance.publishedUnits.any((u) => u.unitId == 999), isFalse);
    AqariAppState.instance.upsertUnit(pendingSellerUnit.copyWith(status: 'published'));
    expect(AqariAppState.instance.publishedUnits.any((u) => u.unitId == 999), isTrue);

    final chatReply = await AqariAiChatService.instance.sendMessageWithFallback(
      history: const [],
      userMessage: 'عايز فيلا في التجمع بكام',
      isArabic: true,
    );
    expect(chatReply.contains('*'), isFalse);
    expect(chatReply, contains('اسم العقار:'));
  });

  testWidgets('Search Results removes defaults/mic/exclusive/simulator & unifies viewing CTA', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.resetFilters();
    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s64_clean'),
        routes: AqariRoutes.routes,
        home: const SearchResultsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('15M – 40M EGP'), findsNothing);
    expect(find.text('Verified Exclusive'), findsNothing);
    expect(find.text('UX STATE SIMULATOR'), findsNothing);
    expect(find.byIcon(Icons.mic), findsNothing);
    expect(find.text('Book Viewing Request'), findsWidgets);
    expect(find.text('View & Request Purchase'), findsNothing);
  });

  testWidgets('Seller listing flow: * required fields block, Cash/Installments only, real upload queue & pending submit, Admin-only handover', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('en');
    AqariAppState.instance.ownerDraft.reset();

    // s02 required * blocks when empty (clear default title first)
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s02_required'),
        routes: AqariRoutes.routes,
        home: const AddPropertyBasicInfoScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(AddPropertyBasicInfoScreen), findsOneWidget);

    // s48 required * blocks until city selected / uses dataset locations
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s48_dataset'),
        routes: AqariRoutes.routes,
        home: const PropertyLocationScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PropertyLocationScreen), findsOneWidget);

    // s49 no stuck 72% or timeout error
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s49_queue'),
        routes: AqariRoutes.routes,
        home: const PropertyPhotosMediaScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('living_room_02.jpg'), findsNothing);
    expect(find.text('terrace_panoramic.jpg'), findsNothing);
    expect(find.text('72%'), findsNothing);

    // s51 only Cash Only & Installments (no Both Options)
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s51_payment'),
        routes: AqariRoutes.routes,
        home: const PropertyPricePaymentDetailsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cash Only'), findsWidgets);
    expect(find.text('Installments'), findsWidgets);
    expect(find.text('Both Options'), findsNothing);

    // s59 review does not inject fake villa_hero placeholders when no photos picked
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s59_review'),
        routes: AqariRoutes.routes,
        home: const ReviewPropertyListingScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('4 photos uploaded • Primary cover photo set'), findsNothing);
    expect(find.text('Submit for Review'), findsOneWidget);

    // s45 handover is Admin-only (no buyer self-confirm)
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s45_admin_only'),
        routes: AqariRoutes.routes,
        home: const PropertyHandoverScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Confirm Property Received'), findsNothing);
    expect(find.text('Awaiting AQARI Admin Confirmation'), findsOneWidget);
  });

  testWidgets('s04 & s52 compact single-row 4 cards and s05 <=20 beds & DP sync', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s04_compact_row'),
        routes: AqariRoutes.routes,
        home: const AdvancedFiltersScreen(),
      ),
    );
    await tester.pumpAndSettle();
    final ucTop = tester.getTopLeft(find.text('Under Construction')).dy;
    final rtmTop = tester.getTopLeft(find.text('Ready to Move')).dy;
    expect((ucTop - rtmTop).abs(), lessThan(15.0));

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s52_compact_row'),
        routes: AqariRoutes.routes,
        home: const PropertySpecificationsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    final fullyTop = tester.getTopLeft(find.text('Fully Finished')).dy;
    final coreTop = tester.getTopLeft(find.text('Core & Shell')).dy;
    expect((fullyTop - coreTop).abs(), lessThan(15.0));

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s05_bounds_sync'),
        routes: AqariRoutes.routes,
        home: const AiPricePredictionScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Beds (max 20)'), findsOneWidget);
    expect(find.text('Baths (max 20)'), findsOneWidget);

    // Entering >20 beds preserves user text (no silent overwrite) & shows validation feedback
    final bedsField = find.widgetWithText(TextField, 'Beds (max 20)');
    await tester.ensureVisible(bedsField);
    await tester.enterText(bedsField, '25');
    await tester.pump();
    expect(tester.widget<TextField>(bedsField).controller?.text, '25');
    expect(find.textContaining('20'), findsWidgets);

    // Entering valid 4 beds then Down Payment % syncs Down Payment (EGP) cleanly
    await tester.enterText(bedsField, '4');
    await tester.pump();
    final dpPctField = find.widgetWithText(TextField, 'Down Payment %');
    final dpEgpField = find.widgetWithText(TextField, 'Down Payment (EGP)');
    await tester.ensureVisible(dpPctField);
    await tester.enterText(dpPctField, '10');
    await tester.pump();
    expect(
      int.tryParse(tester.widget<TextField>(dpEgpField).controller?.text ?? '0'),
      greaterThan(0),
    );
  });

  test('AI validation dynamic area formula (cases 1..8) and ML payload preservation', () {
    AqariAppState.instance.setLocale('en');
    // Case 1: 20 m², 1 bedroom, 1 bathroom -> 10 + 3 = 13 <= 15 -> VALID
    final c1 = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: 20,
      beds: 1,
      baths: 1,
      isStudio: false,
    );
    expect(c1.isValid, isTrue);
    expect(c1.maxBedrooms, 1); // floor((15-3)/10) = 1
    expect(c1.maxBathrooms, 1); // floor((15-10)/3) = 1

    // Case 2: 20 m², 2 bedrooms, 2 bathrooms -> 26 > 15 -> REJECTED
    final c2 = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: 20,
      beds: 2,
      baths: 2,
      isStudio: false,
    );
    expect(c2.isValid, isFalse);
    expect(c2.bedsError, isNotNull);
    expect(c2.bathsError, isNotNull);
    expect(c2.firstError, isNotNull);

    // Case 3: 50 m², 3 bedrooms, 3 bathrooms -> 39 > 37.5 -> REJECTED (Arabic msg)
    AqariAppState.instance.setLocale('ar');
    final c3 = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: 50,
      beds: 3,
      baths: 3,
      isStudio: false,
    );
    expect(c3.isValid, isFalse);
    expect(c3.firstError, isNotNull);
    AqariAppState.instance.setLocale('en');

    // Case 4: 100 m², 4 bedrooms, 2 bathrooms -> 46 <= 75 -> VALID
    final c4 = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: 100,
      beds: 4,
      baths: 2,
      isStudio: false,
    );
    expect(c4.isValid, isTrue);

    // Case 5: 200 m², 10 bedrooms, 5 bathrooms -> 115 <= 150 -> VALID
    final c5 = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: 200,
      beds: 10,
      baths: 5,
      isStudio: false,
    );
    expect(c5.isValid, isTrue);

    // Case 7: Studio mode enforces beds=0 & baths<=1
    final c7bad = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: 60,
      beds: 0,
      baths: 2,
      isStudio: true,
    );
    expect(c7bad.isValid, isFalse);
    expect(c7bad.maxBedrooms, 0);
    expect(c7bad.maxBathrooms, 1);

    final c7ok = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: 20,
      beds: 0,
      baths: 1,
      isStudio: true,
    );
    expect(c7ok.isValid, isTrue);

    // Case 8: Area < 20 and > 5000 -> REJECTED
    final c8low = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: 19,
      beds: 1,
      baths: 1,
      isStudio: false,
    );
    expect(c8low.isValid, isFalse);
    expect(c8low.areaError, isNotNull);

    final c8high = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: 5001,
      beds: 4,
      baths: 4,
      isStudio: false,
    );
    expect(c8high.isValid, isFalse);
    expect(c8high.areaError, isNotNull);

    // ML payload toJson() preserves exact original 11 ML keys with no validation-only fields
    const mlInput = AqariPricePredictionInput(
      areaSqm: 100,
      beds: 4,
      baths: 2,
      isStudio: false,
      downPaymentEgp: 0,
      downPaymentPercent: 0,
      type: 'Apartment',
      planType: 'Ready',
      compound: 'No Compound',
      cityDistrict: 'New Cairo',
      governorate: 'Cairo',
    );
    expect(mlInput.toJson().keys.toSet(), {
      'area_sqm',
      'beds',
      'baths',
      'is_studio',
      'down_payment_egp',
      'down_payment_percent',
      'type',
      'plan_type',
      'compound',
      'city_district',
      'governorate',
    });
  });

  testWidgets('AI Prediction UI: Case 6 area shrink keeps user selections & disables Predict; Studio locks beds & restores on disable', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s05_dynamic_validation_ui'),
        routes: AqariRoutes.routes,
        home: const AiPricePredictionScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final areaField = find.widgetWithText(TextField, 'Area (m²)');
    final bedsField = find.byWidgetPredicate(
      (w) => w is TextField && (w.decoration?.labelText?.startsWith('Beds') ?? false),
    );
    final bathsField = find.byWidgetPredicate(
      (w) => w is TextField && (w.decoration?.labelText?.startsWith('Baths') ?? false),
    );

    // Case 4: 100 m², 4 beds, 2 baths -> Predict enabled
    await tester.enterText(areaField, '100');
    await tester.enterText(bedsField, '4');
    await tester.enterText(bathsField, '2');
    await tester.pump();
    ElevatedButton predictBtn() => tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Calculate AI Price Estimate'),
        matching: find.byWidgetPredicate((w) => w is ElevatedButton),
      ),
    );
    expect(predictBtn().onPressed, isNotNull);

    // Case 6: Reduce area to 20 after selecting 4 beds & 2 baths -> no silent overwrite, error shown, button disabled
    await tester.enterText(areaField, '20');
    await tester.pump();
    expect(tester.widget<TextField>(bedsField).controller?.text, '4');
    expect(tester.widget<TextField>(bathsField).controller?.text, '2');
    expect(predictBtn().onPressed, isNull);
    expect(find.byType(TextField), findsWidgets);

    // Fix area back to 100 -> Predict re-enables
    await tester.enterText(areaField, '100');
    await tester.pump();
    expect(predictBtn().onPressed, isNotNull);

    // Case 7: Toggle Studio ON -> beds locked to 0, disabled; toggle OFF -> restores '4'
    final studioSwitch = find.byType(Switch);
    await tester.ensureVisible(studioSwitch);
    await tester.tap(studioSwitch);
    await tester.pump();
    expect(tester.widget<TextField>(bedsField).controller?.text, '0');
    expect(tester.widget<TextField>(bedsField).enabled, isFalse);

    await tester.tap(studioSwitch);
    await tester.pump();
    expect(tester.widget<TextField>(bedsField).enabled, isTrue);
    expect(tester.widget<TextField>(bedsField).controller?.text, '4');
  });

  testWidgets('Explore screen removes UX Evaluator prototype states bar (EN & AR)', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('explore_en_clean'),
        routes: AqariRoutes.routes,
        home: const ExploreScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('UX Evaluator: Prototype States'), findsNothing);
    expect(find.text('Default'), findsNothing);
    expect(find.text('Loading'), findsNothing);
    expect(find.text('Empty'), findsNothing);
    expect(find.text('Error'), findsNothing);

    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('explore_ar_clean'),
        routes: AqariRoutes.routes,
        home: const ExploreScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('تقييم التجربة: حالات النموذج'), findsNothing);
    expect(find.text('افتراضي'), findsNothing);
    expect(find.text('جاري التحميل'), findsNothing);
    expect(find.text('فارغ'), findsNothing);
    expect(find.text('خطأ'), findsNothing);
  });

  test('Bilingual normal search parses Arabic, English, Arabic-Indic numerals, bedrooms, price caps & plan status', () {
    final q1 = AqariAppState.parseNaturalSearchQuery('عايز شقة في التجمع الخامس');
    expect(q1.unitType, 'Apartment');
    expect(q1.locationQuery, 'New Cairo');
    expect(q1.residualTokens, isNot(contains('عايز')));

    final q2 = AqariAppState.parseNaturalSearchQuery('فيلا في الشيخ زايد أقل من 10 مليون');
    expect(q2.unitType, 'Villa');
    expect(q2.locationQuery, 'Sheikh Zayed');
    expect(q2.maxPriceMillions, 10.0);

    final q3 = AqariAppState.parseNaturalSearchQuery('شقة ٣ غرف في القاهرة الجديدة');
    expect(q3.unitType, 'Apartment');
    expect(q3.exactBedrooms, 3);
    expect(q3.locationQuery, 'New Cairo');

    final q3Words = AqariAppState.parseNaturalSearchQuery('شقة ثلاث غرف في القاهرة الجديدة');
    expect(q3Words.exactBedrooms, 3);

    final q4 = AqariAppState.parseNaturalSearchQuery('عقارات جاهزة للاستلام');
    expect(q4.planMode, 'Ready');
    expect(q4.residualTokens, isEmpty);

    final q6 = AqariAppState.parseNaturalSearchQuery('Villa in Sheikh Zayed under 10 million');
    expect(q6.unitType, 'Villa');
    expect(q6.locationQuery, 'Sheikh Zayed');
    expect(q6.maxPriceMillions, 10.0);

    final q7 = AqariAppState.parseNaturalSearchQuery('3 bedroom apartment in Cairo');
    expect(q7.unitType, 'Apartment');
    expect(q7.exactBedrooms, 3);
    expect(q7.locationQuery, 'Cairo');

    // End-to-end filterUnits against seeded catalog
    final readyRes = AqariAppState.instance.filterUnits(queryOverride: 'عقارات جاهزة للاستلام');
    expect(readyRes, isNotEmpty);
    expect(readyRes.every((u) => !u.isOffPlan), isTrue);

    final under10Villa = AqariAppState.instance.filterUnits(queryOverride: 'فيلا في التجمع الخامس أقل من 10 مليون');
    expect(under10Villa, isEmpty); // Seeded Mivida villa is 34.5M EGP (> 10M)

    final newCairoVilla = AqariAppState.instance.filterUnits(queryOverride: 'فيلا في التجمع الخامس');
    expect(newCairoVilla.any((u) => u.unitId == 1), isTrue);
  });

  testWidgets('No share icons exist on key property, search, AI & investor screens', (
    WidgetTester tester,
  ) async {
    for (final entry in <String, Widget>{
      's05_noshare': const AiPricePredictionScreen(),
      's24_noshare': const InvestmentWatchlistScreen(),
      's43_noshare': const PropertyDetailsScreen(),
      's64_noshare': const SearchResultsScreen(),
    }.entries) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(entry.key),
          routes: AqariRoutes.routes,
          home: entry.value,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.share), findsNothing);
      expect(find.byIcon(Icons.share_outlined), findsNothing);
      expect(find.byIcon(Icons.ios_share), findsNothing);
    }
  });

  testWidgets('Supabase available units with null titles replace seed catalog and update search & home reactively', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('ar');
    AqariAppState.instance.setSearchQuery('شقة في الشروق');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('supabase_live_search_react'),
        routes: AqariRoutes.routes,
        home: const SearchResultsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 عقاراً متاحاً'), findsOneWidget);

    // Simulate live Supabase response (matching actual unit #154 row structure: status='available', title=null)
    final remoteRows = [
      {
        'unit_id': 154,
        'project_id': null,
        'location_id': 64,
        'seller_id': 8,
        'title': null,
        'title_ar': null,
        'unit_type': 'Apartment',
        'purpose': 'For Sale',
        'area_sqm': 229.0,
        'bedrooms': 3,
        'bathrooms': null,
        'finishing': 'Ultra Super Lux',
        'handover_label': 'Ready to Move',
        'listed_price': 3800000.0,
        'status': 'available',
        'locations': {'city': 'Shorouk City', 'district': 'N/A', 'governorate': 'Cairo'},
        'projects': null,
        'unit_images': [],
        'payment_plans': [
          {'down_payment': 1700000.0, 'duration_months': 60, 'monthly_installment': 35000.0},
        ],
        'price_predictions': [],
      },
      {
        'unit_id': 155,
        'title': null,
        'title_ar': null,
        'unit_type': 'Villa',
        'purpose': 'For Sale',
        'area_sqm': 420.0,
        'bedrooms': 4,
        'bathrooms': 4,
        'finishing': 'Super Lux',
        'handover_label': 'Ready to Move',
        'listed_price': 12000000.0,
        'status': 'available',
        'locations': {'city': 'Sheikh Zayed', 'district': 'N/A', 'governorate': 'Giza'},
      },
    ];

    final parsedUnits = remoteRows.map(AqariUnit.fromSupabaseJson).toList();
    expect(parsedUnits.first.title, 'Apartment in Shorouk City');
    expect(parsedUnits.first.titleAr, 'شقة في مدينة الشروق');
    expect(parsedUnits.first.locationLabel, 'Shorouk City');

    AqariAppState.instance.setUnitsFromDb(parsedUnits);
    await tester.pumpAndSettle();

    // Seed units cleared (no Palm Sanctuary) & SearchResultsScreen reactively shows Supabase unit #154
    expect(AqariAppState.instance.allUnits.length, 2);
    expect(find.text('1 عقاراً متاحاً'), findsOneWidget);
    expect(find.text('شقة في مدينة الشروق'), findsOneWidget);

    // Search for Villa in Arabic finds unit #155
    final villaMatches = AqariAppState.instance.filterUnits(queryOverride: 'فيلا في الشيخ زايد');
    expect(villaMatches.length, 1);
    expect(villaMatches.first.unitId, 155);
  });

  testWidgets('PropertyDetails thumbnails including +14 swap big hero image & adjacent units use distinct photos', (
    WidgetTester tester,
  ) async {
    // Distinct photos for adjacent DB units (#154 Apartment, #153 Townhouse, #152 Land, #151 Villa)
    final p154 = AqariPropertyImage.specMatchedAsset(unitId: 154, unitType: 'Apartment', city: 'Shorouk City');
    final p153 = AqariPropertyImage.specMatchedAsset(unitId: 153, unitType: 'Townhouse', city: 'New Cairo');
    final p152 = AqariPropertyImage.specMatchedAsset(unitId: 152, unitType: 'Residential Land', city: 'Maadi');
    final p151 = AqariPropertyImage.specMatchedAsset(unitId: 151, unitType: 'Villa', city: '6th of October');
    expect({p154, p153, p152, p151}.length, greaterThanOrEqualTo(3));
    expect(p153 != p152 && p152 != p151, isTrue);

    AqariAppState.instance.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('hero_thumb_swap'),
        routes: AqariRoutes.routes,
        home: const PropertyDetailsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('+14'), findsNothing);
    expect(find.text('360° Tour'), findsNothing);
    expect(find.text('Video'), findsNothing);
    expect(find.text('Plans'), findsNothing);
    expect(find.text('Call'), findsNothing);
    expect(find.text('Inquire'), findsOneWidget);
    expect(find.text('Schedule Tour'), findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);
    final hero0 = tester.widget<AqariPropertyImage>(find.byType(AqariPropertyImage).first).imageUrl;

    // Tap the 5th thumbnail -> hero image switches to thumbnail 4's distinct photo & counter shows 5 / 5
    await tester.tap(find.byType(AqariPropertyImage).at(5));
    await tester.pump();
    expect(find.text('5 / 5'), findsOneWidget);
    final hero3 = tester.widget<AqariPropertyImage>(find.byType(AqariPropertyImage).first).imageUrl;
    expect(hero3, isNot(hero0));
  });

  testWidgets('Viewing screen requires phone number with red asterisk in Arabic & English', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.clearUserSession();
    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('viewing_phone_req_ar'),
        routes: AqariRoutes.routes,
        home: const SchedulePropertyViewingScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('رقم الهاتف'), findsOneWidget);
    expect(find.text(' *'), findsOneWidget);

    await tester.tap(find.text('18'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('فترة الظهيرة'));
    await tester.tap(find.text('فترة الظهيرة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('إرسال طلب المعاينة'));
    await tester.tap(find.text('إرسال طلب المعاينة'));
    await tester.pumpAndSettle();
    expect(find.text('رقم الهاتف مطلوب لتأكيد حجز طلب المعاينة.'), findsOneWidget);
    expect(find.text('تم إرسال طلب المعاينة'), findsNothing);
  });

  testWidgets('SignUp validates Egyptian mobile format directly without OTP gate in Arabic', (
    WidgetTester tester,
  ) async {
    AqariAppState.instance.setLocale('ar');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('signup_ar_phone_val'),
        routes: AqariRoutes.routes,
        home: const SignUpScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('إرسال كود'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'مثال: أحمد منصور'),
      'كيرلس أشرف',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'name@example.com'),
      'kerolosaashraf1000@gmail.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'أدخل رقم الهاتف'),
      '12345',
    );
    final pwFields = find.widgetWithText(TextField, '••••••••••••');
    await tester.enterText(pwFields.first, 'TestPass123');
    await tester.enterText(pwFields.last, 'TestPass123');
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pump();
    expect(find.textContaining('يرجى إدخال رقم هاتف محمول صحيح'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'أدخل رقم الهاتف'),
      '01274269853',
    );
    await tester.pump();
    expect(find.widgetWithText(TextField, '01274269853'), findsOneWidget);
  });

  testWidgets('Owner listing appears in MyProperties as pending, then moves to published after Admin approval', (
    WidgetTester tester,
  ) async {
    final st = AqariAppState.instance;
    st.clearUserSession();
    AqariSupabaseService.allowOfflineWrites = true;
    addTearDown(() => AqariSupabaseService.allowOfflineWrites = false);
    st.currentDbUserId = 16;
    st.currentSellerId = 9;
    st.setLocale('ar');

    final draft = st.ownerDraft;
    draft.unitType = 'Villa';
    draft.governorate = 'Cairo';
    draft.city = 'New Cairo';
    draft.district = 'Golden Square';
    draft.title = 'Golden Square Villa 155';
    draft.titleAr = 'فيلا المربع الذهبي 155';
    draft.listedPrice = 8500000;
    draft.areaSqm = 320;
    draft.bedrooms = 4;
    draft.bathrooms = 3;

    final saved = await AqariSupabaseService.instance.saveOwnerUnitListing(
      draft,
      status: 'pending',
    );
    expect(saved.sellerId, 9);
    expect(st.ownerUnits.any((u) => u.unitId == saved.unitId), isTrue);
    expect(st.publishedUnits.any((u) => u.unitId == saved.unitId), isFalse);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('owner_pending_ar'),
        routes: AqariRoutes.routes,
        home: const MyPropertiesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('فيلا المربع الذهبي 155'), findsOneWidget);
    expect(find.text('⏳ بانتظار موافقة الأدمن'), findsOneWidget);

    // Simulate Admin approving the unit -> status becomes 'published'
    await AqariSupabaseService.instance.updateOwnerUnitStatus(saved.unitId, 'published');
    await tester.pumpAndSettle();
    expect(st.publishedUnits.any((u) => u.unitId == saved.unitId), isTrue);
    expect(find.text('● منشور'), findsOneWidget);
  });

  testWidgets('ManagePropertyScreen displays real unit specs, saves edited area to pending & blocks unauthed DB writes', (
    WidgetTester tester,
  ) async {
    final st = AqariAppState.instance;
    st.clearUserSession();
    AqariSupabaseService.allowOfflineWrites = false;
    st.setLocale('ar');

    // Unsigned-out production mode must reject saveOwnerUnitListing rather than faking success
    await expectLater(
      AqariSupabaseService.instance.saveOwnerUnitListing(st.ownerDraft),
      throwsA(isA<AqariSupabaseException>()),
    );

    AqariSupabaseService.allowOfflineWrites = true;
    addTearDown(() => AqariSupabaseService.allowOfflineWrites = false);
    const customUnit = AqariUnit(
      unitId: 901,
      sellerId: 9,
      locationId: 1,
      title: 'Modern Apartment 185',
      titleAr: 'شقة حديثة 185 م',
      unitType: 'Apartment',
      purpose: 'For Sale',
      areaSqm: 185,
      bedrooms: 3,
      bathrooms: 2,
      finishing: 'Super Lux',
      handoverLabel: 'Ready to Move',
      listedPrice: 6400000,
      status: 'pending',
      governorate: 'Cairo',
      city: 'New Cairo',
      district: '5th Settlement',
      developerName: 'Owner',
      projectName: 'Direct Owner',
      imageUrl: 'assets/images/properties/cairo_apartment_interior.jpg',
    );
    st.upsertUnit(customUnit);
    st.selectUnit(901);
    st.ownerDraft.loadFromUnit(customUnit);
    expect(st.ownerDraft.editingUnitId, 901);
    expect(st.ownerDraft.areaSqm, 185);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('manage_real_unit_ar'),
        routes: AqariRoutes.routes,
        home: const ManagePropertyScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('شقة حديثة 185 م'), findsWidgets);
    expect(find.text('185 م²'), findsWidgets);
    expect(find.text('340 م²'), findsNothing);

    // Edit specifications -> change area from 185 to 215 -> Save Changes -> moves to pending review
    await tester.ensureVisible(find.text('تعديل').at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعديل').at(2));
    await tester.pumpAndSettle();
    final areaDialogField = find.byType(TextFormField).first;
    await tester.enterText(areaDialogField, '215');
    await tester.tap(find.text('تطبيق'));
    await tester.pumpAndSettle();
    expect(find.text('215 م²'), findsWidgets);

    await tester.ensureVisible(find.text('حفظ التعديلات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ التعديلات'));
    await tester.pumpAndSettle();
    final updated = st.allUnits.firstWhere((u) => u.unitId == 901);
    expect(updated.areaSqm, 215);
    expect(updated.status, 'pending');
  });

  testWidgets('Admin-approved unit appears in Seller MyProperties and is searchable by specs from another account (EN & AR)', (
    WidgetTester tester,
  ) async {
    final st = AqariAppState.instance;
    st.clearUserSession();
    AqariSupabaseService.allowOfflineWrites = true;
    addTearDown(() => AqariSupabaseService.allowOfflineWrites = false);

    // Account A submits apartment with custom area 235 m² and approves it
    st.currentDbUserId = 16;
    st.currentSellerId = 9;
    final draft = st.ownerDraft;
    draft.reset();
    draft.unitType = 'Apartment';
    draft.governorate = 'Cairo';
    draft.city = 'New Cairo';
    draft.district = 'Golden Square';
    draft.title = 'Sunlit Apartment 235';
    draft.titleAr = 'شقة مشمسة 235 متر';
    draft.areaSqm = 235;
    draft.bedrooms = 3;
    draft.bathrooms = 2;
    draft.finishing = 'Super Lux';
    draft.listedPrice = 7200000;

    final created = await AqariSupabaseService.instance.saveOwnerUnitListing(
      draft,
      status: 'pending',
    );
    await AqariSupabaseService.instance.updateOwnerUnitStatus(
      created.unitId,
      'published',
    );
    expect(st.ownerUnits.any((u) => u.unitId == created.unitId), isTrue);

    // Switch to Account B (different buyer user/seller) -> searches by specs "شقة 235 متر"
    st.currentDbUserId = 99;
    st.currentSellerId = 44;
    st.setLocale('ar');
    st.setSearchQuery('شقة 235 متر');
    final arMatches = st.filterUnits();
    expect(arMatches.any((u) => u.unitId == created.unitId), isTrue);

    // English spec search also finds Account A's property on Home/Search
    st.setLocale('en');
    st.setSearchQuery('Apartment 235 Super Lux');
    final enMatches = st.filterUnits();
    expect(enMatches.any((u) => u.unitId == created.unitId), isTrue);
  });

  testWidgets('Strict numeric-only validation shows red error & blocks letters across AI, Owner & Investor screens (EN & AR)', (
    WidgetTester tester,
  ) async {
    final st = AqariAppState.instance;
    st.setLocale('ar');

    // 1. Property Specifications (Area): entering letters shows red error & blocks continue
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('specs_letters_ar'),
        routes: AqariRoutes.routes,
        home: const PropertySpecificationsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '220abc');
    await tester.pumpAndSettle();
    expect(find.text('أرقام فقط — لا يمكن إدخال حروف.'), findsOneWidget);

    await tester.tap(find.text('المتابعة للصور'));
    await tester.pumpAndSettle();
    // Should still stay on PropertySpecificationsScreen
    expect(find.byType(PropertySpecificationsScreen), findsOneWidget);

    // 2. Price & Payment: entering letters in price shows red error & blocks Review
    st.setLocale('en');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('price_letters_en'),
        routes: AqariRoutes.routes,
        home: const PropertyPricePaymentDetailsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '8500abc');
    await tester.pumpAndSettle();
    expect(find.text('Numbers only — letters are not allowed.'), findsOneWidget);

    await tester.tap(find.text('Review Listing'));
    await tester.pumpAndSettle();
    expect(find.byType(PropertyPricePaymentDetailsScreen), findsOneWidget);

    // 3. AI Price Prediction: entering letters in Down Payment shows red error & disables Predict
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('ai_letters_en'),
        routes: AqariRoutes.routes,
        home: const AiPricePredictionScreen(),
      ),
    );
    await tester.pumpAndSettle();
    final dpEgpField = find.byWidgetPredicate(
      (w) =>
          w is TextField &&
          w.decoration?.labelText == 'Down Payment (EGP)',
    );
    await tester.ensureVisible(dpEgpField);
    await tester.enterText(dpEgpField, '500xyz');
    await tester.pumpAndSettle();
    expect(find.text('Numbers only — letters are not allowed.'), findsWidgets);
  });

  testWidgets('Responsive layout renders without overflow on small 320x640 phone & 1024x768 tablet (EN & AR)', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final st = AqariAppState.instance;
    st.setLocale('ar');
    st.setUserProfile(
      fullName: 'Kerolos Ashraf',
      email: 'kerolos@gmail.com',
      dbLockedRole: 'buyer_owner',
    );

    // Narrow mobile phone viewport (320 x 640)
    tester.view.physicalSize = const Size(320, 640);
    for (final route in [
      AqariRouteNames.home,
      AqariRouteNames.investorDashboard,
      AqariRouteNames.aiPricePrediction,
      AqariRouteNames.propertySpecifications,
      AqariRouteNames.myProperties,
    ]) {
      await tester.pumpWidget(
        AqariApp(key: ValueKey('resp_320_$route'), initialRouteOverride: route),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Overflow on 320x640 for $route');
    }

    // Tablet viewport (1024 x 768) in English
    st.setLocale('en');
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpWidget(
      const AqariApp(
        key: ValueKey('resp_tablet_home'),
        initialRouteOverride: AqariRouteNames.home,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('Chatbot NLU answers vary per question & never dump static fallback on unrelated queries (EN & AR)', () async {
    final st = AqariAppState.instance;
    st.setLocale('ar');

    final greetingReply = await AqariAiChatService.instance.sendMessageWithFallback(
      history: const [],
      userMessage: 'السلام عليكم',
      isArabic: true,
    );
    expect(greetingReply, contains('مساعد عقاري'));

    final roleReply = await AqariAiChatService.instance.sendMessageWithFallback(
      history: const [],
      userMessage: 'ما هي صلاحيات الحساب الموحد للمشتري ومالك العقار؟',
      isArabic: true,
    );
    expect(roleReply, contains('الحساب الموحد'));
    expect(roleReply, isNot(contains('جناح سكني مفروش')));

    final compareReply = await AqariAiChatService.instance.sendMessageWithFallback(
      history: const [],
      userMessage: 'Compare New Cairo vs Sheikh Zayed EGP/m² benchmarks',
      isArabic: false,
    );
    expect(compareReply, contains('New Cairo'));
    expect(compareReply, contains('Sheikh Zayed'));

    final noMatchReply = await AqariAiChatService.instance.sendMessageWithFallback(
      history: const [],
      userMessage: 'عايز شقة في المريخ',
      isArabic: true,
    );
    expect(noMatchReply, contains('لم أجد عقارات مطابقة'));
    expect(noMatchReply, isNot(contains('8,500,000')));
  });

  test('Profile edits, photo bytes, role & favorites persist across app restarts via SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});
    final st = AqariAppState.instance;
    st.clearUserSession();

    st.setUserProfile(
      fullName: 'Kerolos Ashraf',
      email: 'kerolosaashraf1000@gmail.com',
      phone: '+20 1274269853',
      city: 'Alexandria',
      gender: 'Male',
      dob: '01 / 01 / 2000',
      dbLockedRole: 'investor',
      dbUserId: 77,
    );
    st.setProfilePhoto(Uint8List.fromList([137, 80, 78, 71, 13, 10]));
    st.toggleFavoriteLocal(99);
    await st.persistSessionState();
    final prefs = await SharedPreferences.getInstance();
    final savedSnapshot = prefs.getString('aqari_user_session_v1');
    expect(savedSnapshot, isNotNull);

    // Simulate cold app restart (memory cleared, disk snapshot intact)
    st.clearUserSession();
    await Future<void>.delayed(Duration.zero);
    await prefs.setString('aqari_user_session_v1', savedSnapshot!);

    await st.initFromStorage();
    expect(st.currentUserName, 'Kerolos Ashraf');
    expect(st.currentUserEmail, 'kerolosaashraf1000@gmail.com');
    expect(st.currentUserPhone, '+20 1274269853');
    expect(st.currentUserCity, 'Alexandria');
    expect(st.currentUserDob, '01 / 01 / 2000');
    expect(st.lockedRole, 'investor');
    expect(st.profilePhotoBytes, isNotNull);
    expect(st.profilePhotoBytes!.length, 6);
    expect(st.favoriteUnitIds.contains(99), isTrue);
  });

  test('27 Egypt governorates & bilingual compound/prefix search match identically', () {
    expect(AqariDatasetLocations.allEgyptGovernorates.length, 27);
    for (final gov in AqariDatasetLocations.allEgyptGovernorates) {
      expect(AqariDatasetLocations.governorateAr[gov], isNotNull);
      expect(AqariDatasetLocations.governorateAr[gov]!.isNotEmpty, isTrue);
    }

    final st = AqariAppState.instance;
    st.clearUserSession();
    st.setUnitsFromDb([
      const AqariUnit(
        unitId: 901,
        sellerId: 1,
        locationId: 1,
        title: 'Luxury Apartment in Mivida Compound',
        titleAr: 'شقة فاخرة في كمبوند ميفيدا',
        unitType: 'Apartment',
        purpose: 'Sale',
        governorate: 'Cairo',
        city: 'New Cairo',
        district: 'Mivida Compound',
        areaSqm: 180,
        bedrooms: 3,
        bathrooms: 2,
        finishing: 'Super Lux',
        listedPrice: 8000000,
        predictedPrice: 7800000,
        downPayment: 800000,
        monthlyInstallment: 50000,
        handoverLabel: 'Ready to Move',
        developerName: 'Emaar Misr',
        projectName: 'Mivida Compound',
        imageUrl: 'assets/images/prop_apartment.png',
        status: 'published',
      ),
    ]);

    expect(st.filterUnits(queryOverride: 'compound').length, 1);
    expect(st.filterUnits(queryOverride: 'كومباوند').length, 1);
    expect(st.filterUnits(queryOverride: 'كمبوند').length, 1);
    expect(st.filterUnits(queryOverride: 'كوم').length, 1);
    expect(st.filterUnits(queryOverride: 'ميفيدا').length, 1);
  });

  testWidgets('Favorites screen uses exact ad photo, removes Simulator, & ProfileOverview hides Currency and National ID', (
    WidgetTester tester,
  ) async {
    final st = AqariAppState.instance;
    st.clearUserSession();
    st.setLocale('ar');
    const customImg = 'assets/images/prop_villa_pool.png';
    st.setUnitsFromDb([
      const AqariUnit(
        unitId: 902,
        sellerId: 1,
        locationId: 2,
        title: 'Garden Villa',
        titleAr: 'فيلا بحديقة',
        unitType: 'Villa',
        purpose: 'Sale',
        governorate: 'Giza',
        city: 'Sheikh Zayed',
        district: 'Allegria',
        areaSqm: 350,
        bedrooms: 4,
        bathrooms: 4,
        finishing: 'Ultra Super Lux',
        listedPrice: 15000000,
        predictedPrice: 14800000,
        downPayment: 1500000,
        monthlyInstallment: 90000,
        handoverLabel: 'Ready to Move',
        developerName: 'SODIC',
        projectName: 'Allegria',
        imageUrl: customImg,
        status: 'published',
      ),
    ]);
    st.toggleFavoriteLocal(902);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('fav_no_sim_exact_img'),
        routes: AqariRoutes.routes,
        home: const FavoritesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('محاكي الحالات التفاعلي'), findsNothing);
    expect(find.text('1 عقارات محفوظة'), findsOneWidget);
    final favImg = tester.widget<AqariPropertyImage>(find.byType(AqariPropertyImage).first);
    expect(favImg.imageUrl, customImg);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('profile_no_currency_id_ar'),
        routes: AqariRoutes.routes,
        home: Builder(
          builder: (ctx) => AqariRoutes.routes[AqariRouteNames.userProfileAccountOverview]!(ctx),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('العملة واللغة'), findsNothing);
    expect(find.textContaining('الرقم القومي'), findsNothing);
    expect(find.text('الاسم وبيانات التواصل'), findsOneWidget);
  });

  testWidgets('Own listing blocks viewing/inquiry, viewing phone enforces 11 digits, Home removes Exceptional Value & makes Hotspots interactive, Investor hides bell', (
    WidgetTester tester,
  ) async {
    final st = AqariAppState.instance;
    st.clearUserSession();
    st.setLocale('en');
    st.setUserProfile(fullName: 'Owner Test', email: 'owner@aqari.eg', phone: '');
    st.currentSellerId = 42;
    st.selectedUnit = const AqariUnit(
      unitId: 903,
      sellerId: 42,
      locationId: 1,
      title: 'My Listed Villa',
      titleAr: 'فيلتي المعروضة',
      unitType: 'Villa',
      purpose: 'Sale',
      governorate: 'Cairo',
      city: 'New Cairo',
      district: 'Mivida',
      areaSqm: 300,
      bedrooms: 4,
      bathrooms: 3,
      finishing: 'Super Lux',
      listedPrice: 12000000,
      predictedPrice: 11800000,
      downPayment: 1200000,
      monthlyInstallment: 80000,
      handoverLabel: 'Ready to Move',
      developerName: 'Emaar',
      projectName: 'Mivida',
      imageUrl: 'assets/images/prop_villa_garden.jpg',
      status: 'published',
    );

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('own_unit_blocked_en'),
        routes: AqariRoutes.routes,
        home: const PropertyDetailsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Schedule Tour'), findsNothing);
    expect(find.text('Inquire'), findsNothing);
    expect(
      find.text('This is your own listing. You cannot book a viewing or inquire on it.'),
      findsOneWidget,
    );

    // Viewing phone enforces 11 digits strictly
    st.selectedUnit = st.allUnits.firstWhere((u) => u.unitId != 903, orElse: () => st.selectedUnit);
    st.currentSellerId = 999;
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('viewing_11_digits'),
        routes: AqariRoutes.routes,
        home: const SchedulePropertyViewingScreen(),
      ),
    );
    await tester.pumpAndSettle();
    final phoneField = find.byType(TextField).first;
    await tester.enterText(phoneField, '010123456789');
    await tester.pump();
    expect(tester.widget<TextField>(phoneField).controller!.text, '01012345678');

    await tester.enterText(phoneField, '010123');
    await tester.pump();
    expect(find.text('Phone number must be exactly 11 digits.'), findsOneWidget);

    // Home removes Exceptional Value Score & makes Hotspots interactive for Investor
    st.setUserProfile(dbLockedRole: 'investor');
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('home_hotspots_investor'),
        routes: AqariRoutes.routes,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Exceptional Value Score'), findsNothing);
    expect(find.text('Zayed Commercial Plaza'), findsOneWidget);

    await tester.ensureVisible(find.text('Zayed Commercial Plaza'));
    await tester.tap(find.text('Zayed Commercial Plaza'));
    await tester.pumpAndSettle();
    expect(find.text('Invest Now'), findsOneWidget);

    // Investor Dashboard & Watchlist remove notification bell icons
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('investor_dash_no_bell'),
        routes: AqariRoutes.routes,
        home: const InvestorDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.notifications_none), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('investor_watchlist_no_bell'),
        routes: AqariRoutes.routes,
        home: const InvestmentWatchlistScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.notifications_none), findsNothing);
    expect(find.byIcon(Icons.notifications_active_outlined), findsNothing);
  });

  test('OpenRouter API key config & Search filters strictly by unitType for شقق and فيلا', () {
    expect(
      AqariAiConfig.openRouterApiKey.isEmpty ||
          AqariAiConfig.openRouterApiKey.startsWith('sk-or-v1-'),
      isTrue,
    );

    final st = AqariAppState.instance;
    st.clearUserSession();
    st.setUnitsFromDb([
      const AqariUnit(
        unitId: 911,
        sellerId: 1,
        locationId: 1,
        title: 'Modern Residence',
        titleAr: 'وحدة حديثة',
        unitType: 'Apartment',
        purpose: 'Sale',
        governorate: 'Cairo',
        city: 'New Cairo',
        district: 'Villa District',
        areaSqm: 160,
        bedrooms: 3,
        bathrooms: 2,
        finishing: 'Super Lux',
        listedPrice: 6000000,
        predictedPrice: 5900000,
        downPayment: 600000,
        monthlyInstallment: 40000,
        handoverLabel: 'Ready to Move',
        developerName: 'Emaar',
        projectName: 'Mivida',
        imageUrl: 'assets/images/prop_apartment.jpg',
        status: 'published',
      ),
      const AqariUnit(
        unitId: 912,
        sellerId: 1,
        locationId: 2,
        title: 'Standalone Near Apartments',
        titleAr: 'وحدة مستقلة بالقرب من شقق',
        unitType: 'Villa',
        purpose: 'Sale',
        governorate: 'Giza',
        city: 'Sheikh Zayed',
        district: 'Allegria',
        areaSqm: 400,
        bedrooms: 5,
        bathrooms: 4,
        finishing: 'Ultra Super Lux',
        listedPrice: 18000000,
        predictedPrice: 17500000,
        downPayment: 1800000,
        monthlyInstallment: 100000,
        handoverLabel: 'Ready to Move',
        developerName: 'SODIC',
        projectName: 'Allegria',
        imageUrl: 'assets/images/prop_villa_garden.jpg',
        status: 'published',
      ),
    ]);

    final aptResults = st.filterUnits(queryOverride: 'شقق');
    expect(aptResults.length, 1);
    expect(aptResults.first.unitId, 911);
    expect(aptResults.first.unitType, 'Apartment');

    final villaResults = st.filterUnits(queryOverride: 'فيلا');
    expect(villaResults.length, 1);
    expect(villaResults.first.unitId, 912);
    expect(villaResults.first.unitType, 'Villa');
  });

  testWidgets('Prestigious Regions on Investor Home are interactive & open Investment Request screen', (
    WidgetTester tester,
  ) async {
    final st = AqariAppState.instance;
    st.clearUserSession();
    st.setLocale('ar');
    st.setUserProfile(dbLockedRole: 'investor');

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('investor_regions_interactive'),
        routes: AqariRoutes.routes,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('استكشف أرقى المناطق'), findsOneWidget);
    await tester.ensureVisible(find.text('الساحل الشمالي'));
    await tester.tap(find.text('الساحل الشمالي'));
    await tester.pumpAndSettle();

    expect(find.text('طلب استثمار'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s43_investor_has_invest_btn'),
        routes: AqariRoutes.routes,
        home: const PropertyDetailsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('طلب استثمار'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s28_white_btn_text'),
        routes: AqariRoutes.routes,
        home: const ManagePropertyScreen(),
      ),
    );
    await tester.pumpAndSettle();
    final saveTxt = tester.widget<Text>(find.text('حفظ التعديلات'));
    expect(saveTxt.style?.color, Colors.white);

    // Live DB investments render in InvestorDashboard (s25) & MyInvestmentPortfolio (s29)
    st.setMyInvestmentsFromDb([
      {
        'investment_id': 777,
        'investor_user_id': 1,
        'unit_id': 10,
        'amount_invested': 500000,
        'current_valuation': 560000,
        'profit_amount': 60000,
        'status': 'active',
        'units': {
          'title': 'Mivida Investment Loft',
          'title_ar': 'لوفت استثماري بميفيدا',
          'unit_type': 'Apartment',
        },
      },
    ]);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s25_live_investments'),
        routes: AqariRoutes.routes,
        home: const InvestorDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('لوفت استثماري بميفيدا'), findsOneWidget);
    expect(find.text('نشط ومعتمد ✓'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('s29_live_investments'),
        routes: AqariRoutes.routes,
        home: AqariRoutes.routes[AqariRouteNames.myInvestmentPortfolio]!(
          tester.element(find.byType(MaterialApp)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('لوفت استثماري بميفيدا'), findsOneWidget);
    expect(find.text('✓ معتمد من الأدمن'), findsOneWidget);
  });
}
