import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../model/doctor_model.dart';
import '../model/hospital_model.dart';
import '../network/doctor_service.dart';
import '../wedgits/doctor_card.dart';
import '../wedgits/rating_stars.dart';
import 'doctor_details.dart';
import '../network/favorite_service.dart';

class HospitalDetails extends StatelessWidget {
  final HospitalModel hospital;
  const HospitalDetails({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    final point = LatLng(hospital.lat, hospital.lng);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Hospital Details"),
        actions: [
          StreamBuilder<Set<String>>(
            stream: FavoriteService.keys(),
            builder: (context, snap) {
              final isFav = (snap.data ?? {}).contains(
                FavoriteService.hospitalKey(hospital.id),
              );
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : Colors.black,
                ),
                onPressed: () =>
                    FavoriteService.toggleHospital(hospital, isFav),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
        children: [
          SizedBox(
            height: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                hospital.image,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(height: 14),
          Text(
            hospital.name,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 20, color: Colors.black),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  hospital.address,
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xff6B7280),
                    fontWeight: FontWeight(500),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Text(
                "${hospital.rating}",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              SizedBox(width: 6),
              RatingStars(rating: hospital.rating),
              SizedBox(width: 6),
              Text(
                "(${hospital.reviewsCount} Reviews)",
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xff6B7280),
                  fontWeight: FontWeight(500),
                ),
              ),
              Spacer(),
              Text(
                hospital.type,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xff6B7280),
                  fontWeight: FontWeight(500),
                ),
              ),
            ],
          ),
          SizedBox(height: 18),
          Text(
            "Location",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 180,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: point,
                  initialZoom: 15,
                  interactionOptions: InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.healthpal.app',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: point,
                        width: 44,
                        height: 44,
                        alignment: Alignment.topCenter,
                        child: Icon(
                          Icons.location_on,
                          size: 44,
                          color: Color(0xFF1F2A3C),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          Text(
            "Doctors",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 10),
          StreamBuilder<List<DoctorModel>>(
            stream: DoctorService.doctorsByHospital(hospital.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final doctors = snapshot.data ?? [];
              if (doctors.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      "No doctors in this hospital yet",
                      style: TextStyle(color: Color(0xFF9AA0A6)),
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  for (final doctor in doctors)
                    DoctorCard(
                      doctor: doctor,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DoctorDetails(doctor: doctor),
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
