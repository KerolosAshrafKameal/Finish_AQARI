import 'package:flutter/material.dart';

import 'aqari_route_names.dart';
import '../screens/s01_language_selection_screen.dart';
import '../screens/s02_add_property_basic_info_screen.dart';
import '../screens/s03_add_property_to_portfolio_screen.dart';
import '../screens/s04_advanced_filters_screen.dart';
import '../screens/s05_ai_price_prediction_screen.dart';
import '../screens/s06_ai_recommendations_screen.dart';
import '../screens/s07_app_settings_screen.dart';
import '../screens/s08_aqari_admin_dashboard_screen.dart';
import '../screens/s09_aqari_ai_chatbot_screen.dart';
import '../screens/s10_aqari_employee_operations_workspace_screen.dart';
import '../screens/s11_bank_transfer_instructions_screen.dart';
import '../screens/s12_contract_process_screen.dart';
import '../screens/s13_developer_dashboard_screen.dart';
import '../screens/s14_edit_profile_screen.dart';
import '../screens/s15_explore_screen.dart';
import '../screens/s16_favorites_screen.dart';
import '../screens/s17_forgot_password_screen.dart';
import '../screens/s18_help_support_center_screen.dart';
import '../screens/s19_home_screen.dart';
import '../screens/s20_investment_analysis_comparison_screen.dart';
import '../screens/s21_investment_analysis_history_screen.dart';
import '../screens/s22_investment_calculators_screen.dart';
import '../screens/s23_investment_property_analysis_screen.dart';
import '../screens/s24_investment_watchlist_screen.dart';
import '../screens/s25_investor_dashboard_screen.dart';
import '../screens/s26_list_your_property_screen.dart';
import '../screens/s27_login_screen.dart';
import '../screens/s28_manage_property_screen.dart';
import '../screens/s29_my_investment_portfolio_screen.dart';
import '../screens/s30_my_properties_screen.dart';
import '../screens/s31_my_viewing_requests_screen.dart';
import '../screens/s32_notifications_center_screen.dart';
import '../screens/s33_official_aqari_purchase_bank_transfer_screen.dart';
import '../screens/s34_onboarding_01_screen.dart';
import '../screens/s35_onboarding_02_screen.dart';
import '../screens/s36_onboarding_03_screen.dart';
import '../screens/s37_otp_verification_screen.dart';
import '../screens/s38_password_reset_success_screen.dart';
import '../screens/s39_payment_status_screen.dart';
import '../screens/s40_portfolio_financial_history_screen.dart';
import '../screens/s41_portfolio_property_details_screen.dart';
import '../screens/s42_property_comparison_screen.dart';
import '../screens/s43_property_details_screen.dart';
import '../screens/s44_property_gallery_screen.dart';
import '../screens/s45_property_handover_screen.dart';
import '../screens/s46_property_inquiry_screen.dart';
import '../screens/s47_property_listings_screen.dart';
import '../screens/s48_property_location_screen.dart';
import '../screens/s49_property_photos_media_screen.dart';
import '../screens/s50_property_preferences_screen.dart';
import '../screens/s51_property_price_payment_details_screen.dart';
import '../screens/s52_property_specifications_screen.dart';
import '../screens/s53_purchase_financial_summary_screen.dart';
import '../screens/s54_purchase_progress_screen.dart';
import '../screens/s55_purchase_request_screen.dart';
import '../screens/s56_recovery_otp_screen.dart';
import '../screens/s57_rental_yield_calculator_screen.dart';
import '../screens/s58_reset_password_screen.dart';
import '../screens/s59_review_property_listing_screen.dart';
import '../screens/s60_roi_calculator_screen.dart';
import '../screens/s61_role_selection_navigation_screen.dart';
import '../screens/s62_saved_investment_calculations_screen.dart';
import '../screens/s63_schedule_property_viewing_screen.dart';
import '../screens/s64_search_results_screen.dart';
import '../screens/s65_security_privacy_screen.dart';
import '../screens/s66_seller_transactions_earnings_screen.dart';
import '../screens/s67_sign_up_screen.dart';
import '../screens/s68_user_profile_account_overview_screen.dart';
import '../screens/s69_user_role_selection_screen.dart';
import '../screens/s70_viewing_request_details_screen.dart';
import '../screens/s71_watchlist_alert_settings_screen.dart';
import '../screens/s72_watchlist_property_tracking_screen.dart';

