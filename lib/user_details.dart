import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({required this.userID, super.key});

  final String userID;

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  bool _isFirstLoadRunning = false;
  List _posts = [];

  void _userLoad() async {
    setState(() {
      _isFirstLoadRunning = true;
    });
    try {
      final res = await http.post(
        Uri.parse("https://www.tinkerelf.com/tolito/users/user_find_by_id.php"),
        body: {'user_id': widget.userID},
      );
      setState(() {
        _posts = json.decode(res.body);
        _isFirstLoadRunning = false;
      });
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _userLoad();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        title: Text(
          'Tolito',
          style: GoogleFonts.barriecito(
            fontWeight: FontWeight.normal,
            fontSize: 20,
            color: Color(0xFF1C1C1C),
          ),
        ),
      ),
      body: _isFirstLoadRunning
          ? const Center(child: CircularProgressIndicator())
          : Row(
        crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width:20.0,
                    ),
                    Container(
                      child: CircleAvatar(
                          radius: 40, // Control the size of the circle
                          backgroundImage: NetworkImage(
                            "https://www.tinkerelf.com/tolito/panel/uploads/images/" +
                                _posts[0]['user_image'],
                          ),
                        ),
                    ),
                    SizedBox(
                      width:20.0,
                    ),
                    Flexible(
                    child: Container(
                      width: double.infinity,
                      height: 120,
                      child: Column(
                        children: [
                          Text(
                            "@" + _posts[0]['user_name'],
                            textAlign: TextAlign.left,
                            style: GoogleFonts.figtree(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1C1C1C),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 20.0),
                            child: Text(
                              _posts[0]['user_desc'],
                              textAlign: TextAlign.left,
                              maxLines: 3,
                              style: GoogleFonts.figtree(
                                fontSize: 14,
                                color: Color(0xFF1C1C1C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ),
                  ],
                ),
    );
  }
}
