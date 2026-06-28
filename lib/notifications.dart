import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

//void main() {
//runApp(const MyApp());
//}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const NotificationsPage(),
    );
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  int _currentpage = 1;

  //final int _limit = 20;
  bool _isFirstLoadRunning = false;
  bool _mainContentLoadRunning = false;
  bool _isLoading = false;
  List _friendsRequestList = [];
  List _filteredList = [];
  List<int> rowWithTextIndex = [];
  String fromUserId = '';
  String selectTabID = "0";
  bool loadFriends = false;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Future<void> fetchNextPage() async {
    _currentpage++;
    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('login_user_id', fromUserId);

    var url = Uri.parse(
      'https://www.tinkerelf.com/tolito/users/user_connect_request_notifications.php?page=$_currentpage',
    );
    var response = await http.post(url, body: {'from_user_id': fromUserId});
    if (response.statusCode == 200) {
      final newItems = jsonDecode(response.body);
      setState(() {
        _friendsRequestList.addAll(newItems);
        _isLoading = false;
        _filteredList = _friendsRequestList;
      });
    }
  }

  void _firstLoad() async {
    setState(() {
      _isFirstLoadRunning = true;
    });

    final prefs = await SharedPreferences.getInstance();
    //await prefs.setString('login_user_id', fromUserId);
    fromUserId = prefs.getString('login_user_id') ?? 'No ID detected';
    print(fromUserId);

    try {
      var url = Uri.parse(
        'https://www.tinkerelf.com/tolito/users/user_connect_request_notifications.php',
      );
      var response = await http.post(url, body: {'from_user_id': fromUserId});

      setState(() {
        _friendsRequestList = json.decode(response.body);
        _filteredList = _friendsRequestList;
      });
    } catch (err) {
      if (kDebugMode) {
        print('Something went wrong');
      }
    }

    setState(() {
      _isFirstLoadRunning = false;
    });
  }

  void _eventsLoad() async {
    setState(() {
      _mainContentLoadRunning = true;
    });

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    try {
      final res = await http.post(
        Uri.parse(
          "https://www.tinkerelf.com/tolito/users/users_all_paginated.php",
        ),
        body: {'to_user_id': fromUserId},
      );
      setState(() {
        _friendsRequestList = json.decode(res.body);
        _filteredList = _friendsRequestList;
        _mainContentLoadRunning = false;
        loadFriends = false;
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
    _firstLoad();
    /* _scrollController.addListener(() {
      if (_disableScroll == false) {
        if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent) {
          fetchNextPage();
        }
      }
    }); */
  }

  Future<bool> _confirmConnectRequest(String toUserId, int rowIndex) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    var url = Uri.parse(
      "https://www.tinkerelf.com/tolito/users/user_confirm_connect_request.php",
    );

    var response = await http.post(
      url,
      body: {'to_user_id': toUserId, 'from_user_id': fromUserId},
    );

    if (response.statusCode == 200) {
      print("Request successful: ${response.body}");
      setState(() {
        rowWithTextIndex.add(rowIndex);
      });
      return true;
    } else {
      print("Request failed: ${response.statusCode}");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Your App', style: TextStyle(color: Colors.white)),
      ),
      body: _isFirstLoadRunning
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      color: Color(0xFF1C1C1C),
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 4.0,
                        bottom: 4.0,
                        left: 20.0,
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectTabID = "0";
                            // Create a new, mutable map
                            /* _filteredList.removeWhere(
                          (map) => map['connect_request_status'] == 'X',
                        );
                        _filteredList.removeWhere(
                          (map) => map['connect_request_status'] == 'P',
                        );*/
                            //_allLoad();
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          // Customize the button's appearance
                          foregroundColor: selectTabID == "0"
                              ? Colors.white
                              : Colors.black,
                          // Text color
                          backgroundColor: selectTabID == "0"
                              ? Colors.black26
                              : Colors.tealAccent,
                          // Button background color
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              20,
                            ), // Set the desired corner radius
                          ),
                        ),
                        child: const Text('All'),
                      ),
                    ),
                    // Add space between buttons
                    const SizedBox(width: 5.0),
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 4.0,
                        bottom: 4.0,
                        left: 10.0,
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectTabID = "1";
                            // Create a new, mutable map
                            /* _filteredList.removeWhere(
                          (map) => map['connect_request_status'] == 'X',
                        );
                        _filteredList.removeWhere(
                          (map) => map['connect_request_status'] == 'P',
                        );*/
                            //_friendsLoad();
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          // Customize the button's appearance
                          foregroundColor: selectTabID == "1"
                              ? Colors.white
                              : Colors.black,
                          // Text color
                          backgroundColor: selectTabID == "1"
                              ? Colors.black26
                              : Colors.tealAccent,
                          // Button background color
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              20,
                            ), // Set the desired corner radius
                          ),
                        ),
                        child: const Text('Friends'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.0),
                Row(
                  children: [
                    Text(
                      "Friend Requests",
                      style: GoogleFonts.figtree(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.0),
                _mainContentLoadRunning
                    ? const Center(child: CircularProgressIndicator())
                    : Expanded(
                        child: ListView.separated(
                          //itemCount: _friendsRequestList.length,
                          controller: _scrollController,
                          itemCount: _filteredList.length + 1,
                          itemBuilder: (context, index) {
                            if (index == _filteredList.length) {
                              return _isLoading
                                  ? Center(child: CircularProgressIndicator())
                                  : SizedBox();
                            }
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              color: Colors.white,
                              // Sets the card's background color to blue
                              elevation: 0.0,
                              child: ListTile(
                                leading: SizedBox(
                                  // Constrain the Row's width
                                  width: 60, // Adjust width as needed
                                  child: CircleAvatar(
                                    radius:
                                        50, // Control the size of the circle
                                    backgroundImage: NetworkImage(
                                      "https://www.tinkerelf.com/tolito/panel/uploads/images/" +
                                          _filteredList[index]['user_image'],
                                    ),
                                  ),
                                ),
                                title: Text(
                                  "@" + _filteredList[index]['user_name'],
                                  style: GoogleFonts.figtree(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Color(0xFF1C1C1C),
                                  ),
                                ),
                                subtitle: Text(
                                  maxLines: 4,
                                  _filteredList[index]['user_desc'],
                                  style: GoogleFonts.figtree(
                                    fontWeight: FontWeight.normal,
                                    fontSize: 14,
                                    color: Color(0xFF1C1C1C),
                                  ),
                                ),
                                trailing: SizedBox(
                                  // Constrain the Row's width
                                  width: 40, // Adjust width as needed
                                  child: rowWithTextIndex.contains(index)
                                      ? const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Iconsax.tick_circle,
                                              color: Colors.green,
                                              size: 30.0,
                                            ),
                                          ],
                                        )
                                      : IconButton(
                                          icon: Icon(Icons.waving_hand),
                                          iconSize: 30.0,
                                          color: Colors.blue,
                                          onPressed: () {
                                            _confirmConnectRequest(
                                              _filteredList[index]['user_id']
                                                  .toString(),
                                              index,
                                            );
                                          },
                                        ),
                                ),

                                /*Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: Icon(Icons.waving_hand),
                            onPressed: () {
                              print('Call tapped');
                              /*_confirmConnectRequest(
                                _filteredList[index]['user_id']
                                    .toString(),
                                "5",
                                index,
                              );*/
                            },
                          ),
                        ],
                      ), */
                              ),
                            );
                          },
                          separatorBuilder: (context, index) {
                            return const Divider(
                              color: Colors.grey,
                              // A light color for the line
                              thickness: 0.5,
                              // A thin line
                              height: 1,
                              // Removes extra space around the divider
                              indent: 16,
                              // Optional: spacing from the left (leading edge)
                              endIndent:
                                  16, // Optional: spacing from the right (trailing edge)
                            );
                          },
                        ),
                      ),
                SizedBox(height: 10.0),
                Row(
                  children: [
                    Text(
                      "Friend Requests",
                      style: GoogleFonts.figtree(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.0),
                _mainContentLoadRunning
                    ? const Center(child: CircularProgressIndicator())
                    : Expanded(
                  child: ListView.separated(
                    //itemCount: _friendsRequestList.length,
                    controller: _scrollController,
                    itemCount: _filteredList.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _filteredList.length) {
                        return _isLoading
                            ? Center(child: CircularProgressIndicator())
                            : SizedBox();
                      }
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: Colors.white,
                        // Sets the card's background color to blue
                        elevation: 0.0,
                        child: ListTile(
                          leading: SizedBox(
                            // Constrain the Row's width
                            width: 60, // Adjust width as needed
                            child: CircleAvatar(
                              radius:
                              50, // Control the size of the circle
                              backgroundImage: NetworkImage(
                                "https://www.tinkerelf.com/tolito/panel/uploads/images/" +
                                    _filteredList[index]['user_image'],
                              ),
                            ),
                          ),
                          title: Text(
                            "@" + _filteredList[index]['user_name'],
                            style: GoogleFonts.figtree(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1C1C1C),
                            ),
                          ),
                          subtitle: Text(
                            maxLines: 4,
                            _filteredList[index]['user_desc'],
                            style: GoogleFonts.figtree(
                              fontWeight: FontWeight.normal,
                              fontSize: 14,
                              color: Color(0xFF1C1C1C),
                            ),
                          ),
                          trailing: SizedBox(
                            // Constrain the Row's width
                            width: 40, // Adjust width as needed
                            child: rowWithTextIndex.contains(index)
                                ? const Row(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Iconsax.tick_circle,
                                  color: Colors.green,
                                  size: 30.0,
                                ),
                              ],
                            )
                                : IconButton(
                              icon: Icon(Icons.waving_hand),
                              iconSize: 30.0,
                              color: Colors.blue,
                              onPressed: () {
                                _confirmConnectRequest(
                                  _filteredList[index]['user_id']
                                      .toString(),
                                  index,
                                );
                              },
                            ),
                          ),

                          /*Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: Icon(Icons.waving_hand),
                            onPressed: () {
                              print('Call tapped');
                              /*_confirmConnectRequest(
                                _filteredList[index]['user_id']
                                    .toString(),
                                "5",
                                index,
                              );*/
                            },
                          ),
                        ],
                      ), */
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return const Divider(
                        color: Colors.grey,
                        // A light color for the line
                        thickness: 0.5,
                        // A thin line
                        height: 1,
                        // Removes extra space around the divider
                        indent: 16,
                        // Optional: spacing from the left (leading edge)
                        endIndent:
                        16, // Optional: spacing from the right (trailing edge)
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
