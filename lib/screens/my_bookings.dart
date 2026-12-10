import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../model/booking_model.dart';
import '../network/booking_service.dart';
import '../network/doctor_service.dart';
import '../utills/snackbar_service.dart';
import '../wedgits/button_wedgit.dart';
import '../wedgits/confirm_bottom_sheet.dart';
import 'add_review.dart';
import 'book_appointment.dart';
import 'doctor_details.dart';

class MyBookings extends StatefulWidget {
  const MyBookings({super.key});

  @override
  State<MyBookings> createState() => _MyBookingsState();
}

class _MyBookingsState extends State<MyBookings> {
  late final Stream<List<BookingModel>> _bookingsStream =
      BookingService.myBookings();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text("My Bookings"),
          bottom: TabBar(
            labelColor: Colors.black,
            unselectedLabelColor: Color(0xFF9AA0A6),
            indicatorColor: Colors.black,
            labelStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: "Upcoming"),
              Tab(text: "Completed"),
              Tab(text: "Canceled"),
            ],
          ),
        ),
        body: StreamBuilder<List<BookingModel>>(
          stream: _bookingsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text("Something went wrong"));
            }

            final all = snapshot.data ?? [];
            final upcoming = all.where((b) => b.isUpcoming).toList()
              ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
            final completed = all.where((b) => b.isCompleted).toList()
              ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
            final canceled = all.where((b) => b.isCanceled).toList()
              ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

            return TabBarView(
              children: [
                _BookingList(bookings: upcoming, tab: "upcoming"),
                _BookingList(bookings: completed, tab: "completed"),
                _BookingList(bookings: canceled, tab: "canceled"),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BookingList extends StatefulWidget {
  final List<BookingModel> bookings;
  final String tab;

  const _BookingList({required this.bookings, required this.tab});

  @override
  State<_BookingList> createState() => _BookingListState();
}

class _BookingListState extends State<_BookingList> {
  final Map<String, Future<bool>> _reviewStatusFutures = {};

  Future<bool> _checkReview(BookingModel booking) {
    return _reviewStatusFutures.putIfAbsent(
      booking.id,
      () => DoctorService.hasReviewed(
        doctorId: booking.doctorId,
        bookingId: booking.id,
      ),
    );
  }

  Future<void> _openDoctor(BuildContext context, BookingModel b) async {
    EasyLoading.show();

    try {
      final doctor = await DoctorService.getDoctor(b.doctorId);

      if (!context.mounted) return;

      if (doctor == null) {
        BotToastService.showErrorMessage("Doctor not found");
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => DoctorDetails(doctor: doctor)),
      );
    } catch (e) {
      BotToastService.showErrorMessage("Something went wrong");
    } finally {
      EasyLoading.dismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.bookings.isEmpty) {
      return Center(
        child: Text(
          "No ${widget.tab} bookings",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF9AA0A6),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: widget.bookings.length,
      itemBuilder: (context, index) {
        final b = widget.bookings[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Text(
                b.formattedDate,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),

              const Divider(height: 1, color: Color(0xFFE8EAED)),

              Row(
                spacing: 12,
                children: [
                  GestureDetector(
                    onTap: () {
                      _openDoctor(context, b);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        b.doctorImage,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 5,
                      children: [
                        Text(
                          b.doctorName,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        Text(b.specialty, style: TextStyle(fontSize: 13)),

                        Row(
                          spacing: 4,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: Color(0xFF9AA0A6),
                            ),

                            Expanded(
                              child: Text(
                                b.hospitalName,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF9AA0A6),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (widget.tab == "upcoming")
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: ButtonWidget(
                        btnText: "Cancel",
                        btnColor: Color(0xFFF7F8FA),
                        btnTextColor: Colors.black,
                        btnTextFontSize: 16,
                        onPressed: () async {
                          final ok = await ConfirmBottomSheet.show(
                            context: context,
                            title: "Cancel Appointment?",
                            message:
                                "Are you sure you want to cancel your appointment with ${b.doctorName}?",
                            cancelText: "No",
                            confirmText: "Yes, Cancel",
                          );

                          if (!ok) return;

                          EasyLoading.show();

                          try {
                            await BookingService.cancel(b);
                          } finally {
                            EasyLoading.dismiss();
                          }
                        },
                      ),
                    ),

                    Expanded(
                      child: ButtonWidget(
                        btnText: "Reschedule",
                        btnTextFontSize: 16,
                        onPressed: () async {
                          EasyLoading.show();

                          try {
                            final doctor = await DoctorService.getDoctor(
                              b.doctorId,
                            );

                            if (doctor == null || !context.mounted) {
                              return;
                            }

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    BookAppointment(doctor: doctor, booking: b),
                              ),
                            );
                          } finally {
                            EasyLoading.dismiss();
                          }
                        },
                      ),
                    ),
                  ],
                ),

              if (widget.tab == "completed")
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: ButtonWidget(
                        btnText: "Re-Book",
                        btnColor: Color(0xFFF7F8FA),
                        btnTextColor: Colors.black,
                        btnTextFontSize: 16,
                        onPressed: () => _openDoctor(context, b),
                      ),
                    ),
                    Expanded(
                      child: FutureBuilder<bool>(
                        future: _checkReview(b),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasError) {
                            return TextButton(
                              onPressed: () {
                                setState(() {
                                  _reviewStatusFutures.remove(b.id);
                                });
                              },
                              child: const Text("Retry"),
                            );
                          }
                          if (snapshot.data == true) {
                            return Container(
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7F8FA),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                "Reviewed",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green,
                                ),
                              ),
                            );
                          }

                          return ButtonWidget(
                            btnText: "Add Review",
                            btnTextFontSize: 16,
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddReview(booking: b),
                                ),
                              );

                              if (!mounted) return;

                              setState(() {
                                _reviewStatusFutures.remove(b.id);
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              if (widget.tab == "canceled")
                ButtonWidget(
                  btnText: "Re-Book",
                  btnColor: Color(0xFFF7F8FA),
                  btnTextColor: Colors.black,
                  btnTextFontSize: 16,
                  onPressed: () => _openDoctor(context, b),
                ),
            ],
          ),
        );
      },
    );
  }
}
