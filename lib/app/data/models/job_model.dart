class JobModel {
  int? id; // Ini tetap ID Lowongan Kerja
  int? adminId; // VARIABEL FIX: Untuk menyimpan ID User/Admin asli dari Laravel (Bukan ID lowongan #15)
  String? title;
  String? description;
  String? location;
  String? salary;
  String? category;
  List<String>? imageUrls; 
  String? thumbnail;   
  String? adminPhone;  
  String? status;      

  // SINKRONISASI DATA
  String? adminName;
  String? adminEmail;
  String? companyName;
  String? companyLogo;
  String? companyWebsite;
  String? industryType;
  String? companyDescription;
  String? officeAddress;

  JobModel({
    this.id,
    this.adminId, 
    this.title,
    this.description,
    this.location,
    this.salary,
    this.category,
    this.imageUrls,
    this.thumbnail,
    this.adminPhone,
    this.status,
    this.adminName,
    this.adminEmail,
    this.companyName,
    this.companyLogo,
    this.companyWebsite,
    this.industryType,
    this.companyDescription,
    this.officeAddress,
  });

  JobModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] is String ? int.tryParse(json['id'].toString()) : json['id'];
    title = json['title']?.toString();
    description = json['description']?.toString();
    location = json['location']?.toString();
    salary = json['salary']?.toString();
    category = json['category']?.toString();
    thumbnail = json['thumbnail']?.toString(); 
    adminPhone = json['admin_phone']?.toString();
    status = json['status']?.toString();

    // ✨ 1. AMBIL ID USER ASLI DARI OBJEK USER LARAVEL (Supaya muncul #1, bukan #15)
    if (json['user'] != null) {
      adminId = json['user']['id'] is String 
          ? int.tryParse(json['user']['id'].toString()) 
          : json['user']['id'];
      
      adminName = json['user']['name']?.toString() ?? 'Nama Tidak Diketahui';
      adminEmail = json['user']['email']?.toString() ?? 'Email Tidak Tersedia';
      
      // Ambil objek profil di dalam user
      var adminProfile = json['user']['admin_profile'];
      if (adminProfile != null) {
        companyName = adminProfile['company_name']?.toString() ?? 'Perusahaan Tidak Terdaftar';
        
        // ✨ 2. SINKRONISASI BASE URL GAMBAR LOGO PERUSAHAAN (SOLUSI UTAMA)
        String rawLogo = adminProfile['company_logo']?.toString() ?? '';
        if (rawLogo.isNotEmpty) {
          if (rawLogo.startsWith('http')) {
            companyLogo = rawLogo;
          } else {
            // 💡 JIKA MEMAKAI EMULATOR ANDROID BAWAAN: Ganti domain menjadi http://10.0.2.2:8000
            // 💡 JIKA MEMAKAI HP REAL / CHROME: Gunakan http://jobza_app.test atau http://localhost:8000
            // Sesuaikan domain di bawah ini dengan base URL API Laravel yang kamu pakai di project Flutter-mu:
            String baseUrl = "http://jobza_app.test"; 
            
            // Bersihkan slash ganda jika di awal path ada slash
            if (rawLogo.startsWith('/')) {
              companyLogo = "$baseUrl$rawLogo";
            } else {
              companyLogo = "$baseUrl/$rawLogo";
            }
          }
        } else {
          companyLogo = '';
        }
        
        companyWebsite = adminProfile['company_website']?.toString() ?? '-';
        industryType = adminProfile['industry_type']?.toString() ?? '-';
        companyDescription = adminProfile['company_description']?.toString() ?? '-';
        officeAddress = adminProfile['office_address']?.toString() ?? json['location']?.toString() ?? 'Alamat Tidak Tersedia';
      }
    } else {
      adminName = 'Nama Tidak Diketahui';
      adminEmail = 'Email Tidak Tersedia';
      companyName = 'Perusahaan Tidak Terdaftar';
      companyLogo = '';
      companyWebsite = '-';
      industryType = '-';
      companyDescription = '-';
      officeAddress = json['location']?.toString() ?? 'Alamat Tidak Tersedia';
    }

    // PARSING ARRAY GAMBAR MULTIPLE
    if (json['image_url'] != null) {
      if (json['image_url'] is List) {
        imageUrls = List<String>.from(json['image_url'].map((item) => item.toString()));
      } else {
        imageUrls = [json['image_url'].toString()];
      }
    } else {
      imageUrls = [];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['admin_id'] = adminId;
    data['title'] = title;
    data['description'] = description;
    data['location'] = location;
    data['salary'] = salary;
    data['category'] = category;
    data['image_url'] = imageUrls; 
    data['thumbnail'] = thumbnail;
    data['admin_phone'] = adminPhone;
    data['status'] = status;
    
    if (adminName != null) data['admin_name'] = adminName;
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