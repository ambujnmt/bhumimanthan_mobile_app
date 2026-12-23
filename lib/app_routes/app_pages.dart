import 'package:bhumi_manthan/views/common_screens/delete_account_screen/delete_account_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/about_us/about_us.dart';
import 'package:bhumi_manthan/views/customer_app/screens/faqs/faqs.dart';
import 'package:bhumi_manthan/views/customer_app/screens/agent_contact_screens/submit_user_details/submit_user_details.dart';
import 'package:bhumi_manthan/views/customer_app/screens/all_blogs_screen/all_blogs_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/all_cities_screen/all_cities_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/all_luxury_properties_screen/all_luxury_properties_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/all_properties_in_city/all_properties_in_city.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/forget_password_screen/forget_password_screen.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/login_screen/login_screen.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/welcome_screen/welcome_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/blog_details_screen/blog_details_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/chat_history_screen/chat_history_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/compare_screen/compare_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/menu_screen/widgets/seller_tab_page.dart';
import 'package:bhumi_manthan/views/customer_app/screens/broker_seller_details_screen/broker_seller_details_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/category_details/category_details.dart';
import 'package:bhumi_manthan/views/customer_app/screens/chat_screens/user_to_agent_chat_screen/user_to_agent_chat_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/contact_us/contact_us.dart';
import 'package:bhumi_manthan/views/customer_app/screens/event_details_screen/event_details_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/events_screen/events_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/notifications_screen/notifications_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/privacy_policy/privacy_policy.dart';
import 'package:bhumi_manthan/views/customer_app/screens/project_details_screen/project_details_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_compare_screen/properties_compare_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/enquiry_screen/enquiry_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_search_screen/property_search_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/search_screen/search_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/terms_and_conditions/terms_and_conditions.dart';
import 'package:bhumi_manthan/views/customer_app/zz_main_screen/main_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/add_event_screen/add_event_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/add_project_screen/add_project_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/add_property_screen/add_property_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/seller_dashboard_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/details_screens/seller_event_details.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/details_screens/seller_project_details.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/details_screens/seller_property_details.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/my_events_screen/my_events_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/my_projects_screen/my_projects_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/my_properties_screen/my_properties_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/seller_enquiries_screen/seller_enquiries_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/seller_enquiries_screen/seller_enquiry_details_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/plans_screen/plan_details_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/plans_screen/plan_orders_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/plans_screen/seller_plans_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/seller_main_screen/seller_main_screen.dart';

