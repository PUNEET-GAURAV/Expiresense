class UserProfile {
  final String name;
  final String id;
  final String? profilePicturePath;
  final bool isLoggedIn;

  UserProfile({
    required this.name,
    required this.id,
    this.profilePicturePath,
    this.isLoggedIn = false,
  });

  Map<String, String?> toMap() {
    return {
      'name': name,
      'id': id,
      'profilePicturePath': profilePicturePath,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? '',
      id: map['id'] ?? '',
      profilePicturePath: map['profilePicturePath'],
      isLoggedIn: true,
    );
  }
}
