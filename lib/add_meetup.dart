import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:location_picker_flutter/location_picker_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolito_test/invite_friends.dart';
import 'package:google_places_flutter/model/prediction.dart';

class AddUserMeetupPage extends StatefulWidget {
  const AddUserMeetupPage({required this.eventStartDate, super.key});

  final DateTime eventStartDate;

  @override
  State<AddUserMeetupPage> createState() => _AddUserMeetupPageState();
}

class _AddUserMeetupPageState extends State<AddUserMeetupPage> {

  final _eventNameController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _dateController.text = DateFormat('dd-MM-yyyy').format(widget.eventStartDate);
  }

  @override
  void dispose() {
    // Dispose of the controller when the widget is removed
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: widget.eventStartDate,
      firstDate: DateTime(2026),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      // Format the date and update the text field
      setState(() {
        _dateController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        initialEntryMode: TimePickerEntryMode.dial,
        builder: (BuildContext context, Widget? child) {
          // Force 24-hour mode regardless of device settings
          return MediaQuery(
              data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!);
        }
    );

        if (pickedTime != null && pickedTime != _selectedTime) {
      setState(() {
        _selectedTime = pickedTime;
        // Format the TimeOfDay and set it to the controller
        //final now = DateTime.now();
        final dt = DateTime(DateTime.now().year, DateTime.now().month,
            DateTime.now().day, pickedTime.hour, pickedTime.minute);
        // Use DateFormat.jm() to format as 5:30 PM [6]
        _timeController.text = DateFormat.Hm().format(dt);
      });
    }
  }

            @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(centerTitle: true, backgroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add a Meetup',
              style: GoogleFonts.figtree(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Color(0xFF1C1C1C),
              ),
            ),
            SizedBox(height: 20.0),
            TextField(
              controller: _eventNameController,
              style: GoogleFonts.figtree(
                fontWeight: FontWeight.normal,
                fontSize: 16,
                color: Color(0xFF1C1C1C),
              ),
              decoration: InputDecoration(
                labelText: 'Meetup name...',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20.0),
            TextFormField(
              controller: _dateController,
              style: GoogleFonts.figtree(
                textStyle: TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 16,
                  color: Color(0xFF1C1C1C),
                ),
              ),
              readOnly: true, // Prevents manual keyboard entry
              decoration: InputDecoration(
                labelText: 'Select Date',
                hintText: 'yyyy-MM-dd',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today), // Optional calendar icon
              ),
              onTap: () {
                // Dismiss the keyboard if it is already open and show the date picker
                FocusScope.of(context).requestFocus(new FocusNode());
                _selectDate(context);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Event Date';
                }
                return null;
              },
            ),
            SizedBox(height: 20.0),
            TextFormField(
              controller: _timeController, // Use the controller
              style: GoogleFonts.figtree(
                  textStyle: TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 16,
                  color: Color(0xFF1C1C1C),
                  ),
              ),
              readOnly: true, // Prevents manual text input to ensure consistency
              decoration: const InputDecoration(
                labelText: 'Select Meetup Time',
                hintText: 'Choose a time',
                suffixIcon: Icon(Icons.access_time),
                border: OutlineInputBorder(),
              ),
              onTap: () {
                // Dismiss the keyboard and show the time picker when tapped
                FocusScope.of(context).requestFocus(FocusNode());
                _selectTime(context);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please set a meetup time.';
                }
                return null;
              },
            ),
            SizedBox(height: 26),
            GooglePlaceAutoCompleteTextField(
                textEditingController: _locationController,
                googleAPIKey: 'AIzaSyAdB17Rdkm0ARJ2N4U_XQ8Tg6AZsoqccLA',
                textStyle: GoogleFonts.figtree(
                    textStyle: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 16,
                      color: Color(0xFF1C1C1C),
                    ),
                ),
                inputDecoration: const InputDecoration(
                  labelText: 'Select Meetup Location',
                  hintText: 'Choose a location',
                  suffixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
        itemClick: (Prediction prediction) {
          // Sets the value to the textfield
          _locationController.text = prediction.description ?? "";
        },
        // ... other parameters
      ),
            SizedBox(height: 26.0),
            TextField(
              controller: _descriptionController,
              style: GoogleFonts.figtree(
                fontWeight: FontWeight.normal,
                fontSize: 16,
                color: Color(0xFF1C1C1C),
              ),
              maxLines: 5,
              minLines: 1,
              decoration: InputDecoration(
                labelText: 'More details...',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              height: 49,
              child: ElevatedButton(
                onPressed: () async {
                  print(_timeController.text);
                  //DateTime meetupSet = DateFormat('dd-MM-yyyy hh:mm').parse("${_dateController.text} ${_timeController.text}");
                  //print (meetupSet);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          InviteFriendsPage(meetupDateTime: DateFormat('dd-MM-yyyy HH:mm').parse("${_dateController.text} ${_timeController.text}"), meetupName: _eventNameController.text, meetupLocation: _locationController.text, meetupDescription: _descriptionController.text),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF3B62FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Next',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      /*Center(
        child: Text(
          widget.eventStartDate.toString(),
          textAlign: TextAlign.center,
          style: GoogleFonts.figtree(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFF1C1C1C),
          ),
        ),
      ),*/
    );
  }
}
