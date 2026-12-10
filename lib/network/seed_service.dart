// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/foundation.dart';
//
// class SeedService {
//   static Future<void> seedIfEmpty() async {
//     try {
//       final db = FirebaseFirestore.instance;
//       final batch = db.batch();
//       final existingSnap = await db.collection('doctors').get();
//       final existingIds = existingSnap.docs.map((d) => d.id).toSet();
//       final hospitals = <String, Map<String, dynamic>>{
//         'kasr_alainy': {
//           'name': 'Kasr Al Ainy Hospital',
//           'address': 'Kasr Al Ainy Street, Cairo, Egypt',
//           'type': 'Hospital',
//           'rating': 4.6,
//           'reviewsCount': 940,
//           'lat': 30.03028,
//           'lng': 31.22944,
//           'image': 'assets/images/KasrAlAinyHospital.png',
//         },
//         'ain_shams': {
//           'name': 'Ain Shams University Hospitals',
//           'address': 'Abbassia, Cairo, Egypt',
//           'type': 'Hospital',
//           'rating': 4.5,
//           'reviewsCount': 780,
//           'lat': 30.065008,
//           'lng': 31.27171,
//           'image': 'assets/images/Ain Shams University Hospitals.png',
//         },
//         'dar_alfouad': {
//           'name': 'Dar Al Fouad Hospital',
//           'address': '26th of July Corridor, 6th of October City, Giza, Egypt',
//           'type': 'Hospital',
//           'rating': 4.8,
//           'reviewsCount': 612,
//           'lat': 29.99764,
//           'lng': 30.967297,
//           'image': 'assets/images/DarAlFouadHospital.png',
//         },
//         'cleopatra': {
//           'name': 'Cleopatra Hospital',
//           'address':
//               '39 Cleopatra St, Salah El Din Sq, Heliopolis, Cairo, Egypt',
//           'type': 'Hospital',
//           'rating': 4.5,
//           'reviewsCount': 520,
//           'lat': 30.0905,
//           'lng': 31.3235,
//           'image': 'assets/images/cleopatra_hospital.png',
//         },
//
//         'as_salam': {
//           'name': 'As-Salam International Hospital',
//           'address': 'Corniche El Nile, Maadi, Cairo, Egypt',
//           'type': 'Hospital',
//           'rating': 4.4,
//           'reviewsCount': 430,
//           'lat': 29.9625,
//           'lng': 31.2330,
//           'image': 'assets/images/as_salam.png',
//         },
//       };
//       hospitals.forEach((id, data) {
//         batch.set(
//           db.collection('hospitals').doc(id),
//           data,
//           SetOptions(merge: true),
//         );
//       });
//       final doctors = <String, Map<String, dynamic>>{
//         'ahmed_mohamed': {
//           'name': 'Dr. Ahmed Mohamed',
//           'specialty': 'Dentist',
//           'hospitalName': 'Dar Al Fouad Hospital',
//           'about':
//               'Dr. Ahmed Mohamed specializes in general and cosmetic dentistry.',
//           'experience': 8,
//           'patients': 1500,
//           'rating': 4.8,
//           'reviewsCount': 120,
//           'image': 'assets/images/ahmed.png',
//         },
//         'mariam_ali': {
//           'name': 'Dr. Mariam Ali',
//           'specialty': 'Cardiologist',
//           'hospitalName': 'Cleopatra Hospital',
//           'about':
//               'Dr. Mariam Ali specializes in heart diseases and cardiovascular care.',
//           'experience': 10,
//           'patients': 2200,
//           'rating': 4.9,
//           'reviewsCount': 185,
//           'image': 'assets/images/mariam.png',
//         },
//         'omar_hassan': {
//           'name': 'Dr. Omar Hassan',
//           'specialty': 'Pulmonologist',
//           'hospitalName': 'Ain Shams University Hospitals',
//           'about':
//               'Dr. Omar Hassan specializes in asthma and respiratory diseases.',
//           'experience': 9,
//           'patients': 1800,
//           'rating': 4.7,
//           'reviewsCount': 145,
//           'image': 'assets/images/omar.png',
//         },
//         'nour_ahmed': {
//           'name': 'Dr. Nour Ahmed',
//           'specialty': 'General',
//           'hospitalName': 'Kasr Al Ainy Hospital',
//           'about':
//               'Dr. Nour Ahmed provides general medical consultations and primary healthcare.',
//           'experience': 7,
//           'patients': 1600,
//           'rating': 4.8,
//           'reviewsCount': 110,
//           'image': 'assets/images/nour.png',
//         },
//         'mohamed_samir': {
//           'name': 'Dr. Mohamed Samir',
//           'specialty': 'Neurologist',
//           'hospitalName': 'As-Salam International Hospital',
//           'about':
//               'Dr. Mohamed Samir specializes in neurological disorders and nervous system care.',
//           'experience': 12,
//           'patients': 2400,
//           'rating': 4.9,
//           'reviewsCount': 210,
//           'image': 'assets/images/mohamed.png',
//         },
//         'salma_khaled': {
//           'name': 'Dr. Salma Khaled',
//           'specialty': 'Gastroenterologist',
//           'hospitalName': 'Kasr Al Ainy Hospital',
//           'about': 'Dr. Salma Khaled specializes in digestive system diseases.',
//           'experience': 8,
//           'patients': 1900,
//           'rating': 4.7,
//           'reviewsCount': 135,
//           'image': 'assets/images/salma.png',
//         },
//         'youssef_adel': {
//           'name': 'Dr. Youssef Adel',
//           'specialty': 'Ophthalmologist',
//           'hospitalName': 'Kasr Al Ainy Hospital',
//           'about':
//               'Dr. Youssef Adel specializes in eye diseases and vision correction.',
//           'experience': 11,
//           'patients': 2000,
//           'rating': 4.8,
//           'reviewsCount': 160,
//           'image': 'assets/images/yousef.png',
//         },
//         'farida_mahmoud': {
//           'name': 'Dr. Farida Mahmoud',
//           'specialty': 'Dermatologist',
//           'hospitalName': 'Ain Shams University Hospitals',
//           'about':
//               'Dr. Farida Mahmoud specializes in skin, hair and nail conditions.',
//           'experience': 6,
//           'patients': 1300,
//           'rating': 4.9,
//           'reviewsCount': 95,
//           'image': 'assets/images/farida.png',
//         },
//       };
//       final hospitalIdByName = {
//         for (final entry in hospitals.entries)
//           entry.value['name'] as String: entry.key,
//       };
//       doctors.forEach((id, data) {
//         final ref = db.collection('doctors').doc(id);
//
//         final full = <String, dynamic>{
//           'workingTime': 'Sunday-Thursday, 09:00 AM-05:00 PM',
//           ...data,
//         };
//
//         // Get hospitalId using the doctor's hospitalName
//         final hospitalName = data['hospitalName'] as String;
//         final hospitalId = hospitalIdByName[hospitalName];
//
//         if (hospitalId == null) {
//           throw StateError('Hospital not found: $hospitalName');
//         }
//
//         full['hospitalId'] = hospitalId;
//
//         if (existingIds.contains(id)) {
//           full.remove('rating');
//           full.remove('reviewsCount');
//
//           batch.set(ref, full, SetOptions(merge: true));
//         } else {
//           batch.set(ref, full);
//         }
//       });
//
//       await batch.commit();
//       debugPrint('================================');
//       debugPrint('SEED SUCCESS!');
//       debugPrint('Hospitals: ${hospitals.length}');
//       debugPrint('Doctors: ${doctors.length}');
//       debugPrint('================================');
//     } catch (e) {
//       debugPrint('SEED ERROR: $e');
//     }
//   }
// }
