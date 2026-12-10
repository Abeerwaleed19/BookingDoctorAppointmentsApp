import 'package:flutter/material.dart';
import '../model/doctor_model.dart';
import '../model/hospital_model.dart';
import '../network/favorite_service.dart';
import '../wedgits/confirm_bottom_sheet.dart';
import '../wedgits/doctor_card.dart';
import '../wedgits/hospital_card.dart';
import 'doctor_details.dart';
import 'hospital_details.dart';

class Favorites extends StatelessWidget {
  const Favorites({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text("Favorites"),
          bottom: TabBar(
            labelColor: Color(0xff2C3A52),
            unselectedLabelColor: Color(0xFF9AA0A6),
            indicatorColor: Color(0xff2C3A52),
            labelStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: "Doctors"),
              Tab(text: "Hospitals"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            StreamBuilder<List<DoctorModel>>(
              stream: FavoriteService.doctors(),
              builder: (context, snapshot) {
                final doctors = snapshot.data ?? [];
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (doctors.isEmpty) {
                  return Center(child: Text("No favorite doctors yet"));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    return DoctorCard(
                      doctor: doctor,
                      isFav: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DoctorDetails(doctor: doctor),
                          ),
                        );
                      },
                      onFavTap: () async {
                        final ok = await ConfirmBottomSheet.show(
                          context: context,
                          title: "Remove from Favorites?",
                          child: DoctorCard(doctor: doctor, isFav: true),
                          confirmText: "Yes, Remove",
                        );
                        if (ok) FavoriteService.toggleDoctor(doctor, true);
                      },
                    );
                  },
                );
              },
            ),
            StreamBuilder<List<HospitalModel>>(
              stream: FavoriteService.hospitals(),
              builder: (context, snapshot) {
                final hospitals = snapshot.data ?? [];
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (hospitals.isEmpty) {
                  return Center(child: Text("No favorite hospitals yet"));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: hospitals.length,
                  itemBuilder: (context, index) {
                    final hospital = hospitals[index];
                    return HospitalCard(
                      hospital: hospital,
                      isFav: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                HospitalDetails(hospital: hospital),
                          ),
                        );
                      },
                      onFavTap: () async {
                        final ok = await ConfirmBottomSheet.show(
                          context: context,
                          title: "Remove from Favorites?",
                          confirmText: "Yes, Remove",
                          child: Text(
                            hospital.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                        if (ok) FavoriteService.toggleHospital(hospital, true);
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
