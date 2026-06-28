import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:get/get.dart';

//void main() {
//runApp(const MyApp());
//}

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key});

  static const routeName = '/event_details';

  @override
  Widget build(BuildContext context) {

    // Extract arguments from the ModalRoute settings
    final args = ModalRoute
        .of(context)!
        .settings
        .arguments as Map<String, dynamic>;
    final String id = args['id'];

    return Scaffold(
      appBar: AppBar(
        title: Text("Event Details"),
      ),
      body: Center(
        child: Text('Item ID: $id'),
      ),
    );
  }
}