import 'package:flutter/material.dart';
import '../model/doctor_model.dart';
import '../model/review_model.dart';
import '../network/doctor_service.dart';
import '../network/favorite_service.dart';
import '../wedgits/button_wedgit.dart';
import '../wedgits/rating_stars.dart';
import 'book_appointment.dart';
import 'reviews_screen.dart';

class DoctorDetails extends StatefulWidget {
  final DoctorModel doctor;
  const DoctorDetails({super.key, required this.doctor});

  @override
  State<DoctorDetails> createState() => _DoctorDetailsState();
}

class _DoctorDetailsState extends State<DoctorDetails> {

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Doctor Details"),
        actions: [
          StreamBuilder<Set<String>>(
            stream: FavoriteService.keys(),
            builder: (context, snapshot) {
              final isFav = (snapshot.data ?? {}).contains(
                FavoriteService.doctorKey(doctor.id),
              );
              return IconButton(
                onPressed: () => FavoriteService.toggleDoctor(doctor, isFav),
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : Colors.black,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.07),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 100,
                            child: Image.asset(doctor.image, fit: BoxFit.cover),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 6,
                                children: [
                                  Text(
                                    doctor.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    doctor.specialty,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xff4B5563),
                                    ),
                                  ),
                                  Row(
                                    spacing: 4,
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        size: 13,
                                        color: Color(0xff4B5563),
                                      ),
                                      Expanded(
                                        child: Text(
                                          doctor.hospitalName,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xff4B5563),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _Stat(
                        icon: Icons.groups_outlined,
                        value: "${doctor.patients}+",
                        label: "patients",
                      ),
                      _Stat(
                        icon: Icons.workspace_premium_outlined,
                        value: "${doctor.experience}+",
                        label: "experience",
                      ),
                      _Stat(
                        icon: Icons.star_outline_rounded,
                        value: "${doctor.rating}",
                        label: "rating",
                      ),
                      _Stat(
                        icon: Icons.chat_bubble_outline,
                        value: "${doctor.reviewsCount}",
                        label: "reviews",
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text(
                    "About me",
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text(
                    doctor.about,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xff6B7280),
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 18),
                  const Text(
                    "Working Time",
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text(
                    doctor.workingTime,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xff6B7280),
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Reviews",
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ReviewsScreen(doctor: doctor),
                            ),
                          );
                        },
                        child: Text(
                          "See All",
                          style: TextStyle(
                            fontSize: 15,
                            color: Color(0xff6B7280),
                            fontWeight: FontWeight(500),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  StreamBuilder<List<ReviewModel>>(
                    stream: DoctorService.reviews(doctor.id),
                    builder: (context, snapshot) {
                      final reviews = (snapshot.data ?? []).take(2).toList();
                      if (reviews.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            "No reviews yet",
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xff6B7280),
                              fontWeight: FontWeight(500),
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: reviews
                            .map((r) => ReviewTile(review: r))
                            .toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: ButtonWidget(
                btnText: "Book Appointment",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookAppointment(doctor: doctor),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _Stat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 6,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Color(0xffF3F4F6),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 22, color: Color(0xFF1F2A3C)),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Color(0xff6B7280))),
      ],
    );
  }
}

class ReviewTile extends StatelessWidget {
  final ReviewModel review;
  const ReviewTile({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            spacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.userName,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  Row(
                    spacing: 4,
                    children: [
                      Text("${review.rating}", style: TextStyle(fontSize: 15)),
                      RatingStars(rating: review.rating, size: 15),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Text(
            review.comment,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xff6B7280),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
