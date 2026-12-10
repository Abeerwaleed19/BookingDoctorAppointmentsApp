import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../model/booking_model.dart';
import '../network/doctor_service.dart';
import '../utills/snackbar_service.dart';
import '../wedgits/button_wedgit.dart';
import '../wedgits/text_input.dart';

class AddReview extends StatefulWidget {
  final BookingModel booking;
  const AddReview({super.key, required this.booking});

  @override
  State<AddReview> createState() => _AddReviewState();
}

class _AddReviewState extends State<AddReview> {
  final _commentController = TextEditingController();
  double rating = 0;
  bool isSubmitting = false;
  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (isSubmitting) return;

    if (rating == 0) {
      BotToastService.showWarningMessage("Please select a rating");
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    EasyLoading.show();

    try {
      final ok = await DoctorService.addReview(
        doctorId: widget.booking.doctorId,
        bookingId: widget.booking.id,
        rating: rating,
        comment: _commentController.text.trim(),
      );
      if (!mounted) return;

      if (ok) {
        BotToastService.showSuccessMessage("Thanks for your review!");
        Navigator.pop(context);
      }
    } finally {
      EasyLoading.dismiss();

      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    return Scaffold(
      appBar: AppBar(title: Text("Add Review")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 16,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  b.doctorImage,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              Text(
                b.doctorName,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              Text(
                b.specialty,
                style: TextStyle(fontSize: 15, color: Color(0xFF9AA0A6)),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return IconButton(
                    onPressed: () {
                      setState(() {
                        rating = i + 1.0;
                      });
                    },
                    icon: Icon(
                      rating >= i + 1
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: Colors.amber,
                      size: 38,
                    ),
                  );
                }),
              ),
              TextInput(
                controller: _commentController,
                hintTextValue: "Write your review (optional)",
              ),
              SizedBox(height: 8),
              ButtonWidget(
                btnText: isSubmitting ? "Submitting..." : "Submit",
                onPressed: isSubmitting ? null : submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
