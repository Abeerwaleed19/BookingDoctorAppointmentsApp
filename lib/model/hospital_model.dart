class HospitalModel {
  final String id;
  final String name;
  final String address;
  final String type;
  final String image;
  final double rating;
  final int reviewsCount;
  final double lat;
  final double lng;

  const HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    this.type = 'Hospital',
    this.image = '',
    this.rating = 0,
    this.reviewsCount = 0,
    required this.lat,
    required this.lng,
  });

  factory HospitalModel.fromMap(String id, Map<String, dynamic> map) {
    return HospitalModel(
      id: id,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      type: map['type'] ?? 'Hospital',
      image: map['image'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      reviewsCount: (map['reviewsCount'] ?? 0).toInt(),
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'type': type,
      'image': image,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'lat': lat,
      'lng': lng,
    };
  }
}
