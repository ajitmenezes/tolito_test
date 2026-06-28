// Copyright 2019 Aleksander Woźniak
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:tolito_test/add_meetup.dart';
import 'package:tolito_test/edit_meetup.dart';
import 'package:tolito_test/home.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class UserCalendarPage extends StatefulWidget {
  const UserCalendarPage({super.key});

  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        textTheme: GoogleFonts.figtreeTextTheme(Theme.of(context).textTheme),
      ),
      home: HomePage(),
    );
  }

  @override
  State<UserCalendarPage> createState() => _UserCalendarPageState();
}

class _UserCalendarPageState extends State<UserCalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  DateTime? eventStartDate;
  bool _mainContentLoadRunning = false;
  bool _isLoading = false;
  bool loadFriends = false;
  bool isChecked = false;
  int listOffsetIndex = 1;
  List _posts = [];

  void _firstLoad() async {
    setState(() {
      _mainContentLoadRunning = true;
    });

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    try {
      final res = await http.post(
        Uri.parse(
          "https://www.tinkerelf.com/tolito/users/meetup_list_date_specific.php",
        ),
        body: {'event_start': DateFormat('yyyy-MM-dd').format(_selectedDay)},
      );
      setState(() {
        _posts = json.decode(res.body);
        _mainContentLoadRunning = false;
      });
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
    }
  }

  void _eventsLoad() async {
    setState(() {
      _isLoading = true;
    });

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    print(DateFormat('yyyy-MM-dd').format(_selectedDay));

    try {
      final res = await http.post(
        Uri.parse(
          "https://www.tinkerelf.com/tolito/users/meetup_list_date_specific.php",
        ),
        body: {'event_start': DateFormat('yyyy-MM-dd').format(_selectedDay)},
      );
      setState(() {
        _posts = json.decode(res.body);
        _isLoading = false;
      });
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
    }
  }

  Future<String> _loadFriends(String friendsIDs) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String fromUserId =
        prefs.getString('login_user_id') ?? 'No ID detected';

    try {
      final res = await http.post(
        Uri.parse(
          "https://www.tinkerelf.com/tolito/users/meetup_invited_friends.php",
        ),
        body: {'invited_friends_ids': friendsIDs},
      );
      return res.body;
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
      return err.toString();
    }
  }

  Future<String> _loadAcceptedInvite(String eventID) async {
    try {
      final res = await http.post(
        Uri.parse(
          "https://www.tinkerelf.com/tolito/users/meetup_accepted_invite.php",
        ),
        body: {'event_id': eventID},
      );
      return res.body;
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
      return err.toString();
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _firstLoad();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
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
      body: Column(
        children: [
          Row(
            children: [
              Flexible(
                child: TableCalendar(
                  firstDay: DateTime.utc(2010, 10, 16),
                  lastDay: DateTime.utc(2030, 3, 14),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  selectedDayPredicate: (day) {
                    // Use `selectedDayPredicate` to determine which day is currently selected.
                    // If this returns true, then `day` will be marked as selected.

                    // Using `isSameDay` is recommended to disregard
                    // the time-part of compared DateTime objects.
                    return isSameDay(_selectedDay, day);
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    if (!isSameDay(_selectedDay, selectedDay)) {
                      // Call `setState()` when updating the selected day
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                        _eventsLoad();
                      });
                    }
                  },
                  onFormatChanged: (format) {
                    if (_calendarFormat != format) {
                      // Call `setState()` when updating calendar format
                      setState(() {
                        _calendarFormat = format;
                      });
                    }
                  },
                  onPageChanged: (focusedDay) {
                    // No need to call `setState()` here
                    _focusedDay = focusedDay;
                  },
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _posts.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _posts.length) {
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
                          width: 50, // Adjust width as needed
                          child: Text(
                            DateFormat('HH:mm').format(
                              DateTime.parse(_posts[index]['event_start']),
                            ),
                            style: GoogleFonts.figtree(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1C1C1C),
                            ),
                          ),
                        ),
                        title: Text(
                          _posts[index]['event_name'],
                          style: GoogleFonts.figtree(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1C1C1C),
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  color: Colors.black,
                                  size: 20,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  _posts[index]['event_loc'],
                                  style: GoogleFonts.figtree(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1C1C1C),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                FutureBuilder<String>(
                                  future: _loadFriends(
                                    _posts[index]['invited_user_id'],
                                  ),
                                  builder: (context, snapshot) {
                                    /*if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Flexible(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                } */
                                    if (snapshot.hasError) {
                                      return Text("Error: ${snapshot.error}");
                                    } else if (snapshot.hasData) {
                                      return Text(
                                        snapshot.data!,
                                        style: GoogleFonts.figtree(
                                          fontSize: 14,
                                          color: Color(0xFF1C1C1C),
                                        ),
                                      );
                                    } else {
                                      return Text(
                                        "Loading...",
                                        style: TextStyle(
                                          fontStyle: FontStyle.italic,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                FutureBuilder<String>(
                                  future: _loadAcceptedInvite(
                                    _posts[index]['event_id'].toString(),
                                  ),
                                  builder: (context, snapshot) {
                                    /*if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Flexible(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                } */
                                    if (snapshot.hasError) {
                                      return Text("Error: ${snapshot.error}");
                                    } else if (snapshot.hasData) {
                                      return Text(
                                        snapshot.data!,
                                        style: GoogleFonts.figtree(
                                          fontSize: 14,
                                          color: Color(0xFF1C1C1C),
                                        ),
                                      );
                                    } else {
                                      return Text(
                                        "Loading...",
                                        style: TextStyle(
                                          fontStyle: FontStyle.italic,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: SizedBox(
                          // Constrain the Row's width
                          width: 100, // Adjust width as needed
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditUserMeetupPage(
                                        eventName: _posts[index]['event_name'],
                                        eventID: _posts[index]['event_id']
                                            .toString(),
                                        eventStartDate: _selectedDay,
                                        eventStartTime: DateTime.parse(
                                          _posts[index]['event_start'],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.black,
                                  size: 25.0,
                                ),
                              ),
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(
                                  Icons.delete_outlined,
                                  color: Colors.red,
                                  size: 25.0,
                                ),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddUserMeetupPage(eventStartDate: _selectedDay),
            ),
          );
        },
        label: const Text('Add Meetup'),
        icon: const Icon(Icons.add),
      ),
      /* floatingActionButton: SpeedDial(
        backgroundColor: Colors.blue,
        icon: Icons.add,
        spaceBetweenChildren: 10.0,
        iconTheme: IconThemeData(color: Colors.white, size: 25.0),
        children: [
          SpeedDialChild(
            // child: Text("Save"), // you can try using a Text widget as a child
            label: 'New Meetup',
            child: Icon(Icons.people_alt_outlined, color: Colors.black, size: 20.0,),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddUserMeetupPage(eventStartDate: _selectedDay),
                ),
              );
            },
          ),
          SpeedDialChild(
            // child: Text("Save"), // you can try using a Text widget as a child
            label: 'New Event',
            child: Icon(Icons.event, color: Colors.black, size: 20.0,),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddUserEventPage(eventStartDate: _selectedDay),
                ),
              );
            },
          ),
        ],
      ), */
    );
  }
}
