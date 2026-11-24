import 'package:equatable/equatable.dart';

class DoctorEntity extends Equatable {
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

  const DoctorEntity({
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
    required this.isFavorite,
    required this.bio,
  });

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
