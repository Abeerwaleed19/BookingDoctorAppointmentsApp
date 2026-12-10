import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../model/booking_model.dart';
import '../model/doctor_model.dart';
import '../utills/snackbar_service.dart';
import 'notification_service.dart';

class SlotTakenException implements Exception {}

class BookingService {
  static final _db = FirebaseFirestore.instance;
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static const List<String> allTimes = [
    "09:00 AM",
    "09:30 AM",
    "10:00 AM",
    "10:30 AM",
    "11:00 AM",
    "11:30 AM",
    "03:00 PM",
    "03:30 PM",
    "04:00 PM",
    "04:30 PM",
  ];

  static String dateKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  static DateTime parseDateTime(String date, String time) {
    final t = DateFormat('hh:mm a', 'en').parse(time);
    final d = DateTime.parse(date);
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  static String _slotId(String date, String time) =>
      '${date}_${time.replaceAll(' ', '')}';

  static DocumentReference<Map<String, dynamic>> _slotRef(
    String doctorId,
    String date,
    String time,
  ) {
    return _db
        .collection("doctors")
        .doc(doctorId)
        .collection("slots")
        .doc(_slotId(date, time));
  }

  static Future<Set<String>> bookedTimes(String doctorId, String date) async {
    try {
      final snap = await _db
          .collection("doctors")
          .doc(doctorId)
          .collection("slots")
          .where("date", isEqualTo: date)
          .get();
      return snap.docs.map((d) => d.data()["time"] as String).toSet();
    } catch (e) {
      print("BOOKED TIMES ERROR: $e");
      return {};
    }
  }

  static Stream<List<BookingModel>> myBookings() {
    final uid = _uid;
    if (uid == null) return Stream.value([]);
    return _db
        .collection("bookings")
        .where("userId", isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
              .toList();
          list.sort((a, b) => b.dateTime.compareTo(a.dateTime));
          return list;
        });
  }

  static Future<void> markPastAsCompleted(List<BookingModel> bookings) async {
    final now = DateTime.now();
    final batch = _db.batch();
    var any = false;
    for (final b in bookings) {
      if (b.status == 'upcoming' && b.dateTime.isBefore(now)) {
        batch.update(_db.collection("bookings").doc(b.id), {
          "status": "completed",
        });
        any = true;
      }
    }
    if (any) await batch.commit();
  }

  static Future<void> updatePastBookingsOnStartup() async {
    final uid = _uid;

    if (uid == null) return;

    final snapshot = await _db
        .collection("bookings")
        .where("userId", isEqualTo: uid)
        .get();

    final bookings = snapshot.docs
        .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
        .toList();

    await markPastAsCompleted(bookings);
  }

  static Future<BookingModel?> book({
    required DoctorModel doctor,
    required DateTime day,
    required String time,
  }) async {
    final uid = _uid;
    if (uid == null) return null;

    final date = dateKey(day);
    final bookingRef = _db.collection("bookings").doc();
    final slotRef = _slotRef(doctor.id, date, time);

    final booking = BookingModel(
      id: bookingRef.id,
      userId: uid,
      doctorId: doctor.id,
      doctorName: doctor.name,
      specialty: doctor.specialty,
      hospitalName: doctor.hospitalName,
      doctorImage: doctor.image,
      date: date,
      time: time,
      dateTime: parseDateTime(date, time),
      status: 'upcoming',
    );

    try {
      await _db.runTransaction((tx) async {
        final slot = await tx.get(slotRef);
        if (slot.exists) throw SlotTakenException();
        tx.set(slotRef, {
          "date": date,
          "time": time,
          "bookingId": bookingRef.id,
          "userId": uid,
        });
        tx.set(bookingRef, booking.toMap());
      });

      NotificationService.add(
        type: 'success',
        title: 'Appointment Success',
        body:
            'You have successfully booked your appointment with ${doctor.name}.',
      );
      return booking;
    } on SlotTakenException {
      BotToastService.showErrorMessage("This time is already booked");
      return null;
    } on FirebaseException catch (e) {
      BotToastService.showErrorMessage(e.message ?? "Booking failed");
      return null;
    } catch (e) {
      BotToastService.showErrorMessage("Something Went Wrong.");
      return null;
    }
  }

