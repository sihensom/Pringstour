/// Model class untuk data Penumpang
class Penumpang {
  final int? id;
  final int? userId;
  final String namaLengkap;
  final String nik;
  final String jenisKelamin;
  final int usia;
  final DateTime? createdAt;

  Penumpang({
    this.id,
    this.userId,
    required this.namaLengkap,
    required this.nik,
    required this.jenisKelamin,
    required this.usia,
    this.createdAt,
  });

  /// Convert Penumpang ke Map untuk database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'nama_lengkap': namaLengkap,
      'nik': nik,
      'jenis_kelamin': jenisKelamin,
      'usia': usia,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Create Penumpang dari Map
  factory Penumpang.fromMap(Map<String, dynamic> map) {
    return Penumpang(
      id: map['id'],
      userId: map['user_id'],
      namaLengkap: map['nama_lengkap'],
      nik: map['nik'],
      jenisKelamin: map['jenis_kelamin'],
      usia: map['usia'],
      createdAt:
          map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
    );
  }

  /// Copy with untuk update data
  Penumpang copyWith({
    int? id,
    int? userId,
    String? namaLengkap,
    String? nik,
    String? jenisKelamin,
    int? usia,
    DateTime? createdAt,
  }) {
    return Penumpang(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      nik: nik ?? this.nik,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      usia: usia ?? this.usia,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
