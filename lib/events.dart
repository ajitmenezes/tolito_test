import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:get/get.dart';
import 'package:tolito_test/event_details.dart';

//void main() {
//runApp(const MyApp());
//}

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(primarySwatch: Colors.lightBlue),
      home: const EventsPage(),

      routes: {
        EventDetailsScreen.routeName: (context) => const EventDetailsScreen(),
      },
    );
  }
}

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  //final _baseUrl = 'https://www.world-rigs.com/waterwellrigs/indexjson.php';
  //int _page = 0;
  int _currentpage = 1;

  //final int _limit = 20;

  bool _isFirstLoadRunning = false;
  bool _isLoading = false;
  List _posts = [];
  List _filteredList = [];
  bool _initSearch = false;
  bool _disableScroll = false;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Future<void> fetchNextPage() async {
    _currentpage++;
    setState(() => _isLoading = true);
    final response = await http.get(
      Uri.parse(
        'https://www.world-rigs.com/waterwellrigs/indexjson.php?page=$_currentpage',
      ),
    );
    if (response.statusCode == 200) {
      final newItems = jsonDecode(response.body);
      setState(() {
        _posts.addAll(newItems);
        _isLoading = false;
        _filteredList = _posts;
      });
    }
  }

  void _firstLoad() async {
    setState(() {
      _isFirstLoadRunning = true;
    });

    try {
      final res = await http.get(
        Uri.parse("https://www.world-rigs.com/waterwellrigs/indexjson.php"),
      );
      setState(() {
        _posts = json.decode(res.body);
        _filteredList = _posts;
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _firstLoad();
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
    String query = _searchController.text.toLowerCase();
    try {
      final resFullList = await http.get(
        Uri.parse(
          "https://www.world-rigs.com/waterwellrigs/indexjson_full_list.php",
        ),
      );
      setState(() {
        if (query.isEmpty) {
          _filteredList = _posts;
          _disableScroll = false;
        } else {
          _initSearch = true;
          _filteredList = json.decode(resFullList.body).where((item) {
            return item['tc_rig_name'].toLowerCase().contains(query)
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

  String cleanHtmlString(String htmlText) {
    // Remove all HTML tags
    RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
    String noHtml = htmlText.replaceAll(exp, '');

    // Remove double quotes
    String noQuotes = noHtml.replaceAll('"', '');

    return noQuotes;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your news', style: TextStyle(color: Colors.white)),
      ),
      body: _isFirstLoadRunning
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    style: GoogleFonts.figtree(
                      fontWeight: FontWeight.normal,
                      fontSize: 16,
                      color: Color(0xFF1C1C1C),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    //itemCount: _posts.length,
                    controller: _scrollController,
                    itemCount: _filteredList.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _filteredList.length) {
                        return _isLoading
                            ? Center(child: CircularProgressIndicator())
                            : SizedBox();
                      }
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          // Aligns children to the left edge horizontally (cross axis)
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              padding: EdgeInsets.all(20.0),
                              child: ClipRRect(
                                // Define the border radius for the corners
                                borderRadius: BorderRadius.circular(10.0),
                                child: AspectRatio(
                                  aspectRatio:
                                      1.0, // Forces a 1:1 (square) ratio
                                  child: Image.network(
                                    "https://www.world-rigs.com/panel/images/uploads/" +
                                        _filteredList[index]['image1'],
                                    fit: BoxFit
                                        .cover, // Fills the aspect ratio while maintaining proportion
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                              ),
                              child: Text(
                                _filteredList[index]['tc_rig_name'],
                                textAlign: TextAlign.left,
                                style: GoogleFonts.figtree(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Color(0xFF1C1C1C),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 20.0,
                                right: 20.0,
                                top: 20.0,
                              ),
                              child: Text(
                                cleanHtmlString(
                                      _filteredList[index]['tc_rig_specification'],
                                    ) ??
                                    '',
                                textAlign: TextAlign.left,
                                maxLines: 2,
                                style: GoogleFonts.figtree(
                      fontWeight: FontWeight.normal,
                      fontSize: 16,
                      color: Color(0xFF1C1C1C),
                      ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 20.0,
                                right: 20.0,
                                top: 20.0,
                              ),
                              child: SizedBox(
                                // Constrain the Row's width
                                child: Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Iconsax.text,
                                        size: 50.0,
                                        color: Colors.blue,
                                      ),
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          EventDetailsScreen.routeName,
                                          arguments: {
                                            'id':
                                                _filteredList[index]['tc_wr_rig_id'],
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
