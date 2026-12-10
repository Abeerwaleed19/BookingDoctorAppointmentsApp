import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../model/booking_model.dart';
import '../model/doctor_model.dart';
import '../network/booking_service.dart';
import '../utills/snackbar_service.dart';
import '../wedgits/button_wedgit.dart';

class BookAppointment extends StatefulWidget {
  final DoctorModel doctor;
  final BookingModel? booking;
  const BookAppointment({super.key, required this.doctor, this.booking});

  @override
  State<BookAppointment> createState() => _BookAppointmentState();
}

class _BookAppointmentState extends State<BookAppointment> {
  late DateTime today;
  late DateTime selectedDay;
  late DateTime focusedDay;
  String? selectedTime;
  Set<String> booked = {};
  bool loadingSlots = false;
  BookingModel? current;

  Set<int> workDays = {
    DateTime.sunday,
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
  };
  int startMin = 9 * 60;
  int endMin = 17 * 60;

  static const _dayNames = {
    'mon': DateTime.monday,
    'tue': DateTime.tuesday,
    'wed': DateTime.wednesday,
    'thu': DateTime.thursday,
    'fri': DateTime.friday,
    'sat': DateTime.saturday,
    'sun': DateTime.sunday,
  };

  void _parseWorkingTime(String text) {
    final parts = text.split(',');

    final found = RegExp(r'(mon|tue|wed|thu|fri|sat|sun)[a-z]*')
        .allMatches(parts.first.toLowerCase())
        .map((m) => _dayNames[m.group(1)]!)
        .toList();
    if (found.length >= 2) {
      final days = <int>{};
      var d = found.first;
      while (true) {
        days.add(d);
        if (d == found.last) break;
        d = d % 7 + 1;
      }
      workDays = days;
    } else if (found.length == 1) {
      workDays = {found.first};
    }

    final hoursPart = parts.length > 1 ? parts.sublist(1).join(',') : '';
    final m = RegExp(
      r'(\d{1,2})[:.](\d{2})\s*(AM|PM)?\s*-\s*(\d{1,2})[:.](\d{2})\s*(AM|PM)?',
      caseSensitive: false,
    ).firstMatch(hoursPart);
    if (m != null) {
      int toMin(String h, String mi, String? ap) {
        var hour = int.parse(h);
        if (ap != null && hour <= 12) {
          final pm = ap.toUpperCase() == 'PM';
          if (pm && hour < 12) hour += 12;
          if (!pm && hour == 12) hour = 0;
        }
        return hour * 60 + int.parse(mi);
      }

      final s = toMin(m.group(1)!, m.group(2)!, m.group(3));
      final e = toMin(m.group(4)!, m.group(5)!, m.group(6));
      if (e > s) {
        startMin = s;
        endMin = e;
      }
    }
  }

  bool _isWorkDay(DateTime d) => workDays.contains(d.weekday);

