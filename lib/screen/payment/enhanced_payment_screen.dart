import 'package:flutter/material.dart';
import 'package:pringstour/services/user_service.dart';

import 'package:pringstour/services/seat_service.dart';
import 'package:pringstour/services/payment_service.dart';
import 'package:pringstour/services/notification_service.dart';
import 'package:pringstour/screen/dashboard/dashboard_screen.dart';

class EnhancedPaymentScreen extends StatefulWidget {
  final int bookingId;
  final Map<String, dynamic> flightData;
  final List<String> selectedSeats;
  final double totalPrice;
  final int passengers;

  const EnhancedPaymentScreen({
    super.key,
    required this.bookingId,
    required this.flightData,
    required this.selectedSeats,
    required this.totalPrice,
    this.passengers = 1,
  });

  @override
  State<EnhancedPaymentScreen> createState() => _EnhancedPaymentScreenState();
}

class _EnhancedPaymentScreenState extends State<EnhancedPaymentScreen> {
  String _selectedPaymentMethod = 'Bank Transfer';
  bool _isProcessing = false;

  // Passenger credential controllers (for passengers 2, 3, ... N)
  late List<TextEditingController> _passengerNameControllers;
  late List<TextEditingController> _passengerIdControllers;

  @override
  void initState() {
    super.initState();
    final extraPassengers = widget.passengers > 1 ? widget.passengers - 1 : 0;
    _passengerNameControllers = List.generate(
      extraPassengers,
      (_) => TextEditingController(),
    );
    _passengerIdControllers = List.generate(
      extraPassengers,
      (_) => TextEditingController(),
    );
  }

  @override
  void dispose() {
    for (var c in _passengerNameControllers) {
      c.dispose();
    }
    for (var c in _passengerIdControllers) {
      c.dispose();
    }
    super.dispose();
  }

  final List<Map<String, dynamic>> _paymentMethods = [
    {'name': 'Bank Transfer', 'icon': Icons.account_balance},
    {'name': 'Credit Card', 'icon': Icons.credit_card},
    {'name': 'Debit Card', 'icon': Icons.payment},
    {'name': 'E-Wallet', 'icon': Icons.account_balance_wallet},
  ];

  // Airline-specific services
  Map<String, List<Map<String, dynamic>>> get _airlineServices => {
        'Garuda Indonesia': [
          {'icon': Icons.luggage, 'label': 'Bagasi 30kg', 'included': true},
          {
            'icon': Icons.restaurant,
            'label': 'Makanan & Minuman',
            'included': true
          },
          {
            'icon': Icons.tv,
            'label': 'In-flight Entertainment',
            'included': true
          },
          {'icon': Icons.usb, 'label': 'USB Charging Port', 'included': true},
          {'icon': Icons.wifi, 'label': 'WiFi (berbayar)', 'included': false},
        ],
        'Lion Air': [
          {'icon': Icons.luggage, 'label': 'Bagasi 20kg', 'included': true},
          {'icon': Icons.restaurant, 'label': 'Snack Ringan', 'included': true},
          {
            'icon': Icons.tv,
            'label': 'In-flight Entertainment',
            'included': false
          },
          {'icon': Icons.usb, 'label': 'USB Charging Port', 'included': false},
        ],
        'Citilink': [
          {'icon': Icons.luggage, 'label': 'Bagasi 20kg', 'included': true},
          {
            'icon': Icons.restaurant,
            'label': 'Makanan (berbayar)',
            'included': false
          },
          {
            'icon': Icons.event_seat,
            'label': 'Kursi standar',
            'included': true
          },
        ],
        'Batik Air': [
          {'icon': Icons.luggage, 'label': 'Bagasi 30kg', 'included': true},
          {
            'icon': Icons.restaurant,
            'label': 'Makanan & Minuman',
            'included': true
          },
          {
            'icon': Icons.tv,
            'label': 'In-flight Entertainment',
            'included': true
          },
          {'icon': Icons.usb, 'label': 'USB Charging Port', 'included': true},
        ],
        'AirAsia': [
          {'icon': Icons.luggage, 'label': 'Kabin 7kg saja', 'included': true},
          {
            'icon': Icons.restaurant,
            'label': 'Makanan (berbayar)',
            'included': false
          },
          {
            'icon': Icons.event_seat,
            'label': 'Kursi standar',
            'included': true
          },
        ],
        'Sriwijaya Air': [
          {'icon': Icons.luggage, 'label': 'Bagasi 20kg', 'included': true},
          {
            'icon': Icons.restaurant,
            'label': 'Snack & Minuman',
            'included': true
          },
          {
            'icon': Icons.event_seat,
            'label': 'Kursi standar',
            'included': true
          },
        ],
        'Super Air Jet': [
          {'icon': Icons.luggage, 'label': 'Bagasi 20kg', 'included': true},
          {'icon': Icons.restaurant, 'label': 'Snack Ringan', 'included': true},
          {
            'icon': Icons.event_seat,
            'label': 'Kursi standar',
            'included': true
          },
        ],
      };