import '../utils/app_imports.dart';
import '../views/customer_app/screens/all_featured_properties_screen/all_featured_properties_screen.dart';
import '../views/customer_app/screens/all_projects/all_projects.dart';
import '../views/common_screens/auth_screens/otp_input_screen/otp_input_screen.dart';
import '../views/common_screens/auth_screens/register_screen/register_screen.dart';
import '../views/common_screens/auth_screens/splash_screen/splash_screen.dart';
import '../views/customer_app/screens/edit_profile_screen/edit_profile_screen.dart';
import '../views/customer_app/screens/network_image_view_screen/network_image_view_screen.dart';
import '../views/customer_app/screens/property_details_screen/property_details_screen.dart';
import '../views/customer_app/screens/enquiry_screen/enquiry_screen_controller.dart';
import '../views/customer_app/screens/search_results_screen/search_results_screen.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.splashScreen, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.welcomeScreen, page: () => const WelcomeScreen()),
    GetPage(name: AppRoutes.loginScreen, page: () => const LoginScreen()),
    GetPage(name: AppRoutes.registerScreen, page: () => const RegisterScreen()),
    GetPage(
      name: AppRoutes.forgetPasswordScreen,
      page: () => const ForgetPasswordScreen(),
    ),
    GetPage(name: AppRoutes.imageViewScreen, page: () => ImageViewScreen()),
    GetPage(name: AppRoutes.mainScreen, page: () => const MainScreen()),
    GetPage(name: AppRoutes.searchScreen, page: () => const SearchScreen()),
    GetPage(
      name: AppRoutes.propertySearchScreen,
      page: () => const PropertySearchScreen(),
    ),
    GetPage(name: AppRoutes.otpInputScreen, page: () => OtpInputScreen()),
    GetPage(
      name: AppRoutes.propertyDetailsScreen,
      page: () => PropertyDetailsScreen(),
      preventDuplicates: false,
      // binding: PropertyDetailsScreenBinding(),
    ),

    GetPage(
      name: AppRoutes.passwordResetSuccessScreen,
      page: () => PasswordResetSuccessScreen(),
    ),
    GetPage(
      name: AppRoutes.searchResultsScreen,
      page: () => SearchResultsScreen(),
    ),

    GetPage(
      name: AppRoutes.allFeaturedPropertiesScreen,
      page: () => AllFeaturedPropertiesScreen(),
    ),

    GetPage(
      name: AppRoutes.allLuxuryPropertiesScreen,
      page: () => AllLuxuryPropertiesScreen(),
    ),
    GetPage(name: AppRoutes.allBlogsScreen, page: () => AllBlogsScreen()),
    GetPage(name: AppRoutes.blogDetailsScreen, page: () => BlogDetailsScreen()),
    GetPage(
      name: AppRoutes.projectDetailsScreen,
      page: () => ProjectDetailsScreen(),
    ),

    GetPage(
      name: AppRoutes.propertiesCompareScreen,
      page: () => PropertiesCompareScreen(),
    ),
    GetPage(
      name: AppRoutes.propertyEnquiryScreen,
      page: () => const PropertyEnquiryScreen(),
    ),
    GetPage(
      name: AppRoutes.enquirySuccessScreen,
      page: () => EnquirySuccessScreen(),
    ),
    GetPage(name: AppRoutes.editProfileScreen, page: () => EditProfileScreen()),
    GetPage(name: AppRoutes.privacyPolicy, page: () => PrivacyPolicy()),
    GetPage(
      name: AppRoutes.termsAndConditions,
      page: () => TermsAndConditions(),
    ),
    GetPage(name: AppRoutes.contactUs, page: () => ContactUs()),
    GetPage(name: AppRoutes.aboutUs, page: () => AboutUs()),
    GetPage(name: AppRoutes.faqs, page: () => const Faqs()),
    GetPage(
      name: AppRoutes.userToAgentChatScreen,
      page: () => UserToAgentChatScreen(),
    ),
    GetPage(name: AppRoutes.allProjects, page: () => AllProjects()),
    GetPage(
      name: AppRoutes.notificationsScreen,
      page: () => NotificationsScreen(),
    ),
    GetPage(
      name: AppRoutes.allPropertiesInCity,
      page: () => AllPropertiesInCity(),
    ),
    GetPage(name: AppRoutes.eventsScreen, page: () => EventsScreen()),
    GetPage(name: AppRoutes.categoryDetails, page: () => CategoryDetails()),
    GetPage(name: AppRoutes.compareScreen, page: () => CompareScreen()),
    GetPage(name: AppRoutes.allCitiesScreen, page: () => AllCitiesScreen()),
    GetPage(name: AppRoutes.chatHistoryScreen, page: () => ChatHistoryScreen()),
    GetPage(
      name: AppRoutes.brokerSellerDetailsScreen,
      page: () => BrokerSellerDetailsScreen(),
    ),
    GetPage(name: AppRoutes.submitUserDetails, page: () => SubmitUserDetails()),
    // GetPage(
    //   name: AppRoutes.agentContactDetailsScreen,
    //   page: () => AgentContactDetailsScreen(),
    // ),
    GetPage(
      name: AppRoutes.eventDetailsScreen,
      page: () => EventDetailsScreen(),
    ),
    GetPage(
      name: AppRoutes.deleteAccountScreen,
      page: () => DeleteAccountScreen(),
    ),

    // Tabs of the seller app, opened from the customer menu.
    GetPage(
      name: AppRoutes.sellerDashboard,
      page: () => const SellerTabPage(child: SellerDashboardScreen()),
    ),
    GetPage(
      name: AppRoutes.sellerProperties,
      page: () => const SellerTabPage(child: MyPropertiesScreen()),
    ),
    GetPage(
      name: AppRoutes.sellerProjects,
      page: () => const SellerTabPage(child: MyProjectsScreen()),
    ),
    GetPage(
      name: AppRoutes.sellerEvents,
      page: () => const SellerTabPage(child: MyEventsScreen()),
    ),

    //////////////////////////////////////////////
    //******* Seller / Broker routes*********
    //////////////////////////////////////////////
    GetPage(
      name: SellerRoutes.sellerMainScreen,
      page: () => SellerMainScreen(),
    ),
    GetPage(
      name: SellerRoutes.addPropertyScreen,
      page: () => const AddPropertyScreen(),
    ),
    GetPage(
      name: SellerRoutes.addProjectScreen,
      page: () => const AddProjectScreen(),
    ),
    GetPage(
      name: SellerRoutes.addEventScreen,
      page: () => const AddEventScreen(),
    ),
    GetPage(
      name: SellerRoutes.propertyDetailsScreen,
      page: () => const SellerPropertyDetails(),
    ),
    GetPage(
      name: SellerRoutes.projectDetailsScreen,
      page: () => const SellerProjectDetails(),
    ),
    GetPage(
      name: SellerRoutes.eventDetailsScreen,
      page: () => const SellerEventDetails(),
    ),
    GetPage(
      name: SellerRoutes.enquiriesScreen,
      page: () => const SellerEnquiriesScreen(),
    ),
    GetPage(
      name: SellerRoutes.enquiryDetailsScreen,
      page: () => const SellerEnquiryDetailsScreen(),
    ),
    GetPage(
      name: SellerRoutes.plansScreen,
      page: () => const SellerPlansScreen(),
    ),
    GetPage(
      name: SellerRoutes.planDetailsScreen,
      page: () => const PlanDetailsScreen(),
    ),
    GetPage(
      name: SellerRoutes.planOrdersScreen,
      page: () => const PlanOrdersScreen(),
    ),
  ];
}
