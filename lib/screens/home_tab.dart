import 'package:flutter/material.dart';
import '../model/hospital_model.dart';
import '../network/hospital_service.dart';
import '../network/notification_service.dart';
import '../network/user_service.dart';
import '../utills/specialties.dart';
import '../wedgits/hospital_card.dart';
import 'all_doctors.dart';
import 'notifications_screen.dart';
import 'hospital_details.dart';
import 'all_hospitals.dart';
import 'home_banner.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Location",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          fontWeight: FontWeight(500),
                        ),
                      ),
                      StreamBuilder<Map<String, dynamic>?>(
                        stream: UserService.profileStream(),
                        builder: (context, snapshot) {
                          final city =
                              snapshot.data?['city'] ?? 'Your location';
                          return Row(
                            spacing: 4,
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 16,
                                color: Colors.grey,
                              ),
                              Text(
                                city,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NotificationsScreen(),
                      ),
                    );
                  },
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          border: Border.all(color: Color(0xFFE8EAED)),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.notifications, size: 23),
                      ),
                      StreamBuilder<int>(
                        stream: NotificationService.unreadCount(),
                        builder: (context, snapshot) {
                          final count = snapshot.data ?? 0;

                          if (count == 0) {
                            return SizedBox.shrink();
                          }

                          return Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              constraints: BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              child: Center(
                                child: Text(
                                  count > 99 ? '99+' : '$count',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AllDoctors(autofocus: true),
                  ),
                );
              },
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Color(0xFFF7F8FA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFE8EAED)),
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    Icon(Icons.search, size: 23, color: Colors.grey),
                    Text(
                      "Search doctor...",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            HomeBanner(),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Categories",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AllDoctors(),
                      ),
                    );
                  },
                  child: Text(
                    "See All",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.90,
              children: specialties.map((s) {
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            AllDoctors(initialSpecialty: s.name),
                      ),
                    );
                  },
                  child: Column(
                    spacing: 6,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: s.color,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: s.asset != null
                            ? Padding(
                                padding: const EdgeInsets.all(12),
                                child: Image.asset(s.asset!),
                              )
                            : Icon(s.icon, color: Colors.white),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          s.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight(600),
                            color: Color(0xff4B5563),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Medical Hospitals",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AllHospitals(),
                      ),
                    );
                  },
                  child: Text(
                    "See All",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            StreamBuilder<List<HospitalModel>>(
              stream: HospitalService.hospitals(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return SizedBox(
                    height: 200,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final hospitals = snapshot.data ?? [];
                if (hospitals.isEmpty) {
                  return SizedBox(
                    height: 100,
                    child: Center(child: Text("No medical hospitals yet")),
                  );
                }
                return SizedBox(
                  height: 340,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: hospitals.length,
                    separatorBuilder: (_, __) => SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      return
                        HospitalCard(
                        hospital: hospitals[index],
                        width: 240,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  HospitalDetails(hospital: hospitals[index]),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

