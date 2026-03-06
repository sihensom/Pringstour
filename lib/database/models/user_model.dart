/// Model class untuk data User (akun pengguna)
class User {
  final int? id;
  final String namaLengkap;
  final String email;
  final String password;
  final String? noHandphone;
  final String? tanggalLahir;
  final String? jenisKelamin;
  final DateTime? createdAt;

  User({
    this.id,
    required this.namaLengkap,
    required this.email,
    required this.password,
    this.noHandphone,
    this.tanggalLahir,
    this.jenisKelamin,
    this.createdAt,
  });

  /// Convert User ke Map untuk database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_lengkap': namaLengkap,
      'email': email,
      'password': password,
      'no_handphone': noHandphone,
      'tanggal_lahir': tanggalLahir,
      'jenis_kelamin': jenisKelamin,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Create User dari Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      namaLengkap: map['nama_lengkap'],
      email: map['email'],
      password: map['password'],
      noHandphone: map['no_handphone'],
      tanggalLahir: map['tanggal_lahir'],
      jenisKelamin: map['jenis_kelamin'],
      createdAt:
          map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
    );
  }

  /// Copy with untuk update data
  User copyWith({
    int? id,
    String? namaLengkap,
    String? email,
    String? password,
    String? noHandphone,
    String? tanggalLahir,
    String? jenisKelamin,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      email: email ?? this.email,
      password: password ?? this.password,
      noHandphone: noHandphone ?? this.noHandphone,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
