import 'package:equatable/equatable.dart';

class DoctorModel extends Equatable {
  final String id;
  final String name;
  final String specialty;
  final String location;
  final String distance;
  final double rating;
  final double price;
  final String formattedPrice;
  final String dateAdded;
  final String avatarUrl;
  final bool isFavorite;
  final String bio;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.location,
    required this.distance,
    required this.rating,
    required this.price,
    required this.formattedPrice,
    required this.dateAdded,
    required this.avatarUrl,
    this.isFavorite = false,
    required this.bio,
  });

  DoctorModel copyWith({
    String? id,
    String? name,
    String? specialty,
    String? location,
    String? distance,
    double? rating,
    double? price,
    String? formattedPrice,
    String? dateAdded,
    String? avatarUrl,
    bool? isFavorite,
    String? bio,
  }) {
    return DoctorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      location: location ?? this.location,
      distance: distance ?? this.distance,
      rating: rating ?? this.rating,
      price: price ?? this.price,
      formattedPrice: formattedPrice ?? this.formattedPrice,
      dateAdded: dateAdded ?? this.dateAdded,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      bio: bio ?? this.bio,
    );
  }

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id'] as String? ?? 'doctor-${DateTime.now().millisecondsSinceEpoch}',
      name: json['name'] as String? ?? 'Dr. Specialist',
      specialty: json['specialty'] as String? ?? 'General Practitioner',
      location: json['location'] as String? ?? 'Clinic, City',
      distance: json['distance'] as String? ?? 'Near you',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      price: (json['price'] as num?)?.toDouble() ?? 100.0,
      formattedPrice: json['formattedPrice'] as String? ?? '\$100.00',
      dateAdded: json['dateAdded'] as String? ?? '2023-10-01',
      avatarUrl: json['avatarUrl'] as String? ?? 'assets/images/01f436c613286c966367ab1f69530875d55c8d0e.jpg',
      isFavorite: json['isFavorite'] as bool? ?? false,
      bio: json['bio'] as String? ?? 'Experienced specialist providing high quality patient care.',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'location': location,
      'distance': distance,
      'rating': rating,
      'price': price,
      'formattedPrice': formattedPrice,
      'dateAdded': dateAdded,
      'avatarUrl': avatarUrl,
      'isFavorite': isFavorite,
      'bio': bio,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        specialty,
        location,
        distance,
        rating,
        price,
        formattedPrice,
        dateAdded,
        avatarUrl,
        isFavorite,
        bio,
      ];
}