  DateTime _nextWorkingDay(DateTime from) {
    var d = from;
    for (var i = 0; i < 7 && !_isWorkDay(d); i++) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  bool _inWorkingHours(String time) {
    final dt = BookingService.parseDateTime(
      BookingService.dateKey(selectedDay),
      time,
    );
    final m = dt.hour * 60 + dt.minute;
    return m >= startMin && m < endMin;
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    today = DateTime(now.year, now.month, now.day);
    current = widget.booking;
    _parseWorkingTime(widget.doctor.workingTime);

    if (current != null &&
        !current!.dateTime.isBefore(today) &&
        _isWorkDay(current!.dateTime)) {
      selectedDay = DateTime(
        current!.dateTime.year,
        current!.dateTime.month,
        current!.dateTime.day,
      );
      selectedTime = current!.time;
    } else {
      selectedDay = _nextWorkingDay(today);
    }
    focusedDay = selectedDay;
    _loadBooked();
  }

  Future<void> _loadBooked() async {
    setState(() {
      loadingSlots = true;
    });
    final result = await BookingService.bookedTimes(
      widget.doctor.id,
      BookingService.dateKey(selectedDay),
    );
    if (!mounted) return;
    setState(() {
      booked = result;
      if (current != null &&
          current!.date == BookingService.dateKey(selectedDay)) {
        booked.remove(current!.time);
      }
      loadingSlots = false;
    });
  }

  bool _isPast(String time) {
    if (!isSameDay(selectedDay, DateTime.now())) return false;
    final dt = BookingService.parseDateTime(
      BookingService.dateKey(selectedDay),
      time,
    );
    return dt.isBefore(DateTime.now());
  }

  Future<void> confirm() async {
    if (selectedTime == null) {
      BotToastService.showWarningMessage("Please select a time");
      return;
    }

    EasyLoading.show();
    BookingModel? result;
    if (current == null) {
      result = await BookingService.book(
        doctor: widget.doctor,
        day: selectedDay,
        time: selectedTime!,
      );
    } else {
      result = await BookingService.reschedule(
        booking: current!,
        day: selectedDay,
        time: selectedTime!,
      );
    }
    EasyLoading.dismiss();

    if (result == null) {
      _loadBooked();
      return;
    }

    current = result;
    _loadBooked();
    if (!mounted) return;

    final dateText = DateFormat('MMMM d, yyyy').format(result.dateTime);
    _showSuccessDialog(dateText, result.time);
  }

  void _showSuccessDialog(String dateText, String time) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: Color(0xFF8FBFAA),
                child: Icon(
                  Icons.verified_user_rounded,
                  color: Colors.white,
                  size: 44,
                ),
              ),
              Text(
                "Congratulations!",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Text(
                "Your appointment with ${widget.doctor.name} is confirmed for $dateText, at $time.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Color(0xFF9AA0A6)),
              ),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Color(0xFF1F2A3C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text("Done", style: TextStyle(fontSize: 18)),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(dialogContext),
                child: Text(
                  "Edit your appointment",
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9AA0A6),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          current != null && widget.booking != null
              ? "Reschedule"
              : "Book Appointment",
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  Text(
                    "Select Date",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Color(0xffeef0f6),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.07),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: TableCalendar(
                      firstDay: today,
                      lastDay: today.add(const Duration(days: 90)),
                      focusedDay: focusedDay,
                      selectedDayPredicate: (d) => isSameDay(d, selectedDay),
                      enabledDayPredicate: _isWorkDay,
                      calendarFormat: CalendarFormat.month,
                      availableCalendarFormats: const {
                        CalendarFormat.month: 'Month',
                      },
                      headerStyle: HeaderStyle(
                        formatButtonVisible: false,
                        titleTextStyle: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      calendarStyle: CalendarStyle(
                        outsideDaysVisible: false,
                        selectedDecoration: BoxDecoration(
                          color: Color(0xFF1F2A3C),
                          shape: BoxShape.circle,
                        ),
                        todayDecoration: BoxDecoration(
                          color: Colors.lightBlue.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle: TextStyle(color: Colors.black),
                      ),
                      onPageChanged: (d) => focusedDay = d,
                      onDaySelected: (selected, focused) {
                        setState(() {
                          selectedDay = DateTime(
                            selected.year,
                            selected.month,
                            selected.day,
                          );
                          focusedDay = focused;
                          selectedTime = null;
                        });
                        _loadBooked();
                      },
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "Select Hour",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 10),
                  if (loadingSlots)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 2.6,
                      children: BookingService.allTimes
                          .where(_inWorkingHours)
                          .map((time) {
                            final disabled =
                                booked.contains(time) || _isPast(time);
                            final active = selectedTime == time;
                            return GestureDetector(
                              onTap: disabled
                                  ? null
                                  : () {
                                      setState(() {
                                        selectedTime = time;
                                      });
                                    },
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active
                                      ? Color(0xFF1F2A3C)
                                      : Color(0xffF9FAFB),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  time,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: active
                                        ? Colors.white
                                        : disabled
                                        ? Color(0xFFE8EAED)
                                        : Colors.black,
                                    decoration: disabled
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                            );
                          })
                          .toList(),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: ButtonWidget(btnText: "Confirm", onPressed: confirm),
            ),
          ],
        ),
      ),
    );
  }
}
