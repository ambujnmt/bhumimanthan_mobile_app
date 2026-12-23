abstract class AppRoutes {
  static const splashScreen = '/';
  static const welcomeScreen = '/welcome';
  static const loginScreen = '/login';
  static const registerScreen = '/register';
  static const forgetPasswordScreen = '/forget-password';
  static const mainScreen = '/main-screen';
  static const searchScreen = '/search';
  static const propertySearchScreen = '/property-search';
  static const otpInputScreen = '/otp-input';
  static const propertyDetailsScreen = '/property-details';
  static const passwordResetSuccessScreen = '/password-reset-success';
  static const searchResultsScreen = '/search-results';
  static final allFeaturedPropertiesScreen = '/all-featured-properties';
  static final allLuxuryPropertiesScreen = '/all-luxury-properties';
  static final allBlogsScreen = '/all-blogs';
  static final blogDetailsScreen = '/blog-details';
  static final projectDetailsScreen = '/project-details';
  static final imageViewScreen = '/image-view';
  static final propertiesCompareScreen = '/properties-compare';
  static const propertyEnquiryScreen = '/property-enquiry';
  static final enquirySuccessScreen = '/enquiry-submitted';
  static final editProfileScreen = '/edit-profile';
  static final termsAndConditions = '/terms-and-conditions';
  static final contactUs = '/contact-us';
  static final aboutUs = '/about-us';
  static const faqs = '/faqs';
  static final privacyPolicy = '/privacy-policy';
  static final userToAgentChatScreen = '/user-to-agent-chat';
  static final allProjects = '/all-projects';
  static final allPropertiesInCity = '/all-properties-in-city';
  static final notificationsScreen = '/notifications';
  static final eventsScreen = '/events';
  static const categoryDetails = '/category-details';
  static const compareScreen = '/compare';
  static const allCitiesScreen = '/all-cities';
  static const chatHistoryScreen = '/chat-history';
  static const eventDetailsScreen = '/event-details';
  static const submitUserDetails = '/get-agent-contact';
  // static const agentContactDetailsScreen = '/agent-contact-details';
  static const brokerSellerDetailsScreen = '/agent-details';
  static const deleteAccountScreen = '/delete-account';

  // Tabs of the seller app, opened from the customer menu.
  static const sellerDashboard = '/menu-seller-dashboard';
  static const sellerProperties = '/menu-seller-properties';
  static const sellerProjects = '/menu-seller-projects';
  static const sellerEvents = '/menu-seller-events';
}

//////////////////////////////////////////////
//******* Seller / Broker routes*********
//////////////////////////////////////////////
class SellerRoutes {
  static const sellerMainScreen = '/seller-main-screen';
  static const addPropertyScreen = '/seller-add-property';
  static const addProjectScreen = '/seller-add-project';
  static const addEventScreen = '/seller-add-event';
  static const propertyDetailsScreen = '/seller-property-details';
  static const projectDetailsScreen = '/seller-project-details';
  static const eventDetailsScreen = '/seller-event-details';
  static const enquiriesScreen = '/seller-enquiries';
  static const enquiryDetailsScreen = '/seller-enquiry-details';
  static const plansScreen = '/seller-plans';
  static const planDetailsScreen = '/seller-plan-details';
  static const planOrdersScreen = '/seller-plan-orders';
}
