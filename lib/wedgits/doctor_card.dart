import 'package:flutter/material.dart';
import '../model/doctor_model.dart';

class DoctorCard extends StatelessWidget {
  final DoctorModel doctor;
  final bool isFav;
  final VoidCallback? onTap;
  final VoidCallback? onFavTap;

  const DoctorCard({
    super.key,
    required this.doctor,
    this.isFav = false,
    this.onTap,
    this.onFavTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
                width: 90,
                child: Image.asset(
                  doctor.image,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 5,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              doctor.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (onFavTap != null)
                            GestureDetector(
                              onTap: onFavTap,
                              child: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                size: 19,
                                color: isFav ? Colors.red : Colors.black,
                              ),
                            ),
                        ],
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
                      Row(
                        spacing: 4,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: Color(0xffFEB052),
                          ),
                          Text(
                            "${doctor.rating}  |  ${doctor.reviewsCount} Reviews",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF9AA0A6),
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
    );
  }
}