  static Future<bool> cancel(BookingModel booking) async {
    try {
      final uid = _uid;

      if (uid == null) {
        throw Exception("Please login first");
      }

      final bookingRef =
      _db.collection("bookings").doc(booking.id);

      await _db.runTransaction((tx) async {
        final doc = await tx.get(bookingRef);

        if (!doc.exists) {
          throw Exception("Booking not found");
        }

        final data = doc.data()!;

        if (data['userId'] != uid) {
          throw Exception("You are not allowed to cancel this booking");
        }

        if (data['status'] != 'upcoming') {
          throw Exception("Only upcoming bookings can be canceled");
        }

        final dateTime =
        (data['dateTime'] as Timestamp).toDate();

        if (!dateTime.isAfter(DateTime.now())) {
          throw Exception("Appointment time has passed");
        }

        final slotRef = _slotRef(
          data['doctorId'] as String,
          data['date'] as String,
          data['time'] as String,
        );

        final slot = await tx.get(slotRef);

        if (slot.exists &&
            slot.data()?['bookingId'] == booking.id) {
          tx.delete(slotRef);
        }

        tx.update(bookingRef, {
          "status": "canceled",
        });
      });

      NotificationService.add(
        type: 'canceled',
        title: 'Appointment Cancelled',
        body:
        'You have successfully cancelled your appointment with ${booking.doctorName}.',
      );

      return true;
    } catch (e) {
      BotToastService.showErrorMessage(
        e.toString().replaceFirst("Exception: ", ""),
      );
      return false;
    }
  }

  static Future<BookingModel?> reschedule({
    required BookingModel booking,
    required DateTime day,
    required String time,
  }) async {
    final uid = _uid;

    if (uid == null) {
      BotToastService.showErrorMessage("Please login first");
      return null;
    }

    if (booking.userId != uid) {
      BotToastService.showErrorMessage(
        "You are not allowed to reschedule this booking",
      );
      return null;
    }

    final date = dateKey(day);
    final newSlot = _slotRef(booking.doctorId, date, time);
    final oldSlot = _slotRef(booking.doctorId, booking.date, booking.time);
    final bookingRef = _db.collection("bookings").doc(booking.id);
    final newDateTime = parseDateTime(date, time);

    try {
      await _db.runTransaction((tx) async {
        final bookingDoc = await tx.get(bookingRef);

        if (!bookingDoc.exists) {
          throw Exception("Booking not found");
        }

        if (bookingDoc.data()?['userId'] != uid) {
          throw Exception("You are not allowed to reschedule this booking");
        }

        if (newSlot.path != oldSlot.path) {
          final slot = await tx.get(newSlot);

          if (slot.exists) throw SlotTakenException();

          tx.delete(oldSlot);

          tx.set(newSlot, {
            "date": date,
            "time": time,
            "bookingId": booking.id,
            "userId": uid,
          });
        }

        tx.update(bookingRef, {
          "date": date,
          "time": time,
          "dateTime": Timestamp.fromDate(newDateTime),
          "status": "upcoming",
        });
      });

      NotificationService.add(
        type: 'changed',
        title: 'Scheduled Changed',
        body:
        'You have successfully changed your appointment with ${booking.doctorName}.',
      );

      return BookingModel(
        id: booking.id,
        userId: booking.userId,
        doctorId: booking.doctorId,
        doctorName: booking.doctorName,
        specialty: booking.specialty,
        hospitalName: booking.hospitalName,
        doctorImage: booking.doctorImage,
        date: date,
        time: time,
        dateTime: newDateTime,
        status: 'upcoming',
      );
    } on SlotTakenException {
      BotToastService.showErrorMessage("This time is already booked");
      return null;
    } on FirebaseException catch (e) {
      BotToastService.showErrorMessage(e.message ?? "Failed to reschedule");
      return null;
    } catch (e) {
      BotToastService.showErrorMessage(
        e.toString().replaceFirst("Exception: ", ""),
      );
      return null;
    }
  }

}
