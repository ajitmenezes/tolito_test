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
import 'package:tolito_test/user_details.dart';

//void main() {
//runApp(const MyApp());
//}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  //final _baseUrl = 'https://www.world-rigs.com/waterwellrigs/indexjson.php';
  //int _page = 0;
  int _currentpage = 1;

  //final int _limit = 20;

  bool _isFirstLoadRunning = false;
  bool _mainContentLoadRunning = false;
  bool _isLoading = false;
  bool loadFriends = false;
  int listOffsetIndex = 1;
  List _posts = [];
  List _filteredList = [];
  bool _disableScroll = false;
  bool _connectRequestSuccess = false;
  List<int> rowWithTextIndex = [];
  List<int> distanceRating = [];
  List<int> userIndex = [];
  List<String> birthYears = [];
  String selectTabID = "0";
  String? _currentAddress;
  Position? _currentPosition;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  //////////////// Location, Distance and Walking Time Code END ////////////////////////

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Location services are disabled. Please enable the services',
          ),
        ),
      );
      return false;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permissions are denied')),
        );
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Location permissions are permanently denied, we cannot request permissions.',
          ),
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _getCurrentPosition() async {
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) return;
    await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high)
        .then((Position position) {
          setState(() => _currentPosition = position);
          _getAddressFromLatLng(_currentPosition!);
          _isFirstLoadRunning = false;
        })
        .catchError((e) {
          debugPrint(e);
        });
  }

  Future<void> _getAddressFromLatLng(Position position) async {
    await placemarkFromCoordinates(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
        )
        .then((List<Placemark> placemarks) {
          Placemark place = placemarks[0];
          setState(() {
            _currentAddress =
                '${place.street}, ${place.postalCode} ${place.country}';
          });
        })
        .catchError((e) {
          debugPrint(e);
        });
  }

  Future<String> getWalkingTime(
    double endLat,
    double endLng,
    int userId,
  ) async {
    await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high)
        .then((Position position) {
          setState(() => _currentPosition = position);
          _getAddressFromLatLng(_currentPosition!);
          //_isFirstLoadRunning = false;
        })
        .catchError((e) {
          debugPrint(e);
        });

    final apiKey =
        "AIzaSyAdB17Rdkm0ARJ2N4U_XQ8Tg6AZsoqccLA"; // Replace with your actual API key
    final url =
        'https://maps.googleapis.com/maps/api/distancematrix/json?'
        'units=imperial&'
        'origins=${_currentPosition!.latitude},${_currentPosition!.longitude}&'
        'destinations=$endLat,$endLng&'
        'mode=walking&' // Specify walking mode
        'key=$apiKey';

    final response = await http.get(Uri.parse(url));

    print('JSON Response: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // Parse the JSON response to extract the duration
      if (data['status'] == 'OK' &&
          data['rows'].isNotEmpty &&
          data['rows'][0]['elements'].isNotEmpty) {
        final durationText = data['rows'][0]['elements'][0]['duration']['text'];
        return durationText; // e.g., "15 mins"
      } else {
        return "Error: Could not calculate time.";
      }
    } else {
      return "Error: Network request failed.";
    }
  }

  Future<void> _setUserDistance() async {
    setState(() {
      _isFirstLoadRunning = true;
    });
    List<Future> futures = _filteredList.map((item) async {
      item['distance'] = getWalkingTime(
        item['user_latitude'],
        item['user_longitude'],
        item['user_id'],
      ); // Add a new property
      return item;
    }).toList();
    List _filteredListWithDistance = await Future.wait(futures);
    setState(() {
      _filteredList = _filteredListWithDistance;
      _isFirstLoadRunning = false;
    });
  }

  //////////////// Location, Distance and Walking Time Code END ////////////////////////

  Future<void> fetchNextPage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    setState(() => _isLoading = true);

    if (!loadFriends) {
      _currentpage++;

      final response = await http.post(
        Uri.parse(
          'https://www.tinkerelf.com/tolito/users/users_all_paginated.php?page=$_currentpage',
        ),
        body: {'to_user_id': fromUserId},
      );
      if (response.statusCode == 200) {
        final newItems = jsonDecode(response.body);
        setState(() {
          _posts.addAll(newItems);
          _isLoading = false;
          _filteredList = _posts;
          _filteredList = _filteredList.map((item) {
            item['distance'] = ''; // Add a new property
            return item;
          }).toList();
        });
      }
    } else {
      setState(() {
        listOffsetIndex = listOffsetIndex + 1;
        _isLoading = false;
        _filteredList = _posts.take(10 * listOffsetIndex).toList();
        _filteredList = _filteredList.map((item) {
          item['distance'] = ''; // Add a new property
          return item;
        }).toList();
      });
    }
  }

  void _firstLoad() async {
    setState(() {
      _isFirstLoadRunning = true;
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
        _posts = json.decode(res.body);
        _filteredList = _posts;
      });
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
    }
  }

  void _friendsLoad() async {
    setState(() {
      _mainContentLoadRunning = true;
    });

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    try {
      final res = await http.post(
        Uri.parse(
          "https://www.tinkerelf.com/tolito/users/user_friends_all.php",
        ),
        body: {'to_user_id': fromUserId},
      );
      setState(() {
        _posts = json.decode(res.body);
        _filteredList = _posts.take(10).toList();
        _mainContentLoadRunning = false;
        loadFriends = true;
      });
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
    }
  }

  void _allLoad() async {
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
        _posts = json.decode(res.body);
        _filteredList = _posts;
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
    _getCurrentPosition();
    _firstLoad();
    //_isFirstLoadRunning = false;
    _scrollController.addListener(() {
      if (_disableScroll == false) {
        if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent) {
          fetchNextPage();
        }
      }
    });
    _searchController.addListener(_performSearch);
  }

  void _performSearch() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    String query = _searchController.text.toLowerCase();
    try {
      final resFullList = await http.post(
        Uri.parse("https://www.tinkerelf.com/tolito/users/users_all.php"),
        body: {'to_user_id': fromUserId},
      );
      setState(() {
        if (query.isEmpty) {
          _filteredList = _posts;
          _disableScroll = false;
        } else {
          _filteredList = json.decode(resFullList.body).where((item) {
            return item['user_name'].toLowerCase().contains(query)
                ? true
                : false;
          }).toList();
          _disableScroll = true;
        }
      });
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
    }
    setState(() {});
  }

  Future<bool> _sendConnectRequest(String toUserId, int rowIndex) async {
    // Use http://10.0.2.2 for local server access from an Android emulator
    // or your server's public IP/domain
    var url = Uri.parse(
      "https://www.tinkerelf.com/tolito/users/user_connect_request.php",
    );

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String loginUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    var response = await http.post(
      url,
      body: {'to_user_id': toUserId, 'from_user_id': loginUserId},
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

  String _userKidsDesc(String birthYearsList) {
    birthYears = birthYearsList.split(',');
    DateTime now = DateTime.now();
    int currentYear = now.year;
    String userKidsDescription = "";
    List<int> birthYearsInt = birthYears.map((e) => int.parse(e)).toList();
    if (birthYears.length > 1) {
      birthYearsInt.sort();
      int maxAge = currentYear - birthYearsInt.first;
      int minAge = currentYear - birthYearsInt.last;
      return birthYearsInt.length.toString() +
          " kids | " +
          minAge.toString() +
          " - " +
          maxAge.toString() +
          " yrs";
    } else {
      int singleAge = currentYear - birthYearsInt[0];
      return "1 kid | " + singleAge.toString() + " yrs";
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          : Column(
              children: [
                SizedBox(height: 16),
      Container(
        width: double.infinity,
        alignment: Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown, // Or BoxFit.fill to force stretch
          child: Padding(
            padding: const EdgeInsets.only(left: 20.0),
            child: Text(
                  "Your Location",
                  style: GoogleFonts.figtree(
                    fontWeight: FontWeight.normal,
                    fontSize: 14,
                    color: Color(0xFF1C1C1C),
                  ),
                ),
          ),
        ),
      ),
      Container(
        width: double.infinity,
        alignment: Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown, // Or BoxFit.fill to force stretch
          child: Padding(
            padding: const EdgeInsets.only(left: 20.0, top: 8.0, bottom: 8.0, right: 20.0),
                    child: Text(
                      '${_currentAddress ?? ""}',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: GoogleFonts.figtree(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                  ),
        ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8.0, bottom: 8.0, left: 20.0, right: 20.0),
                  child: TextField(
                    controller: _searchController,
                    style: GoogleFonts.figtree(
                      fontWeight: FontWeight.normal,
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
                            _allLoad();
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
                            _friendsLoad();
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
                _mainContentLoadRunning
                    ? const Center(child: CircularProgressIndicator())
                    : Expanded(
                        child: ListView.separated(
                          //itemCount: _posts.length,
                          controller: _scrollController,
                          itemCount: _filteredList.length + 1,
                          itemBuilder: (context, index) {
                            if (index == _filteredList.length) {
                              return _isLoading
                                  ? Center(child: CircularProgressIndicator())
                                  : SizedBox();
                            }
                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UserDetailsPage(
                                    userID: _filteredList[index]['user_id'],
                                  ),
                                ),
                              ),
                              child: Card(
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
                                  subtitle: Column(
                                    children: [
                                      Text(
                                        maxLines: 4,
                                        _userKidsDesc(
                                              _filteredList[index]['children_birth_years'],
                                            ) +
                                            "\n" +
                                            _filteredList[index]['user_desc'],
                                        style: GoogleFonts.figtree(
                                          fontWeight: FontWeight.normal,
                                          fontSize: 14,
                                          color: Color(0xFF1C1C1C),
                                        ),
                                      ),
                                      /*FutureBuilder<String>(
                                future: getWalkingTime(
                                  _filteredList[index]['user_latitude'],
                                  _filteredList[index]['user_longitude'],
                                    _filteredList[index]['user_id']
                                ),
                                builder:
                                    (
                                      BuildContext context,
                                      AsyncSnapshot<String> snapshot,
                                    ) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        // While waiting for the data, show a loading indicator
                                        return CircularProgressIndicator();
                                      } else if (snapshot.hasError) {
                                        // If an error occurred, display the error message
                                        return Text('Error: ${snapshot.error}');
                                      } else {
                                        // When the data is successfully loaded, display it in a Text widget
                                        return Text(
                                          snapshot.data ??
                                              'Cannot calculate distance',
                                          // Use the data, or a default if null
                                          style: GoogleFonts.figtree(
                                            fontWeight: FontWeight.normal,
                                            fontSize: 14,
                                            color: Color(0xFF1C1C1C),
                                          ),
                                        );
                                      }
                                    },
                              ),*/
                                    ],
                                  ),
                                  trailing: SizedBox(
                                    // Constrain the Row's width
                                    width: 50, // Adjust width as needed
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
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              if (_filteredList[index]['connect_request_status'] ==
                                                  "X")
                                                IconButton(
                                                  icon: Icon(Icons.waving_hand),
                                                  onPressed: () {
                                                    print('Request sent');
                                                    _sendConnectRequest(
                                                      _filteredList[index]['user_id']
                                                          .toString(),
                                                      index,
                                                    );
                                                  },
                                                ),
                                              if (_filteredList[index]['connect_request_status'] ==
                                                  "C")
                                                IconButton(
                                                  icon: Icon(
                                                    Iconsax.message_circle,
                                                  ),
                                                  iconSize: 32.0,
                                                  color: Colors.blue,
                                                  onPressed: () {
                                                    // Put messaging action
                                                  },
                                                ),
                                              if (_filteredList[index]['connect_request_status'] ==
                                                  "P")
                                                Transform.flip(
                                                  flipX:
                                                      true, // Flips horizontally
                                                  child: IconButton(
                                                    icon: Icon(
                                                      Icons.waving_hand,
                                                    ),
                                                    color: Colors.blue,
                                                    onPressed: () {
                                                      print(
                                                        'Request confirmed',
                                                      );
                                                      _confirmConnectRequest(
                                                        _filteredList[index]['user_id']
                                                            .toString(),
                                                        index,
                                                      );
                                                    },
                                                  ),
                                                ),
                                            ],
                                          ),
                                  ),
                                ),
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
