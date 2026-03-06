import 'package:flutter/material.dart';
import 'package:pringstour/screen/selesai/selesai.dart';
import 'package:pringstour/database/database.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flight Booking Checkout',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
      ),
      home: const CheckoutPage(),
    );
  }
}

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFB71C1C),
              Color(0xFFD32F2F),
              Color(0xFFC62828),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 28),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Check Out',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 48), // Balance the back button
                  ],
                ),
              ),

              // Content Card
              Expanded(
                child: Container(
                  margin: EdgeInsets.fromLTRB(16, 8, 16, 16),
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Flight Info Section
                        Text(
                          'Penerbangan anda',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Disediakan oleh PringStour.com',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'CGK-DPS(Sel,28 sep 2024 18.30)',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),

                        SizedBox(height: 24),
                        Divider(color: Colors.black38, thickness: 1),
                        SizedBox(height: 24),

                        // Passenger Info Section
                        Text(
                          'Data penumpang',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Nn.Viola Pramodya',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),

                        SizedBox(height: 24),

                        // Decorative diagonal line
                        CustomPaint(
                          size: Size(double.infinity, 1),
                          painter: DiagonalLinePainter(),
                        ),

                        SizedBox(height: 24),

                        // Terms & Conditions Section
                        Text(
                          'Syarat & Ketentuan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Dengan melakukan pembelian atas jasa yang disediakan oleh PringStour.com, Anda menyetujui untuk tunduk pada syarat dan ketentuan yang berlaku pada PringStour.com',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black87,
                            height: 1.5,
                          ),
                        ),

                        SizedBox(height: 24),
                        Divider(color: Colors.black38, thickness: 1),
                        SizedBox(height: 24),

                        // Price Details Section
                        Text(
                          'Detail Harga',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Super Air Jet',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '1 orang',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Rp.1.500.400',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),

                        SizedBox(height: 24),
                        Divider(color: Colors.black38, thickness: 1),
                        SizedBox(height: 16),

                        // Payment Method
                        Text(
                          'Via Pembayaran:Transfer Bank',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),

                        SizedBox(height: 32),

                        // Payment Button
                        Center(
                          child: SizedBox(
                            width: 240,
                            child: ElevatedButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    title: Row(
                                      children: [
                                        Icon(Icons.check_circle,
                                            color: Colors.green, size: 28),
                                        SizedBox(width: 12),
                                        Expanded(
                                            child:
                                                Text('Pesanan Dikonfirmasi')),
                                      ],
                                    ),
                                    content: Text(
                                      'Terima kasih! Pesanan Anda telah dikonfirmasi. Silakan lakukan pembayaran sesuai instruksi yang dikirim ke email Anda.',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Color(0xFF5C6BC0),
                                        ),
                                        child: Text('Lihat Detail'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () async {
                                          try {
                                            // Simpan pesanan ke database
                                            final db = DatabaseHelper.instance;

                                            // Menggunakan data hardcoded sesuai UI untuk demo pesanan
                                            final booking = Booking(
                                              userId: 1, // Placeholder
                                              penumpangId: 1, // Placeholder
                                              kotaAsal: 'Jakarta (CGK)',
                                              kotaTujuan: 'Bali (DPS)',
                                              tanggalPergi: '28 Sep 2024',
                                              maskapai: 'Super Air Jet',
                                              jamBerangkat: '18:30',
                                              jamTiba:
                                                  '20:30', // New required field
                                              harga: 1500400.0,
                                              jumlahPenumpang:
                                                  1, // New required field
                                              metodePembayaran: 'Transfer Bank',
                                              statusPembayaran: 'Selesai',
                                            );

                                            await db.insertBooking(booking);
                                            debugPrint(
                                                'Booking saved to database!');
                                          } catch (e) {
                                            debugPrint(
                                                'Error saving booking: $e');
                                          }

                                          if (context.mounted) {
                                            Navigator.pop(context);
                                            // Navigate to success page
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const PaymentSuccessPage(),
                                              ),
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0xFF5C6BC0),
                                        ),
                                        child: Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF5C6BC0),
                                padding: EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 8,
                              ),
                              child: Text(
                                'Bayar Sekarang',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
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
}

// Custom painter for diagonal line
class DiagonalLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black38
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, 0),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