  List<Map<String, dynamic>> _getServicesForAirline() {
    final airline = widget.flightData['airline'] ?? '';
    return _airlineServices[airline] ??
        [
          {
            'icon': Icons.luggage,
            'label': 'Bagasi (cek maskapai)',
            'included': true
          },
          {
            'icon': Icons.event_seat,
            'label': 'Kursi standar',
            'included': true
          },
        ];
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  Future<void> _processPayment() async {
    setState(() => _isProcessing = true);

    try {
      final userId = await UserService.getCurrentUserId();
      if (userId == null) throw Exception('User not logged in');

      // Step 1: Book the seats via API
      final seatResponse = await SeatService.bookSeats(
        flightId: widget.flightData['id'],
        seatNumbers: widget.selectedSeats,
        bookingId: widget.bookingId,
      );

      if (seatResponse['success'] != true) {
        throw Exception(seatResponse['message'] ?? 'Gagal booking kursi');
      }

      // Step 2: Create payment via API
      final paymentResponse = await PaymentService.createPayment(
        bookingId: widget.bookingId,
        amount: widget.totalPrice,
        paymentMethod: _selectedPaymentMethod,
        userId: userId,
      );

      if (paymentResponse['success'] != true) {
        throw Exception(paymentResponse['message'] ?? 'Pembayaran gagal');
      }

      // Step 3: Send notification
      try {
        await NotificationService.createNotification(
          userId: userId,
          title: 'Pembayaran Berhasil ✅',
          message:
              'Pembayaran sebesar Rp ${_formatPrice(widget.totalPrice)} untuk penerbangan ${widget.flightData['airline']} ${widget.flightData['flight_number']} (${widget.flightData['origin']} → ${widget.flightData['destination']}) telah berhasil. Kursi: ${widget.selectedSeats.join(', ')}',
        );
      } catch (_) {
        // Notification failure shouldn't block checkout
      }

      if (!mounted) return;

      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 32),
              SizedBox(width: 12),
              Expanded(
                child: Text('Pembayaran Berhasil!',
                    style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Penerbangan: ${widget.flightData['airline']} ${widget.flightData['flight_number']}',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                'Rute: ${widget.flightData['origin']} → ${widget.flightData['destination']}',
              ),
              const SizedBox(height: 4),
              Text('Kursi: ${widget.selectedSeats.join(', ')}'),
              const SizedBox(height: 4),
              Text(
                'Total: Rp ${_formatPrice(widget.totalPrice)}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFFE53935)),
              ),
              const SizedBox(height: 12),
              const Text(
                'E-ticket telah dikirim ke email Anda. Selamat terbang! ✈️',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  ctx,
                  MaterialPageRoute(
                      builder: (context) => const DashboardScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child:
                  const Text('Kembali', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE53935),
              Color(0xFFD32F2F),
              Color(0xFFC62828),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFlightSummary(),
                        const SizedBox(height: 20),
                        _buildAirlineServices(),
                        const SizedBox(height: 20),
                        _buildSeatsSummary(),
                        const SizedBox(height: 20),
                        _buildPassengerSection(),
                        const SizedBox(height: 20),
                        _buildPriceSummary(),
                        const SizedBox(height: 20),
                        _buildTermsConditions(),
                        const SizedBox(height: 24),
                        _buildPaymentMethods(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Checkout',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlightSummary() {
    final airline = widget.flightData['airline'] ?? '';
    final flightNumber = widget.flightData['flight_number'] ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Penerbangan Anda',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Disediakan oleh PringsTour.com',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const Divider(height: 20),
          Row(
            children: [
              const Icon(Icons.airlines, color: Color(0xFFE53935), size: 20),
              const SizedBox(width: 10),
              Text(
                '$airline $flightNumber',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5C6BC0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.flightData['origin'] ?? '',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    widget.flightData['departure_time']
                            ?.toString()
                            .substring(0, 5) ??
                        '',
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
              Column(
                children: [
                  const Icon(Icons.flight, color: Color(0xFFE53935), size: 28),
                  Container(
                    width: 80,
                    height: 1,
                    color: Colors.grey[300],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    widget.flightData['destination'] ?? '',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    widget.flightData['arrival_time']
                            ?.toString()
                            .substring(0, 5) ??
                        '-',
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                widget.flightData['departure_date'] ?? '',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAirlineServices() {
    final services = _getServicesForAirline();
    final airline = widget.flightData['airline'] ?? 'Maskapai';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5).withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star, size: 18, color: Color(0xFF7B1FA2)),
              const SizedBox(width: 8),
              Text(
                'Layanan $airline',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF7B1FA2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...services.map((svc) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      svc['icon'] as IconData,
                      size: 18,
                      color: (svc['included'] as bool)
                          ? Colors.green
                          : Colors.grey,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        svc['label'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          color: (svc['included'] as bool)
                              ? Colors.black87
                              : Colors.grey,
                          decoration: (svc['included'] as bool)
                              ? null
                              : TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                    Icon(
                      (svc['included'] as bool)
                          ? Icons.check_circle
                          : Icons.cancel,
                      size: 16,
                      color: (svc['included'] as bool)
                          ? Colors.green
                          : Colors.grey[400],
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildSeatsSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kursi Terpilih',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.selectedSeats.asMap().entries.map((entry) {
            final idx = entry.key;
            final seat = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE53935)),
              ),
              child: Column(
                children: [
                  Text(
                    seat,
                    style: const TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    'P${idx + 1}',
                    style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 11,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPassengerSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.people, color: Color(0xFFE53935), size: 20),
              const SizedBox(width: 8),
              Text(
                'Data Penumpang (${widget.passengers} orang)',
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Passenger 1 - uses account data
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:
                      const Icon(Icons.person, color: Colors.green, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Penumpang 1 (Anda)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Data diambil dari akun Anda',
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                if (widget.selectedSeats.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE53935).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Kursi ${widget.selectedSeats[0]}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFE53935),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Extra passengers
          if (widget.passengers > 1) ...[
            const SizedBox(height: 12),
            ...List.generate(widget.passengers - 1, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFE53935).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.person,
                              color: Color(0xFFE53935), size: 18),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Penumpang ${index + 2}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (widget.selectedSeats.length > index + 1) ...[
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE53935)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Kursi ${widget.selectedSeats[index + 1]}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFE53935),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _passengerNameControllers[index],
                      decoration: InputDecoration(
                        labelText: 'Nama Lengkap',
                        hintText: 'Masukkan nama lengkap',
                        prefixIcon: const Icon(Icons.badge_outlined,
                            color: Color(0xFFD32F2F), size: 20),
                        filled: true,
                        fillColor: Colors.grey[50],
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: Color(0xFFD32F2F), width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passengerIdControllers[index],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'No. KTP / Paspor',
                        hintText: 'Masukkan nomor identitas',
                        prefixIcon: const Icon(Icons.credit_card,
                            color: Color(0xFFD32F2F), size: 20),
                        filled: true,
                        fillColor: Colors.grey[50],
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: Color(0xFFD32F2F), width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceSummary() {
    final pricePerSeat = widget.totalPrice / widget.selectedSeats.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detail Harga',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${widget.flightData['airline'] ?? 'Maskapai'}',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              Text(
                widget.flightData['flight_number'] ?? '',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Harga per orang',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              Text(
                'Rp ${_formatPrice(pricePerSeat)}',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Jumlah penumpang',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              Text(
                '${widget.selectedSeats.length} orang',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Rp ${_formatPrice(widget.totalPrice)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE53935),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTermsConditions() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: Colors.amber),
              SizedBox(width: 6),
              Text(
                'Syarat & Ketentuan',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Dengan melakukan pembelian, Anda menyetujui syarat dan ketentuan PringsTour.com. Tiket tidak dapat di-refund setelah pembayaran dikonfirmasi.',
            style:
                TextStyle(fontSize: 12, color: Colors.grey[600], height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Metode Pembayaran',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._paymentMethods.map((method) {
          final isSelected = _selectedPaymentMethod == method['name'];
          return GestureDetector(
            onTap: () =>
                setState(() => _selectedPaymentMethod = method['name']),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFE53935).withValues(alpha: 0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isSelected ? const Color(0xFFE53935) : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    method['icon'],
                    color: isSelected ? const Color(0xFFE53935) : Colors.grey,
                    size: 22,
                  ),
                  const SizedBox(width: 14),
                  Text(
                    method['name'],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color:
                          isSelected ? const Color(0xFFE53935) : Colors.black,
                    ),
                  ),
                  const Spacer(),
                  if (isSelected)
                    const Icon(Icons.check_circle,
                        color: Color(0xFFE53935), size: 20),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total', style: TextStyle(color: Colors.grey)),
                Text(
                  'Rp ${_formatPrice(widget.totalPrice)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE53935),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Bayar Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
