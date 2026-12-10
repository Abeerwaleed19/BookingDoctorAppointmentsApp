class DoctorModel {
  final String id;
  final String name;
  final String specialty;
  final String hospitalName;
  final String hospitalId;
  final String about;
  final String workingTime;
  final String image;
  final int experience;
  final int patients;
  final int reviewsCount;
  final double rating;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospitalId,
    required this.hospitalName,
    this.about = '',
    this.workingTime = 'Sunday-Thursday, 09:00 AM-05:00 PM',
    this.image = '',
    this.experience = 0,
    this.patients = 0,
    this.reviewsCount = 0,
    this.rating = 0,
  });

  factory DoctorModel.fromMap(String id, Map<String, dynamic> map) {
    return DoctorModel(
      id: id,
      name: map['name'] ?? '',
      specialty: map['specialty'] ?? '',
      hospitalName: map['hospitalName'] ?? '',
      hospitalId: map['hospitalId'] ?? '',
      about: map['about'] ?? '',
      workingTime: map['workingTime'] ?? 'Sunday-Thursday, 09:00 AM-05:00 PM',
      image: map['image'] ?? '',
      experience: (map['experience'] ?? 0).toInt(),
      patients: (map['patients'] ?? 0).toInt(),
      reviewsCount: (map['reviewsCount'] ?? 0).toInt(),
      rating: (map['rating'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialty': specialty,
      'hospitalName': hospitalName,
      'hospitalId': hospitalId,
      'about': about,
      'workingTime': workingTime,
      'image': image,
      'experience': experience,
      'patients': patients,
      'reviewsCount': reviewsCount,
      'rating': rating,
    };
  }
}

