import 'package:bhumi_manthan/app_routes/app_pages.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'helpers/orientation_helper.dart';
import 'utils/app_imports.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    SharedPrefs.init(),
    dotenv.load(fileName: ".env"),
    OrientationHelper.lockPortrait(),
  ]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Bhumi Manthan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: CustomFonts.manrope,
        primaryColor: AppColors.primary,
        colorScheme: .fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.backgroundColor,
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColors.secondary,
          selectionHandleColor: AppColors.secondary,
        ),
      ),
      initialRoute: AppRoutes.splashScreen,
      getPages: AppPages.pages,
      routingCallback: (value) => closeKeyboard(),
    );
  }
}

//Added comment
