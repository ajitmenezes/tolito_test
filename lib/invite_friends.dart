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
import 'package:tolito_test/user_calendar.dart';

//void main() {
//runApp(const MyApp());
//}

class InviteFriendsPage extends StatefulWidget {

  const InviteFriendsPage({required this.meetupDateTime, required this.meetupName, required this.meetupLocation, required this.meetupDescription, super.key});
  final DateTime meetupDateTime;
  final String meetupName;
  final String meetupLocation;
  final String meetupDescription;


  @override
  State<InviteFriendsPage> createState() => _InviteFriendsState();
}

class _InviteFriendsState extends State<InviteFriendsPage> {
  //final _baseUrl = 'https://www.world-rigs.com/waterwellrigs/indexjson.php';
  //int _page = 0;
  int _currentpage = 1;

  //final int _limit = 20;

  bool _mainContentLoadRunning = false;
  bool _isLoading = false;
  bool loadFriends = false;
  bool isChecked = false;
  int listOffsetIndex = 1;
  List _posts = [];
  List _filteredList = [];
  bool _disableScroll = false;
  List<int> rowSelectIndex = [];
  List<int> distanceRating = [];
  List<int> userIndex = [];
  List<String> birthYears = [];
  List<bool> _checkboxValues = [];
  String selectTabID = "0";
  List isSelected = [];
  List isSelectedOriginal = [];
  List<int> matchingIndices = [];
  List selectedUserIds = [];

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Future<void> fetchNextPage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    setState(() => _isLoading = true);

    if (loadFriends) {
      setState(() {
        listOffsetIndex = listOffsetIndex + 1;
        _isLoading = false;
        _filteredList = _posts.take(10 * listOffsetIndex).toList();
        isSelected.addAll(List.filled(10, false));
        isSelectedOriginal = isSelected;
        /* _filteredList = _filteredList.map((item) {
          item['distance'] = ''; // Add a new property
          return item;
        }).toList();*/
      });
    }
  }

  void _firstLoad() async {

    print(widget.meetupDateTime);
    print(widget.meetupName);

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
        isSelected = List.filled(10, false);
        isSelectedOriginal = isSelected;
        _mainContentLoadRunning = false;
        loadFriends = true;
      });
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
    }
  }

  Future<bool> _addMeetUp(DateTime meetupDateTime, String meetupName, String meetupLocation, String meetupDescription) async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId = prefs.getString('login_user_id') ?? 'No ID detected';

    for (int i = 0; i < isSelectedOriginal.length; i++) {
      if (isSelectedOriginal[i] == true) {
        selectedUserIds.add(_posts[i]['user_id']);
      }
    }

    String selectedUserIdsString = selectedUserIds.join(', ');

    var url = Uri.parse(
      "https://www.tinkerelf.com/tolito/users/add_meetup.php",
    );

    var response = await http.post(
      url,
      body: {'from_user_id': fromUserId, 'event_name': meetupName, 'meetup_datetime': meetupDateTime.toString(), 'meetup_location': meetupLocation, 'meetup_description': meetupDescription, 'invited_user_ids': selectedUserIdsString },
    );

    if (response.statusCode == 200) {
      print("${response.body}");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meetup has been added.')),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => const UserCalendarPage()));
      return true;
    } else {
      print("Request failed: ${response.body}");
      return false;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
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

    setState(() {
      if (query.isEmpty) {
        _filteredList = _posts;
        _disableScroll = false;
        isSelected = isSelectedOriginal;
      } else {
        _filteredList = _posts.where((item) {
          return item['user_name'].toLowerCase().contains(query) ? true : false;
        }).toList();

        // Find all indices where the item contains the query
        matchingIndices = _posts
            .asMap()
            .entries
            .where(
              (item) => item.value['user_name'].toLowerCase().contains(query),
            )
            .map((e) => e.key)
            .toList();

        print(matchingIndices);

        isSelected = isSelectedOriginal
            .asMap()
            .entries
            .where((entry) => matchingIndices.contains(entry.key))
            .map((entry) => entry.value)
            .toList();

        print(isSelected);

        _disableScroll = true;
      }
    });

    setState(() {});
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
      appBar: AppBar(centerTitle: true, backgroundColor: Colors.white),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 150,
                child: Padding(
                  // Adds spacing around the child
                  padding: const EdgeInsets.only(left: 20.0),
                  child: Text(
                    'Invite friends',
                    textAlign: TextAlign.left,
                    style: GoogleFonts.figtree(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Color(0xFF1C1C1C),
                    ),
                  ),
                ),
              ),
              Container(
                child:
                Padding(
                  // Adds spacing around the child
                  padding: const EdgeInsets.only(right: 20.0),
                child: SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () async {
                      _addMeetUp(widget.meetupDateTime, widget.meetupName, widget.meetupLocation, widget.meetupDescription);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF3B62FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Done',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              //SizedBox(height: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    bottom: 16.0,
                    left: 20.0,
                    right: 20.0,
                    top: 16.0,
                  ),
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
              ),
            ],
          ),
          _mainContentLoadRunning
              ? Row(
                  children: [
                    Expanded(child: Center(child: CircularProgressIndicator())),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        shrinkWrap: true,
                        //itemCount: _posts.length,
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
                                  radius: 50, // Control the size of the circle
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
                              trailing: SizedBox(
                                // Constrain the Row's width
                                width: 50, // Adjust width as needed
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Checkbox(
                                      // Current value
                                      shape: const CircleBorder(),
                                      value: isSelected[index],
                                      // Makes the checkbox round
                                      onChanged: (bool? newValue) {
                                        setState(() {
                                          isSelected[index] = newValue!;
                                          if (matchingIndices.isNotEmpty) {
                                            isSelectedOriginal[matchingIndices[index]] =
                                                newValue!;
                                          } else {
                                            isSelectedOriginal[index] =
                                                newValue!;
                                          }
                                          print(isSelected);
                                          print(isSelectedOriginal);
                                        });
                                      },
                                      checkColor: Colors.white,
                                      // Color of the check mark
                                      activeColor: Colors.green,
                                    ),
                                  ],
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
        ],
      ),
    );
  }
}
