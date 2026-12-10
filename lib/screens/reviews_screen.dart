import 'package:flutter/material.dart';
import '../model/doctor_model.dart';
import '../model/review_model.dart';
import '../network/doctor_service.dart';
import 'doctor_details.dart';

class ReviewsScreen extends StatelessWidget {
  final DoctorModel doctor;
  const ReviewsScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("Reviews")),
      body: StreamBuilder<List<ReviewModel>>(
        stream: DoctorService.reviews(doctor.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final reviews = snapshot.data ?? [];
          if (reviews.isEmpty) {
            return Center(
              child: Text(
                "No reviews yet",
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
            itemCount: reviews.length,
            itemBuilder: (context, index) => ReviewTile(review: reviews[index]),
          );
        },
      ),
    );
  }
}
