import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:get/get.dart';
import 'package:tolito_test/home.dart';
import 'package:tolito_test/events.dart';
import 'package:tolito_test/user_calendar.dart';
import 'package:tolito_test/notifications.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {

    final controller = Get.put(NavigationController());

    return Scaffold(
      bottomNavigationBar: Obx(
        () => NavigationBar(
          height: 80,
          elevation: 0,
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: (index) =>
              controller.selectedIndex.value = index,
          destinations: const [
            NavigationDestination(icon: Icon(Iconsax.home), label: 'Home'),
            NavigationDestination(
              icon: Icon(Iconsax.calendar),
              label: 'Calendar',
            ),
            NavigationDestination(
              icon: Icon(Iconsax.message),
              label: 'Messages',
            ),
            NavigationDestination(
                icon: Icon(Iconsax.apple),
                label: 'Events'
            ),
          ],
        ),
      ),
      body: Obx(() => controller.screens[controller.selectedIndex.value]),
    );
  }
}

class NavigationController extends GetxController {
  final Rx<int> selectedIndex = 0.obs;

  final screens = [
    const HomeScreen(),
    const UserCalendarPage(),
    const NotificationsScreen(),
    const EventsScreen(),
  ];
}
