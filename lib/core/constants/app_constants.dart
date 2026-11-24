class AppConstants {
  static const String appTitle = 'Doctor Appointment';
  
  // Endpoints REST API de la server
  static const String feedUrl = 'https://test-api-jlbn.onrender.com/lab2026/v2/feed';
  static const String detailsUrl = 'https://test-api-jlbn.onrender.com/lab2026/v2/feed/details';
  static const String jsonAssetPath = 'assets/data/items.json';

  static const List<String> categories = [
    'Toate',
    'General Practitioner',
    'Dental Specialist',
    'Child Specialist',
    'Cardiologist',
    'Dermatologist',
    'Neurologist',
    'Orthopedic',
  ];

  static const Map<String, String> sortOptions = {
    'name_asc': 'Nume (A-Z)',
    'name_desc': 'Nume (Z-A)',
    'rating_desc': 'Rating (Cel mai mare)',
    'rating_asc': 'Rating (Cel mai mic)',
    'price_asc': 'Preț (Crescător)',
    'price_desc': 'Preț (Descrescător)',
  };
}