class AqariRoutes {
  AqariRoutes._();

  static Map<String, WidgetBuilder> get routes => {
    AqariRouteNames.languageSelection: (_) => const LanguageSelectionScreen(),
    AqariRouteNames.onboarding01: (_) => const Onboarding01Screen(),
    AqariRouteNames.onboarding02: (_) => const Onboarding02Screen(),
    AqariRouteNames.onboarding03: (_) => const Onboarding03Screen(),
    AqariRouteNames.login: (_) => const LoginScreen(),
    AqariRouteNames.signUp: (_) => const SignUpScreen(),
    AqariRouteNames.otpVerification: (_) => const OtpVerificationScreen(),
    AqariRouteNames.forgotPassword: (_) => const ForgotPasswordScreen(),
    AqariRouteNames.recoveryOtp: (_) => const RecoveryOtpScreen(),
    AqariRouteNames.resetPassword: (_) => const ResetPasswordScreen(),
    AqariRouteNames.passwordResetSuccess: (_) =>
        const PasswordResetSuccessScreen(),
    AqariRouteNames.userRoleSelection: (_) => const UserRoleSelectionScreen(),
    AqariRouteNames.roleSelectionNavigation: (_) =>
        const RoleSelectionNavigationScreen(),
    AqariRouteNames.home: (_) => const HomeScreen(),
    AqariRouteNames.explore: (_) => const ExploreScreen(),
    AqariRouteNames.searchResults: (_) => const SearchResultsScreen(),
    AqariRouteNames.advancedFilters: (_) => const AdvancedFiltersScreen(),
    AqariRouteNames.propertyListings: (_) => const PropertyListingsScreen(),
    AqariRouteNames.favorites: (_) => const FavoritesScreen(),
    AqariRouteNames.notificationsCenter: (_) =>
        const NotificationsCenterScreen(),
    AqariRouteNames.aiRecommendations: (_) =>
        const AiRecommendationsScreen(),
    AqariRouteNames.aiPricePrediction: (_) => const AiPricePredictionScreen(),
    AqariRouteNames.aqariAiChatbot: (_) => const AqariAiChatbotScreen(),
    AqariRouteNames.propertyComparison: (_) => const PropertyComparisonScreen(),
    AqariRouteNames.propertyDetails: (_) => const PropertyDetailsScreen(),
    AqariRouteNames.propertyGallery: (_) => const PropertyGalleryScreen(),
    AqariRouteNames.propertyInquiry: (_) => const PropertyInquiryScreen(),
    AqariRouteNames.schedulePropertyViewing: (_) =>
        const SchedulePropertyViewingScreen(),
    AqariRouteNames.myViewingRequests: (_) => const MyViewingRequestsScreen(),
    AqariRouteNames.viewingRequestDetails: (_) =>
        const ViewingRequestDetailsScreen(),
    AqariRouteNames.purchaseRequest: (_) => const PurchaseRequestScreen(),
    AqariRouteNames.purchaseFinancialSummary: (_) =>
        const PurchaseFinancialSummaryScreen(),
    AqariRouteNames.bankTransferInstructions: (_) =>
        const BankTransferInstructionsScreen(),
    AqariRouteNames.officialAqariPurchaseBankTransfer: (_) =>
        const OfficialAqariPurchaseBankTransferScreen(),
    AqariRouteNames.paymentStatus: (_) => const PaymentStatusScreen(),
    AqariRouteNames.purchaseProgress: (_) => const PurchaseProgressScreen(),
    AqariRouteNames.contractProcess: (_) => const ContractProcessScreen(),
    AqariRouteNames.propertyHandover: (_) => const PropertyHandoverScreen(),
    AqariRouteNames.investorDashboard: (_) => const InvestorDashboardScreen(),
    AqariRouteNames.myInvestmentPortfolio: (_) =>
        const MyInvestmentPortfolioScreen(),
    AqariRouteNames.addPropertyToPortfolio: (_) =>
        const AddPropertyToPortfolioScreen(),
    AqariRouteNames.portfolioPropertyDetails: (_) =>
        const PortfolioPropertyDetailsScreen(),
    AqariRouteNames.portfolioFinancialHistory: (_) =>
        const PortfolioFinancialHistoryScreen(),
    AqariRouteNames.investmentCalculators: (_) =>
        const InvestmentCalculatorsScreen(),
    AqariRouteNames.roiCalculator: (_) => const RoiCalculatorScreen(),
    AqariRouteNames.rentalYieldCalculator: (_) =>
        const RentalYieldCalculatorScreen(),
    AqariRouteNames.savedInvestmentCalculations: (_) =>
        const SavedInvestmentCalculationsScreen(),
    AqariRouteNames.investmentPropertyAnalysis: (_) =>
        const InvestmentPropertyAnalysisScreen(),
    AqariRouteNames.investmentAnalysisHistory: (_) =>
        const InvestmentAnalysisHistoryScreen(),
    AqariRouteNames.investmentAnalysisComparison: (_) =>
        const InvestmentAnalysisComparisonScreen(),
    AqariRouteNames.investmentWatchlist: (_) =>
        const InvestmentWatchlistScreen(),
    AqariRouteNames.watchlistAlertSettings: (_) =>
        const WatchlistAlertSettingsScreen(),
    AqariRouteNames.watchlistPropertyTracking: (_) =>
        const WatchlistPropertyTrackingScreen(),
    AqariRouteNames.listYourProperty: (_) => const ListYourPropertyScreen(),
    AqariRouteNames.addPropertyBasicInfo: (_) =>
        const AddPropertyBasicInfoScreen(),
    AqariRouteNames.propertyLocation: (_) => const PropertyLocationScreen(),
    AqariRouteNames.propertySpecifications: (_) =>
        const PropertySpecificationsScreen(),
    AqariRouteNames.propertyPhotosMedia: (_) =>
        const PropertyPhotosMediaScreen(),
    AqariRouteNames.propertyPricePaymentDetails: (_) =>
        const PropertyPricePaymentDetailsScreen(),
    AqariRouteNames.reviewPropertyListing: (_) =>
        const ReviewPropertyListingScreen(),
    AqariRouteNames.myProperties: (_) => const MyPropertiesScreen(),
    AqariRouteNames.manageProperty: (_) => const ManagePropertyScreen(),
    AqariRouteNames.sellerTransactionsEarnings: (_) =>
        const SellerTransactionsEarningsScreen(),
    AqariRouteNames.developerDashboard: (_) => const DeveloperDashboardScreen(),
    AqariRouteNames.aqariAdminDashboard: (_) =>
        const AqariAdminDashboardScreen(),
    AqariRouteNames.aqariEmployeeOperationsWorkspace: (_) =>
        const AqariEmployeeOperationsWorkspaceScreen(),
    AqariRouteNames.userProfileAccountOverview: (_) =>
        const UserProfileAccountOverviewScreen(),
    AqariRouteNames.editProfile: (_) => const EditProfileScreen(),
    AqariRouteNames.propertyPreferences: (_) =>
        const PropertyPreferencesScreen(),
    AqariRouteNames.securityPrivacy: (_) => const SecurityPrivacyScreen(),
    AqariRouteNames.appSettings: (_) => const AppSettingsScreen(),
    AqariRouteNames.helpSupportCenter: (_) => const HelpSupportCenterScreen(),
  };
}
