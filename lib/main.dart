import 'package:flutter/material.dart';
import 'package:tolito_test/navigation_menu.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginPage());
  }
}

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isLoggedIn = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // To store a user token
  Future<void> _checkUserLogin(
    bool isLoggedIn,
    String userName,
    String userPassword,
  ) async {
    String loginUserId = '';
    // Check User Login details with IF
    // try (post userName and userPassword to user_check_login.php and check return value)
    // if (true), do the below
    isLoggedIn = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', isLoggedIn);
    await prefs.setString('login_user_id', loginUserId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true, // Optional: Extends body behind AppBar
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            // Use AssetImage for local assets
            image: AssetImage('assets/images/Tolito-Main-Page-BG.jpg'),
            // Set repeat to ImageRepeat.repeat to tile the image
            repeat: ImageRepeat.repeat,
            // You can use a specific fit if needed, e.g., BoxFit.none
            fit: BoxFit.none,
          ),
        ),
        child: Center(
          child: Container(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Welcome',
                    style: GoogleFonts.figtree(
                      fontWeight: FontWeight.normal,
                      fontSize: 26,
                      color: Color(0xFF1C1C1C),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Sign In to continue',
                    style: GoogleFonts.figtree(
                      fontWeight: FontWeight.normal,
                      fontSize: 18,
                      color: Color(0xFF1C1C1C),
                    ),
                  ),
                  SizedBox(height: 26),
                  TextField(
                    controller: _usernameController,
                    style: GoogleFonts.figtree(
                      fontWeight: FontWeight.normal,
                      fontSize: 16,
                      color: Color(0xFF1C1C1C),
                    ),
                    decoration: InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    style: GoogleFonts.figtree(
                      fontWeight: FontWeight.normal,
                      fontSize: 16,
                      color: Color(0xFF1C1C1C),
                    ),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                  ),
                  SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 49,
                    child: ElevatedButton(
                      onPressed: () async {
                        // Handle login
                        //String loginUserId = "8";
                        print (_usernameController.text);
                        // Check User Login details with IF
                        // try (post userName and userPassword to user_check_login.php and check return value)
                        // if (true), do the below
                        var url = Uri.parse(
                          "https://www.tinkerelf.com/tolito/users/user_check_login.php",
                        );

                        var response = await http.post(
                          url,
                          body: {
                            'user_name': _usernameController.text,
                            'user_password': _passwordController.text,
                          },
                        );

                        if (response.statusCode == 200) {
                          var userData = json.decode(response.body); // Decode the response body string
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('is_logged_in', isLoggedIn);
                          await prefs.setString('login_user_id', userData[0]["user_id"].toString());
                          if (context.mounted) {
                            // Best practice to check mounted property after an async gap
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NavigationMenu(),
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF3B62FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Login',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 26),
                  Center(
                    child: Text(
                      'Forgot Password?',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Color(0xFF87879D)),
                    ),
                  ),
                  SizedBox(height: 10),
                  Center(
                    child: Text(
                      "Don't have an account? Sign Up",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.figtree(
                        fontWeight: FontWeight.normal,
                        fontSize: 14,
                        color: Color(0xFF87879D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
