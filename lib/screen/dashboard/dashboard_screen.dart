import 'package:flutter/material.dart';
import 'package:pringstour/screen/notifikasi/notifikasi.dart';
import 'package:pringstour/screen/login/loginscreen.dart';
import 'package:pringstour/screen/seat/seat_selection_screen.dart';
import 'package:pringstour/screen/payment/enhanced_payment_screen.dart';
import 'package:pringstour/services/user_service.dart';
import 'package:pringstour/services/flight_service.dart';
import 'package:pringstour/services/booking_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _passengerController =
      TextEditingController(text: '1');

  String? _userName;

  // Daftar kota yang tersedia
  final List<Map<String, String>> _cities = [
    {'name': 'Jakarta', 'code': 'CGK'},
    {'name': 'Bali', 'code': 'DPS'},
    {'name': 'Surabaya', 'code': 'SUB'},
    {'name': 'Yogyakarta', 'code': 'JOG'},
    {'name': 'Makassar', 'code': 'UPG'},
    {'name': 'Medan', 'code': 'KNO'},
    {'name': 'Bandung', 'code': 'BDO'},
    {'name': 'Semarang', 'code': 'SRG'},
    {'name': 'Lombok', 'code': 'LOP'},
    {'name': 'Malang', 'code': 'MLG'},
    {'name': 'Balikpapan', 'code': 'BPN'},
    {'name': 'Manado', 'code': 'MDC'},
    {'name': 'Palembang', 'code': 'PLM'},
    {'name': 'Padang', 'code': 'PDG'},
  ];

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final name = await UserService.getCurrentUserName();
    setState(() => _userName = name);
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _dateController.dispose();
    _passengerController.dispose();
    super.dispose();
  }

  void _showCityPicker(TextEditingController controller, String title) {
    String searchQuery = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredCities = _cities.where((city) {
              final query = searchQuery.toLowerCase();
              return city['name']!.toLowerCase().contains(query) ||
                  city['code']!.toLowerCase().contains(query);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.6,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      onChanged: (value) {
                        setModalState(() => searchQuery = value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari kota...',
                        prefixIcon:
                            const Icon(Icons.search, color: Color(0xFFD32F2F)),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredCities.length,
                      itemBuilder: (context, index) {
                        final city = filteredCities[index];
                        return ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE53935)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                              child: Icon(Icons.flight,
                                  color: Color(0xFFE53935), size: 20),
                            ),
                          ),
                          title: Text(
                            city['name']!,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            city['code']!,
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 12),
                          ),
                          onTap: () {
                            controller.text = city['name']!;
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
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
              // Modern Header with Logo
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.15),
                      Colors.white.withValues(alpha: 0.05),
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // App Logo
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(8),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/image/logo.jpeg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, ${_userName ?? 'Traveler'}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Mau terbang ke mana hari ini?',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.9),
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const NotificationPage(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert,
                                color: Colors.white, size: 24),
                            onSelected: (value) async {
                              if (value == 'logout') {
                                final navigator = Navigator.of(context);
                                await UserService.logout();
                                navigator.pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => const LoginScreen(),
                                  ),
                                );
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'logout',
                                child: Row(
                                  children: [
                                    Icon(Icons.logout, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Logout'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Search Card
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cari Penerbangan',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // From Field
                        _buildSearchField(
                          controller: _fromController,
                          label: 'Dari',
                          hint: 'Pilih kota asal',
                          icon: Icons.flight_takeoff,
                          readOnly: true,
                          onTap: () => _showCityPicker(
                              _fromController, 'Pilih Kota Asal'),
                        ),
                        const SizedBox(height: 16),

                        // Swap Button
                        Center(
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF5C6BC0)
                                  .withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.swap_vert,
                                  color: Color(0xFF5C6BC0)),
                              onPressed: () {
                                final temp = _fromController.text;
                                _fromController.text = _toController.text;
                                _toController.text = temp;
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // To Field
                        _buildSearchField(
                          controller: _toController,
                          label: 'Ke',
                          hint: 'Pilih kota tujuan',
                          icon: Icons.flight_land,
                          readOnly: true,
                          onTap: () => _showCityPicker(
                              _toController, 'Pilih Kota Tujuan'),
                        ),
                        const SizedBox(height: 20),

                        // Date and Passengers Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildSearchField(
                                controller: _dateController,
                                label: 'Tanggal',
                                hint: 'Pilih tanggal',
                                icon: Icons.calendar_today,
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now()
                                        .add(const Duration(days: 365)),
                                  );
                                  if (date != null) {
                                    _dateController.text =
                                        '${date.day}/${date.month}/${date.year}';
                                  }
                                },
                                readOnly: true,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildSearchField(
                                controller: _passengerController,
                                label: 'Penumpang',
                                hint: '1',
                                icon: Icons.person,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Search Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FlightResultScreen(
                                    from: _fromController.text,
                                    to: _toController.text,
                                    date: _dateController.text,
                                    passengers: int.tryParse(
                                            _passengerController.text) ??
                                        1,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF5C6BC0),
                              foregroundColor: Colors.white,
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search),
                                SizedBox(width: 8),
                                Text(
                                  'Cari Penerbangan',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Popular Destinations
                        const Text(
                          'Destinasi Populer',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 120,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _buildDestinationCard('Bali', 'DPS',
                                  Icons.beach_access, Colors.orange),
                              _buildDestinationCard('Yogyakarta', 'JOG',
                                  Icons.temple_buddhist, Colors.purple),
                              _buildDestinationCard('Surabaya', 'SUB',
                                  Icons.location_city, Colors.blue),
                              _buildDestinationCard(
                                  'Makassar', 'UPG', Icons.water, Colors.teal),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onTap: onTap,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFFD32F2F)),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildDestinationCard(
      String city, String code, IconData icon, Color color) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.8), color],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _toController.text = '$city ($code)';
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 32),
                const SizedBox(height: 8),
                Text(
                  city,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  code,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Flight Result Screen
class FlightResultScreen extends StatefulWidget {
  final String from;
  final String to;
  final String date;
  final int passengers;

  const FlightResultScreen({
    super.key,
    required this.from,
    required this.to,
    required this.date,
    required this.passengers,
  });

  @override
  State<FlightResultScreen> createState() => _FlightResultScreenState();
}

class _FlightResultScreenState extends State<FlightResultScreen> {
  List<dynamic> _flights = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFlights();
  }

  Future<void> _loadFlights() async {
    final response = await FlightService.searchFlights(
      origin: widget.from.isNotEmpty ? widget.from : null,
      destination: widget.to.isNotEmpty ? widget.to : null,
    );
    setState(() {
      _isLoading = false;
      if (response['success'] == true) {
        _flights = response['data'] ?? [];
      }
    });
  }

  Future<void> _navigateToCheckout(Map<String, dynamic> flight) async {
    final flightId = flight['id'];
    final airline = flight['airline'] ?? 'Unknown';
    final flightNumber = flight['flight_number'] ?? '';
    final route = '${flight['origin']} → ${flight['destination']}';
    final pricePerSeat = double.tryParse(flight['price'].toString()) ?? 0;

    final selectedSeats = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(
        builder: (context) => SeatSelectionScreen(
          flightId: flightId,
          flightNumber: flightNumber,
          airline: airline,
          route: route,
          passengers: widget.passengers,
        ),
      ),
    );

    if (selectedSeats == null || selectedSeats.isEmpty || !mounted) return;

    try {
      final userId = await UserService.getCurrentUserId();
      if (userId == null) throw Exception('Silakan login terlebih dahulu');

      final bookingResponse = await BookingService.createBooking(
        userId: userId,
        flightId: flightId,
        passengers: widget.passengers,
      );

      if (bookingResponse['success'] != true) {
        throw Exception(bookingResponse['message'] ?? 'Gagal membuat booking');
      }

      final bookingId = bookingResponse['data']['bookingId'];
      final totalPrice = pricePerSeat * selectedSeats.length;

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EnhancedPaymentScreen(
            bookingId: bookingId,
            flightData: flight,
            selectedSeats: selectedSeats,
            totalPrice: totalPrice,
            passengers: widget.passengers,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.error_outline, color: Color(0xFFC62828)),
                SizedBox(width: 8),
                Text('Gagal Booking'),
              ],
            ),
            content: Text('$e'),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828)),
                child: const Text('OK', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      }
    }
  }

  String _cityCode(String cityName) {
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
      'Palembang': 'PLM',
      'Padang': 'PDG',
    };
    final name = cityName.trim();
    if (codes.containsKey(name)) return codes[name]!;
    return name.length >= 3
        ? name.substring(0, 3).toUpperCase()
        : name.toUpperCase();
  }

  String _estimateArrival(String? depTime) {
    if (depTime == null || depTime.isEmpty) return '--:--';
    try {
      final t = depTime.substring(0, 5).split(':');
      final h = (int.parse(t[0]) + 2) % 24;
      final m = int.parse(t[1]);
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    } catch (_) {
      return '--:--';
    }
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Ags',
        'Sep',
        'Okt',
        'Nov',
        'Des'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw.length > 10 ? raw.substring(0, 10) : raw;
    }
  }

  String _formatPrice(dynamic price) {
    if (price == null) return '0';
    final num = double.tryParse(price.toString()) ?? 0;
    final str = num.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final hasRoute = widget.from.isNotEmpty && widget.to.isNotEmpty;
    final originCode = widget.from.isNotEmpty ? _cityCode(widget.from) : '';
    final destCode = widget.to.isNotEmpty ? _cityCode(widget.to) : '';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hasRoute
                  ? '${widget.from} ($originCode) ke ${widget.to} ($destCode)'
                  : 'Semua Penerbangan',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              widget.date.isNotEmpty
                  ? '${widget.date}  •  ${widget.passengers} penumpang'
                  : '${widget.passengers} penumpang',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            onPressed: () {},
            tooltip: 'Filter',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC62828)))
          : _flights.isEmpty
              ? _buildEmpty()
              : Column(
                  children: [
                    Container(
                      color: const Color(0xFFC62828),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.flight,
                                color: Colors.white, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              '${_flights.length} penerbangan tersedia',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _flights.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _buildFlightCard(
                              _flights[index] as Map<String, dynamic>);
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.flight_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('Tidak ada penerbangan ditemukan',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF444444))),
          const SizedBox(height: 8),
          Text('Coba ubah rute atau tanggal perjalanan',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildFlightCard(Map<String, dynamic> flight) {
    final airline = (flight['airline'] ?? '').toString();
    final flightNumber = (flight['flight_number'] ?? '').toString();
    final availableSeats = flight['available_seats'];
    final seatsLeft = availableSeats is int
        ? availableSeats
        : int.tryParse(availableSeats?.toString() ?? '0') ?? 0;
    final depRaw = flight['departure_time']?.toString() ?? '';
    final depTime = depRaw.length >= 5 ? depRaw.substring(0, 5) : depRaw;
    final arrTime = _estimateArrival(depRaw);
    final origin = (flight['origin'] ?? '').toString();
    final destination = (flight['destination'] ?? '').toString();
    final originCode = _cityCode(origin);
    final destCode = _cityCode(destination);
    final price = _formatPrice(flight['price']);
    final date = _formatDate(flight['departure_date']?.toString());
    final seatColor = seatsLeft <= 3
        ? Colors.red
        : (seatsLeft <= 7 ? Colors.orange : Colors.green);
    final airlineAbbr = airline.length >= 2
        ? airline.substring(0, 2).toUpperCase()
        : airline.toUpperCase();

    return GestureDetector(
      onTap: () => _navigateToCheckout(flight),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Top row: airline logo + name/date + price
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC62828).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color:
                              const Color(0xFFC62828).withValues(alpha: 0.2)),
                    ),
                    child: Center(
                      child: Text(
                        airlineAbbr,
                        style: const TextStyle(
                          color: Color(0xFFC62828),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$airline $flightNumber',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF1A1A1A)),
                        ),
                        const SizedBox(height: 2),
                        Text(date,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Rp $price',
                        style: const TextStyle(
                          color: Color(0xFFC62828),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text('/orang',
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 11)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Middle: departure → flight arrow → arrival
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(depTime,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A))),
                      Text(originCode,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      children: [
                        const Text('~2j 0m',
                            style: TextStyle(fontSize: 11, color: Colors.grey)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                                height: 1.5,
                                width: 6,
                                color: Colors.grey.shade300),
                            Expanded(
                                child: Container(
                                    height: 1.5, color: Colors.grey.shade300)),
                            const Icon(Icons.flight,
                                size: 18, color: Color(0xFFC62828)),
                            Expanded(
                                child: Container(
                                    height: 1.5, color: Colors.grey.shade300)),
                            Container(
                                height: 1.5,
                                width: 6,
                                color: Colors.grey.shade300),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('Langsung',
                            style: TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(arrTime,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A))),
                      Text(destCode,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              const SizedBox(height: 10),
              // Bottom: seats badge + Pilih button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: seatColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Sisa $seatsLeft Kursi',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: seatColor),
                    ),
                  ),
                  Row(
                    children: [
                      const Text('Pilih',
                          style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFFC62828),
                              fontWeight: FontWeight.w600)),
                      const Icon(Icons.chevron_right,
                          color: Color(0xFFC62828), size: 18),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
