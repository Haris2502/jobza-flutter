class ProfileModel {
  final int? id;
  final int? userId;
  final String? name;
  final String? email;
  final String? avatar;
  final String? phoneNumber;
  final String? bio;
  final String? resumeUrl;
  final String? education;

  String? get resume => resumeUrl;

  ProfileModel({
    this.id,
    this.userId,
    this.name,
    this.email,
    this.avatar,
    this.phoneNumber,
    this.bio,
    this.resumeUrl,
    this.education,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    // Ambil data spesifik dari key 'user_profile' milik Laravel response
    final profileData = json['user_profile'] as Map<String, dynamic>?;

    return ProfileModel(
      id: json['id'] as int?,
      userId: profileData?['user_id'] as int?,
      name: json['name'] as String? ?? 'Pencari Kerja',
      email: json['email'] as String?,
      avatar: profileData?['avatar'] as String? ?? '',
      phoneNumber: profileData?['phone_number'] as String? ?? '-',
      bio: profileData?['bio'] as String? ?? 'Belum ada bio singkat.',
      resumeUrl: profileData?['resume_url'] as String? ?? '',
      education: profileData?['education'] as String? ?? '-',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone_number': phoneNumber,
      'bio': bio,
      'education': education,
    };
  }
}