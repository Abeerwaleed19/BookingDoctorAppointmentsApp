import 'package:flutter/material.dart';
import '../model/hospital_model.dart';
import '../network/favorite_service.dart';
import '../network/hospital_service.dart';
import '../wedgits/hospital_card.dart';
import 'hospital_details.dart';

class AllHospitals extends StatefulWidget {
  const AllHospitals({super.key});

  @override
  State<AllHospitals> createState() => _AllHospitalsState();
}

class _AllHospitalsState extends State<AllHospitals> {
  final TextEditingController _searchController = TextEditingController();
  String query = "";
  late final Stream<List<HospitalModel>> _hospitalsStream =
      HospitalService.hospitals();
  late final Stream<Set<String>> _favStream = FavoriteService.keys();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("Medical Hospitals")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => query = v.trim()),
              decoration: InputDecoration(
                hintText: "Search hospital...",
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight(400),
                  color: Color(0xFF9AA0A6),
                ),
                prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
                filled: true,
                fillColor: Color(0xFFF7F8FA),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Color(0xFFE8EAED)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Color(0xFFE8EAED)),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<Set<String>>(
              stream: _favStream,
              builder: (context, favSnapshot) {
                final favKeys = favSnapshot.data ?? {};
                return StreamBuilder<List<HospitalModel>>(
                  stream: _hospitalsStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    final q = query.toLowerCase();
                    final hospitals = (snapshot.data ?? [])
                        .where(
                          (h) =>
                              q.isEmpty ||
                              h.name.toLowerCase().contains(q) ||
                              h.address.toLowerCase().contains(q),
                        )
                        .toList();
                    if (hospitals.isEmpty) {
                      return Center(child: Text("No medical centers found"));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      itemCount: hospitals.length,
                      itemBuilder: (context, index) {
                        final hospital = hospitals[index];
                        final isFav = favKeys.contains(
                          FavoriteService.hospitalKey(hospital.id),
                        );
                        return HospitalCard(
                          hospital: hospital,
                          isFav: isFav,
                          onFavTap: () =>
                              FavoriteService.toggleHospital(hospital, isFav),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    HospitalDetails(hospital: hospital),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
