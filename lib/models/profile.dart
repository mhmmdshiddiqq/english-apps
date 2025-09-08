import 'package:cloud_firestore/cloud_firestore.dart';

class Profile {
  late final String? name;
  final String? email;
  final String? imageUrl;
  final String? phoneNumber;
  late final DateTime? joineedAt;

  Profile({
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.phoneNumber,
    required this.joineedAt,
  });

  static Future<Profile?> fromMap(Map<String, dynamic> data) async {
    return Profile(
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      joineedAt:
          data['joineedAt'] != null && data['joineedAt'] is Timestamp
              ? (data['joineedAt'] as Timestamp).toDate()
              : null,
    );
  }
}

class GoogleProfile {
  final String? name;
  final String? email;
  final String? imageUrl;
  final String? phoneNumber;
  final DateTime? createdAt;

  GoogleProfile({
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.phoneNumber,
    required this.createdAt,
  });

  static GoogleProfile fromMap(Map<String, dynamic> data) {
    return GoogleProfile(
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      createdAt: data['createdAt'] ?? DateTime.now(),
    );
  }
}
