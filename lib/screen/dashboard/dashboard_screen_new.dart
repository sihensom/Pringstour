import 'package:flutter/material.dart';
import 'package:pringstour/screen/notifikasi/notifikasi.dart';
import 'package:pringstour/screen/login/loginscreen.dart';
import 'package:pringstour/screen/seat/seat_selection_screen.dart';
import 'package:pringstour/screen/payment/enhanced_payment_screen.dart';
import 'package:pringstour/services/user_service.dart';
import 'package:pringstour/services/flight_service.dart';
import 'package:pringstour/services/booking_service.dart';
import 'package:pringstour/theme/app_theme.dart';
import 'package:pringstour/components/buttons/primary_button.dart';
import 'package:pringstour/components/inputs/text_input.dart';
import 'package:pringstour/components/dialogs/confirmation_dialog.dart';
import 'package:pringstour/components/loading/loading_overlay.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _passengerController = TextEditingController(text: '1');

  String? _userName;
  bool _isLoading = false;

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
              decoration: BoxDecoration(
                color: AppTheme.backgroundLight,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.borderRadiusXL),
                  topRight: Radius.circular(AppTheme.borderRadiusXL),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppTheme.spacingM),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.textDisabled,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Text(
                      title,
                      style: AppTheme.headlineSmall,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
                    child: TextInput(
                      controller: TextEditingController(text: searchQuery),
                      label: '',
                      hintText: 'Cari kota...',
                      prefixIcon: Icons.search,
                      onChanged: (value) => setModalState(() => searchQuery = value),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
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
                              color: AppTheme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
                            ),
                            child: Icon(
                              Icons.flight,
                              color: AppTheme.primaryColor,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            city['name']!,
                            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            city['code']!,
                            style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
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

  Future<void> _searchFlights() async {
    if (_fromController.text.isEmpty || _toController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Harap pilih kota asal dan tujuan',
            style: AppTheme.bodyMedium.copyWith(color: Colors.white),
          ),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    LoadingOverlay.show(context, message: 'Mencari penerbangan...');

    try {
      final response = await FlightService.searchFlights(
        origin: _fromController.text,
        destination: _toController.text,
        departureDate: _dateController.text,
        passengers: int.parse(_passengerController.text),
      );

      LoadingOverlay.hide(context);
      setState(() => _isLoading = false);

      if (response['success'] == true && mounted) {
        final flights = response['data'];
        if (flights.isNotEmpty) {
          // Navigate to flight results
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FlightResultScreen(
                flights: flights,
                passengers: int.parse(_passengerController.text),
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Tidak ada penerbangan yang ditemukan',
                style: AppTheme.bodyMedium.copyWith(color: Colors.white),
              ),
              backgroundColor: AppTheme.warningColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      LoadingOverlay.hide(context);
      setState(() => _isLoading = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Terjadi kesalahan: e',
            style: AppTheme.bodyMedium.copyWith(color: Colors.white),
          ),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor,
              AppTheme.primaryColor.withOpacity(0.8),
              AppTheme.primaryColor.withOpacity(0.6),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Modern Header with Logo
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingL),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryColor.withOpacity(0.9),
                      AppTheme.primaryColor.withOpacity(0.7),
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withOpacity(0.2),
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
                            boxShadow: AppTheme.shadowMedium,
                          ),
                          padding: const EdgeInsets.all(8),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/image/logo.jpeg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingM),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, _userName ?? 'Traveler'',
                              style: AppTheme.headlineSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Mau terbang ke mana hari ini?',
                              style: AppTheme.bodyMedium.copyWith(
                                color: Colors.white.withOpacity(0.9),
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
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const NotificationPage(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingS),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: PopupMenuButton<String>(
                            icon: Icon(Icons.more_vert, color: Colors.white, size: 24),
                            onSelected: (value) async {
                              if (value == 'logout') {
                                final confirmed = await ConfirmationDialog.show(
                                  context: context,
                                  title: 'Logout',
                                  message: 'Apakah Anda yakin ingin logout?',
                                  confirmText: 'Logout',
                                  cancelText: 'Batal',
                                  icon: Icons.logout,
                                );
                                
                                if (confirmed) {
                                  await UserService.logout();
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                  );
                                }
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem<String>(
                                value: 'logout',
                                child: Text('Logout'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Search Form
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  child: Column(
                    children: [
                      // Search Card
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacingL),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppTheme.borderRadiusXL),
                          boxShadow: AppTheme.shadowMedium,
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Cari Penerbangan',
                              style: AppTheme.headlineSmall,
                            ),
                            const SizedBox(height: AppTheme.spacingL),

                            // From Input
                            TextInput(
                              controller: _fromController,
                              label: 'Dari',
                              hintText: 'Pilih kota asal',
                              prefixIcon: Icons.flight_takeoff,
                              onTap: () => _showCityPicker(_fromController, 'Pilih Kota Asal'),
                            ),
                            const SizedBox(height: AppTheme.spacingM),

                            // To Input
                            TextInput(
                              controller: _toController,
                              label: 'Ke',
                              hintText: 'Pilih kota tujuan',
                              prefixIcon: Icons.flight_land,
                              onTap: () => _showCityPicker(_toController, 'Pilih Kota Tujuan'),
                            ),
                            const SizedBox(height: AppTheme.spacingM),

                            // Date and Passengers Row
                            Row(
                              children: [
                                Expanded(
                                  child: TextInput(
                                    controller: _dateController,
                                    label: 'Tanggal',
                                    hintText: 'Pilih tanggal',
                                    prefixIcon: Icons.calendar_today,
                                  ),
                                ),
                                const SizedBox(width: AppTheme.spacingM),
                                Expanded(
                                  child: TextInput(
                                    controller: _passengerController,
                                    label: 'Penumpang',
                                    hintText: 'Jumlah',
                                    prefixIcon: Icons.person,
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.spacingXL),

                            // Search Button
                            PrimaryButton(
                              text: 'Cari Penerbangan',
                              onPressed: _searchFlights,
                              isLoading: _isLoading,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacingXL),

                      // Quick Actions
                      Text(
                        'Akses Cepat',
                        style: AppTheme.headlineSmall.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildQuickAction(
                            icon: Icons.history,
                            label: 'Riwayat',
                            onTap: () {},
                          ),
                          _buildQuickAction(
                            icon: Icons.confirmation_number,
                            label: 'Tiket Saya',
                            onTap: () {},
                          ),
                          _buildQuickAction(
                            icon: Icons.support_agent,
                            label: 'Bantuan',
                            onTap: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

// Flight Result Screen (simplified version for migration)
class FlightResultScreen extends StatelessWidget {
  final List<dynamic> flights;
  final int passengers;

  const FlightResultScreen({
    super.key,
    required this.flights,
    required this.passengers,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Pencarian'),
      ),
      body: ListView.builder(
        itemCount: flights.length,
        itemBuilder: (context, index) {
          final flight = flights[index];
          return ListTile(
            title: Text(flight['airline']),
            subtitle: Text('flight['flight_number']'),
          );
        },
      ),
    );
  }
}