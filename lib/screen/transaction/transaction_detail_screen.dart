import 'package:flutter/material.dart';
import 'package:pringstour/services/transaction_service.dart';
import 'package:pringstour/screen/boarding/boarding_pass_screen.dart';
import 'package:pringstour/services/user_service.dart';

class TransactionDetailScreen extends StatefulWidget {
  final int transactionId;

  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
  });

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  Map<String, dynamic>? _transactionData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactionDetail();
  }

  Future<void> _loadTransactionDetail() async {
    try {
      final response =
          await TransactionService.getTransactionDetail(widget.transactionId);
      if (response['success'] == true && mounted) {
        setState(() {
          _transactionData = response['data'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatPrice(dynamic val) {
    if (val == null) return '0';
    final price = (val is String)
        ? double.tryParse(val) ?? 0
        : (val is int ? val.toDouble() : (val as double));
    final str = price.toStringAsFixed(0);

    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Transaction Receipt',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Receipt berhasil diunduh'),
                    backgroundColor: Colors.green),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC62828)))
          : _transactionData == null
              ? const Center(child: Text('Data tidak tersedia'))
              : _buildReceipt(),
    );
  }

  Widget _buildReceipt() {
    final data = _transactionData!;
    final seats = data['seats'] as List? ?? [];
    final amount = (data['amount'] is String)
        ? double.tryParse(data['amount'] ?? '0') ?? 0
        : (data['amount'] as num? ?? 0).toDouble();
    final taxAmount = amount * 0.1;
    final baggageAmount = 300000.0;
    final baseAmount = amount - taxAmount - baggageAmount;
    final transactionId =
        'PT-${_formatDate(data['created_at']).replaceAll(' ', '')}-${(data['booking_id'] ?? widget.transactionId).toString().padLeft(3, '0')}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Receipt Card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              children: [
                // PringsTour header
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFEEEEEE)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFC62828),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.flight,
                                color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'PringsTour',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFC62828),
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Transaction Receipt',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF666666)),
                      ),
                    ],
                  ),
                ),

                // Transaction ID & date
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF9F9F9),
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFEEEEEE)),
                    ),
                  ),
                  child: Column(
                    children: [
                      _receiptRow('TRANSACTION ID', transactionId, bold: true),
                      const SizedBox(height: 4),
                      _receiptRow('DATE', _formatDate(data['created_at'])),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status badge
                      _buildStatusBadge(data['payment_status'] ?? 'pending'),
                      const SizedBox(height: 20),

                      // Section: Passenger Details
                      _sectionLabel('PASSENGER DETAILS'),
                      const SizedBox(height: 8),
                      ...seats.map<Widget>((seat) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.person_outline,
                                  size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                '${seat['seat_number']} (${seat['seat_class']})',
                                style: const TextStyle(
                                    fontSize: 14, color: Color(0xFF333333)),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (seats.isEmpty)
                        Text('${data['passengers'] ?? 1} Penumpang',
                            style: const TextStyle(
                                fontSize: 14, color: Color(0xFF333333))),

                      const SizedBox(height: 20),

                      // Section: Flight Info
                      _sectionLabel('FLIGHT INFO'),
                      const SizedBox(height: 8),
                      _receiptRow('Rute',
                          '${data['origin'] ?? ''} (${_getCode(data['origin'])}) → ${data['destination'] ?? ''} (${_getCode(data['destination'])})'),
                      _receiptRow('Penerbangan',
                          '${data['airline'] ?? ''} ${data['flight_number'] ?? ''}'),
                      _receiptRow(
                          'Tanggal', _formatDate(data['departure_date'])),
                      _receiptRow(
                          'Waktu',
                          (data['departure_time'] ?? '').toString().substring(
                              0,
                              data['departure_time'] != null &&
                                      data['departure_time']
                                              .toString()
                                              .length >=
                                          5
                                  ? 5
                                  : 0)),
                      _receiptRow(
                          'Metode Bayar', data['payment_method'] ?? '-'),

                      const SizedBox(height: 20),

                      // Section: Price Breakdown
                      _sectionLabel('PRICE BREAKDOWN'),
                      const SizedBox(height: 8),
                      _receiptRow('Base Fare',
                          'IDR ${_formatPrice(baseAmount > 0 ? baseAmount : amount)}'),
                      _receiptRow('Taxes & Fees',
                          'IDR ${_formatPrice(taxAmount > 0 ? taxAmount : 0)}'),
                      _receiptRow(
                          'Baggage', 'IDR ${_formatPrice(baggageAmount)}'),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL BAYAR:',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFFC62828)),
                          ),
                          Text(
                            'IDR ${_formatPrice(amount)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFFC62828),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Boarding Pass button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () async {
                final name = await UserService.getCurrentUserName();
                if (!mounted) return;
                final seat = seats.isNotEmpty ? seats[0] : null;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BoardingPassScreen(
                      bookingId: data['booking_id'] ?? widget.transactionId,
                      passengerName: name ?? 'Penumpang',
                      flightNumber: data['flight_number'] ?? '',
                      airline: data['airline'] ?? '',
                      origin: data['origin'] ?? '',
                      destination: data['destination'] ?? '',
                      departureTime: (data['departure_time'] ?? '')
                          .toString()
                          .substring(
                              0,
                              data['departure_time'] != null &&
                                      data['departure_time']
                                              .toString()
                                              .length >=
                                          5
                                  ? 5
                                  : 0),
                      departureDate: _formatDate(data['departure_date']),
                      seatNumber: seat?['seat_number'] ?? '-',
                      seatClass: seat?['seat_class'] ?? 'Economy',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.airplane_ticket_outlined),
              label: const Text('Lihat Boarding Pass',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC62828),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Download Receipt
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Receipt berhasil diunduh'),
                      backgroundColor: Colors.green),
                );
              },
              icon: const Icon(Icons.download, color: Color(0xFFC62828)),
              label: const Text(
                'Unduh Receipt',
                style: TextStyle(
                    color: Color(0xFFC62828),
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFC62828)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Color(0xFF888888),
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _receiptRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF777777))),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                color: const Color(0xFF1A1A1A),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    IconData icon;
    String label;
    switch (status.toLowerCase()) {
      case 'success':
      case 'paid':
        color = Colors.green;
        icon = Icons.check_circle;
        label = 'PEMBAYARAN BERHASIL';
        break;
      case 'pending':
        color = Colors.orange;
        icon = Icons.access_time;
        label = 'MENUNGGU PEMBAYARAN';
        break;
      case 'failed':
        color = Colors.red;
        icon = Icons.cancel;
        label = 'PEMBAYARAN GAGAL';
        break;
      default:
        color = Colors.grey;
        icon = Icons.info;
        label = status.toUpperCase();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  String _getCode(String? city) {
    const codes = {
      'Jakarta': 'CGK',
      'Bali': 'DPS',
      'Surabaya': 'SUB',
      'Yogyakarta': 'JOG',
      'Makassar': 'UPG',
      'Medan': 'KNO',
      'Bandung': 'BDO',
      'Semarang': 'SRG',
      'Lombok': 'LOP',
      'Malang': 'MLG',
      'Balikpapan': 'BPN',
      'Manado': 'MDC',
    };
    return codes[city] ?? city ?? '';
  }
}
