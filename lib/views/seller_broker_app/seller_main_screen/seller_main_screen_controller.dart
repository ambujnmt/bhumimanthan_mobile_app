import 'dart:async';

import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/seller_dashboard_screen.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/seller_menu_screen/seller_menu_screen.dart';
import 'package:flutter/services.dart';

class SellerMainScreenController extends GetxController {
  final pageController = PageController();

  final currentIndex = 0.obs;

  void setCurrentIndex(int i) {
    if (i == currentIndex.value) return;
    currentIndex(i);
    pageController.jumpToPage(i);
  }

  final List<Map<String, dynamic>> tabs = [
    {
      'title': 'Home',
      'icon': Images.homeIcon,
      'screen': SellerDashboardScreen(),
    },
    {'title': 'Properties', 'icon': Images.apartmentIcon},
    {'title': 'Projects', 'icon': Images.contructionIcon},
    {'title': 'Events', 'icon': Images.calendarIcon},
    {'title': 'Menu', 'icon': Images.menuIcon, 'screen': SellerMenuScreen()},
  ];

  Timer? timer;
  void onBackPressed() {
    if (timer != null) {
      SystemNavigator.pop();
      return;
    }
    AppToast.show('Press back again to get exit.');
    timer = Timer(Duration(seconds: 2), () {
      timer?.cancel();
      timer = null;
    });
  }
}
