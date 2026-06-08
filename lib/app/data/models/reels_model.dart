class ReelsModel {
  int? id;
  String? title;
  String? description;
  String? videoUrl;
  String? thumbnailUrl;
  String? category;
  String? status;
  String? salary;
  String? location;
  String? adminPhone;
  int? createdBy;
  List<int>? likedBy;
  List<int>? savedBy;

  // Variabel penampung angka hitungan murni interaksi
  int? likesCount;
  int? savesCount;

  // Info Admin Utama (Tabel Users)
  String? adminName;
  String? adminAvatar;
  String? adminEmail;

  // Profil Perusahaan Riil (Dari Tabel admin_profiles Laravel)
  String? companyName;
  String? companyLogo;
  String? companyWebsite;
  String? industryType;
  String? companyDescription;
  String? officeAddress;

  ReelsModel({
    this.id,
    this.title,
    this.description,
    this.videoUrl,
    this.thumbnailUrl,
    this.category,
    this.status,
    this.salary,
    this.location,
    this.adminPhone,
    this.createdBy,
    this.likedBy,
    this.savedBy,
    this.likesCount,
    this.savesCount,
    this.adminName,
    this.adminAvatar,
    this.adminEmail,
    this.companyName,
    this.companyLogo,
    this.companyWebsite,
    this.industryType,
    this.companyDescription,
    this.officeAddress,
  });

  ReelsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    
    // Sinkronisasi URL Video & Thumbnail agar fleksibel mendeteksi camelCase maupun snake_case
    videoUrl = json['video_url'] ?? json['videoUrl'];       
    thumbnailUrl = json['thumbnail_url'] ?? json['thumbnailUrl']; 
    
    category = json['category'];
    status = json['status'];
    salary = json['salary']?.toString(); 
    location = json['location'];
    adminPhone = json['admin_phone']?.toString() ?? json['adminPhone']?.toString(); 
    createdBy = json['created_by'] ?? json['createdBy'];
    
    // Memetakan data Akun Admin utama
    adminName = json['admin_name'] ?? json['admin']?['name'] ?? json['adminName'];
    adminAvatar = json['admin_avatar'] ?? json['admin']?['avatar_url'] ?? json['adminAvatar'];
    adminEmail = json['admin_email'] ?? json['admin']?['email'] ?? json['adminEmail'];
    
    // Memetakan data Profil Perusahaan riil dari API Laravel
    companyName = json['company_name'] ?? json['admin_profile']?['company_name'] ?? json['companyName'];
    companyLogo = json['company_logo'] ?? json['admin_profile']?['company_logo'] ?? json['companyLogo'];
    companyWebsite = json['company_website'] ?? json['admin_profile']?['company_website'] ?? json['companyWebsite'];
    industryType = json['industry_type'] ?? json['admin_profile']?['industry_type'] ?? json['industryType'];
    companyDescription = json['company_description'] ?? json['admin_profile']?['company_description'] ?? json['companyDescription'];
    officeAddress = json['office_address'] ?? json['admin_profile']?['office_address'] ?? json['officeAddress'];
    
    // Angka hitungan interaksi
    likesCount = json['likes_count'] ?? json['likesCount'] ?? 0;
    savesCount = json['saves_count'] ?? json['savesCount'] ?? 0;

    // Konversi array 'liked_by' secara aman dari database JSON Laravel
    if (json['liked_by'] != null || json['likedBy'] != null) {
      var rawLikedBy = json['liked_by'] ?? json['likedBy'];
      likedBy = rawLikedBy is List 
          ? rawLikedBy.map((x) => int.tryParse(x.toString()) ?? 0).where((x) => x != 0).toList()
          : [];
    } else {
      likedBy = [];
    }
    
    // Konversi array 'saved_by' secara aman dari database JSON Laravel
    if (json['saved_by'] != null || json['savedBy'] != null) {
      var rawSavedBy = json['saved_by'] ?? json['savedBy'];
      savedBy = rawSavedBy is List 
          ? rawSavedBy.map((x) => int.tryParse(x.toString()) ?? 0).where((x) => x != 0).toList()
          : [];
    } else {
      savedBy = [];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['video_url'] = videoUrl;
    data['thumbnail_url'] = thumbnailUrl;
    data['category'] = category;
    data['status'] = status;
    data['salary'] = salary;
    data['location'] = location;
    data['admin_phone'] = adminPhone;
    data['created_by'] = createdBy;
    data['likes_count'] = likesCount;
    data['saves_count'] = savesCount;
    data['liked_by'] = likedBy;
    data['saved_by'] = savedBy;
    
    if (adminName != null) data['admin_name'] = adminName;
    if (adminAvatar != null) data['admin_avatar'] = adminAvatar;
    if (adminEmail != null) data['admin_email'] = adminEmail;
    
    if (companyName != null) data['company_name'] = companyName;
    if (companyLogo != null) data['company_logo'] = companyLogo;
    if (companyWebsite != null) data['company_website'] = companyWebsite;
    if (industryType != null) data['industry_type'] = industryType;
    if (companyDescription != null) data['company_description'] = companyDescription;
    if (officeAddress != null) data['office_address'] = officeAddress;
    
    return data;
  }
}