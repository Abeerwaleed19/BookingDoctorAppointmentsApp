import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class BookingModel {
  final String id;
  final String userId;
  final String doctorId;
  final String doctorName;
  final String specialty;
  final String hospitalName;
  final String doctorImage;
  final String date;
  final String time;
  final DateTime dateTime;
  final String status;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.hospitalName,
    required this.doctorImage,
    required this.date,
    required this.time,
    required this.dateTime,
    required this.status,
  });

  bool get isCanceled => status == 'canceled';
  bool get isCompleted => !isCanceled && dateTime.isBefore(DateTime.now());
  bool get isUpcoming => !isCanceled && !isCompleted;

  String get formattedDate =>
      DateFormat('MMM d, yyyy - hh:mm a').format(dateTime);

  factory BookingModel.fromMap(String id, Map<String, dynamic> map) {
    return BookingModel(
      id: id,
      userId: map['userId'] ?? '',
      doctorId: map['doctorId'] ?? '',
      doctorName: map['doctorName'] ?? '',
      specialty: map['specialty'] ?? '',
      hospitalName: map['hospitalName'] ?? '',
      doctorImage: map['doctorImage'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      status: map['status'] ?? 'upcoming',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'specialty': specialty,
      'hospitalName': hospitalName,
      'doctorImage': doctorImage,
      'date': date,
      'time': time,
      'dateTime': Timestamp.fromDate(dateTime),
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
