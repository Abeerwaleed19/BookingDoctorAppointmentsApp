import 'package:flutter/material.dart';
import '../model/doctor_model.dart';
import '../network/doctor_service.dart';
import '../network/favorite_service.dart';
import '../utills/specialties.dart';
import '../wedgits/doctor_card.dart';
import 'doctor_details.dart';

class AllDoctors extends StatefulWidget {
  final String? initialSpecialty;
  final bool autofocus;
  const AllDoctors({super.key, this.initialSpecialty, this.autofocus = false});

  @override
  State<AllDoctors> createState() => _AllDoctorsState();
}

class _AllDoctorsState extends State<AllDoctors> {
  final TextEditingController _searchController = TextEditingController();
  String selected = "All";
  String query = "";
  String sortBy = "Default";
  late final Stream<List<DoctorModel>> _doctorsStream = DoctorService.doctors();
  late final Stream<Set<String>> _favStream = FavoriteService.keys();
  @override
  void initState() {
    super.initState();
    selected = widget.initialSpecialty ?? "All";
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DoctorModel> _apply(List<DoctorModel> all) {
    var list = all.where((d) {
      final matchSpecialty = selected == "All" || d.specialty == selected;
      final q = query.toLowerCase();
      final matchQuery =
          q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q) ||
          d.hospitalName.toLowerCase().contains(q);
      return matchSpecialty && matchQuery;
    }).toList();

    if (sortBy == "Rating") {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (sortBy == "Name") {
      list.sort((a, b) => a.name.compareTo(b.name));
    }
    return list;
  }

  void _showSort() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 16),
              Text(
                "Sort by",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              for (final option in ["Default", "Rating", "Name"])
                ListTile(
                  title: Text(option),
                  trailing: sortBy == option
                      ? Icon(Icons.check, color: Colors.black)
                      : null,
                  onTap: () {
                    setState(() {
                      sortBy = option;
                    });
                    Navigator.pop(context);
                  },
                ),
              SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final chips = ["All", ...specialties.map((s) => s.name)];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("All Doctors")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: TextField(
              controller: _searchController,
              autofocus: widget.autofocus,
              onChanged: (value) {
                setState(() {
                  query = value.trim();
                });
              },
              decoration: InputDecoration(
                hintText: "Search doctor...",
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey,
                ),
                prefixIcon: Icon(Icons.search, size: 23, color: Colors.grey),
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
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: chips.length,
              separatorBuilder: (_, __) => SizedBox(width: 8),
              itemBuilder: (context, index) {
                final active = chips[index] == selected;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selected = chips[index];
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? Colors.black : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.black),
                    ),
                    child: Text(
                      chips[index],
                      style: TextStyle(
                        fontSize: 14,
                        color: active ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<Set<String>>(
              stream: _favStream,
              builder: (context, favSnapshot) {
                final favKeys = favSnapshot.data ?? {};
                return StreamBuilder<List<DoctorModel>>(
                  stream: _doctorsStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    final doctors = _apply(snapshot.data ?? []);
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "${doctors.length} founds",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),
                              GestureDetector(
                                onTap: _showSort,
                                child: Row(
                                  spacing: 4,
                                  children: [
                                    Text(
                                      sortBy,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xff6B7280),
                                      ),
                                    ),
                                    Icon(
                                      Icons.swap_vert,
                                      size: 17,
                                      color: Color(0xff6B7280),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: doctors.isEmpty
                              ? Center(child: Text("No doctors found"))
                              : ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    4,
                                    20,
                                    20,
                                  ),
                                  itemCount: doctors.length,
                                  itemBuilder: (context, index) {
                                    final doctor = doctors[index];
                                    final isFav = favKeys.contains(
                                      FavoriteService.doctorKey(doctor.id),
                                    );
                                    return DoctorCard(
                                      doctor: doctor,
                                      isFav: isFav,
                                      onFavTap: () =>
                                          FavoriteService.toggleDoctor(
                                            doctor,
                                            isFav,
                                          ),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                DoctorDetails(doctor: doctor),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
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
