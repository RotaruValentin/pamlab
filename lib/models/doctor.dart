class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String location;
  final String distance;
  final String price;
  final String assetPath;
  final double rating;
  final String bio;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.location,
    required this.distance,
    required this.price,
    required this.assetPath,
    required this.rating,
    required this.bio,
  });
}

final List<Doctor> sampleDoctors = [
  const Doctor(
    id: '1',
    name: 'Dr.Upul',
    specialty: 'Denteeth',
    location: 'Central Clinic, City',
    distance: '300M from you',
    price: '\$120.00',
    assetPath: 'assets/images/0d01f62d10f29d24592d4ac42bca6bdcccc3767a.jpg',
    rating: 4.9,
    bio: 'Worem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per inceptos himenaeos. Curabitur tempus urna at turpis condimentum lobortis. Ut diam quam, semper iaculis condimentum ac, vestibulum eu nisl.',
  ),
  const Doctor(
    id: '2',
    name: 'Dr. Emmly Lestiryno',
    specialty: 'General Practitioner',
    location: '3167 Durgan Shores',
    distance: '500M from you',
    price: '\$95.00',
    assetPath: 'assets/images/01f436c613286c966367ab1f69530875d55c8d0e.jpg',
    rating: 4.8,
    bio: 'Experienced general practitioner dedicated to holistic health and wellness, offering preventive care and medical treatment.',
  ),
  const Doctor(
    id: '3',
    name: 'Dr. Sonja Littel',
    specialty: 'Dental Specialist',
    location: '950 Sigrid Port',
    distance: '753M from you',
    price: '\$110.00',
    assetPath: 'assets/images/fabdb328af3c6b7a42a4d5d9073e19cfcca55f35.jpg',
    rating: 4.7,
    bio: 'Specialist in dental surgery and oral hygiene with over 10 years of experience in restorative procedures.',
  ),
  const Doctor(
    id: '4',
    name: 'Dr. Richar Kandowen',
    specialty: 'Child Specialist',
    location: 'Pediatric Care Center',
    distance: '1.2KM from you',
    price: '\$130.00',
    assetPath: 'assets/images/b2c4a43f717774019abce168bbc9c64bd993fc03.jpg',
    rating: 4.9,
    bio: 'Passionate pediatrician with specialized training in child health, developmental care, and early interventions.',
  ),
];

const String userAvatarAsset = 'assets/images/89fe31c79df8fb6bbfd99db1cb18960fb1e8e0e1.jpg';
