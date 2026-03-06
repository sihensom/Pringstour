/// Model class untuk data Booking Penerbangan
class Booking {
  final int? id;
  final int? userId;
  final int? penumpangId;
  final String kotaAsal;
  final String kotaTujuan;
  final String tanggalPergi;
  final String? tanggalPulang;
  final String maskapai;
  final String jamBerangkat;
  final String jamTiba;
  final double harga;
  final int jumlahPenumpang;
  final String metodePembayaran;
  final String statusPembayaran; // pending, success, failed
  final DateTime? createdAt;

  Booking({
    this.id,
    this.userId,
    this.penumpangId,
    required this.kotaAsal,
    required this.kotaTujuan,
    required this.tanggalPergi,
    this.tanggalPulang,
    required this.maskapai,
    required this.jamBerangkat,
    required this.jamTiba,
    required this.harga,
    required this.jumlahPenumpang,
    required this.metodePembayaran,
    this.statusPembayaran = 'pending',
    this.createdAt,
  });

  /// Convert Booking ke Map untuk database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'penumpang_id': penumpangId,
      'kota_asal': kotaAsal,
      'kota_tujuan': kotaTujuan,
      'tanggal_pergi': tanggalPergi,
      'tanggal_pulang': tanggalPulang,
      'maskapai': maskapai,
      'jam_berangkat': jamBerangkat,
      'jam_tiba': jamTiba,
      'harga': harga,
      'jumlah_penumpang': jumlahPenumpang,
      'metode_pembayaran': metodePembayaran,
      'status_pembayaran': statusPembayaran,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Create Booking dari Map
  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'],
      userId: map['user_id'],
      penumpangId: map['penumpang_id'],
      kotaAsal: map['kota_asal'],
      kotaTujuan: map['kota_tujuan'],
      tanggalPergi: map['tanggal_pergi'],
      tanggalPulang: map['tanggal_pulang'],
      maskapai: map['maskapai'],
      jamBerangkat: map['jam_berangkat'],
      jamTiba: map['jam_tiba'],
      harga: map['harga'],
      jumlahPenumpang: map['jumlah_penumpang'],
      metodePembayaran: map['metode_pembayaran'],
      statusPembayaran: map['status_pembayaran'] ?? 'pending',
      createdAt:
          map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
    );
  }

  /// Copy with untuk update data
  Booking copyWith({
    int? id,
    int? userId,
    int? penumpangId,
    String? kotaAsal,
    String? kotaTujuan,
    String? tanggalPergi,
    String? tanggalPulang,
    String? maskapai,
    String? jamBerangkat,
    String? jamTiba,
    double? harga,
    int? jumlahPenumpang,
    String? metodePembayaran,
    String? statusPembayaran,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      penumpangId: penumpangId ?? this.penumpangId,
      kotaAsal: kotaAsal ?? this.kotaAsal,
      kotaTujuan: kotaTujuan ?? this.kotaTujuan,
      tanggalPergi: tanggalPergi ?? this.tanggalPergi,
      tanggalPulang: tanggalPulang ?? this.tanggalPulang,
      maskapai: maskapai ?? this.maskapai,
      jamBerangkat: jamBerangkat ?? this.jamBerangkat,
      jamTiba: jamTiba ?? this.jamTiba,
      harga: harga ?? this.harga,
      jumlahPenumpang: jumlahPenumpang ?? this.jumlahPenumpang,
      metodePembayaran: metodePembayaran ?? this.metodePembayaran,
      statusPembayaran: statusPembayaran ?? this.statusPembayaran,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Format harga ke Rupiah
  String get hargaFormatted => 'Rp ${harga.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      )}';
}
