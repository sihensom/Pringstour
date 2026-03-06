import 'dart:io';
import 'package:flutter/foundation.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class PdfService {
  /// Generate Kuitansi (Receipt) PDF
  static Future<String?> generateKuitansi({
    required Map<String, dynamic> transactionData,
  }) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Container(
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#E53935'),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'KUITANSI PEMBAYARAN',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'PringsTour - Flight Booking',
                        style: const pw.TextStyle(
                          fontSize: 14,
                          color: PdfColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 30),

                // Transaction Info
                _buildSection('Informasi Transaksi', [
                  _buildRow('Transaction ID', '#${transactionData['id']}'),
                  _buildRow('Booking ID', '#${transactionData['booking_id']}'),
                  _buildRow('Tanggal', transactionData['created_at']),
                  _buildRow('Status', transactionData['status']),
                ]),
                pw.SizedBox(height: 20),

                // Flight Info
                _buildSection('Informasi Penerbangan', [
                  _buildRow('Maskapai',
                      '${transactionData['airline']} ${transactionData['flight_number']}'),
                  _buildRow('Pesawat', transactionData['aircraft_type']),
                  _buildRow('Rute',
                      '${transactionData['origin']} → ${transactionData['destination']}'),
                  _buildRow('Keberangkatan',
                      '${transactionData['departure_date']} ${transactionData['departure_time']}'),
                  _buildRow('Kedatangan', transactionData['arrival_time']),
                ]),
                pw.SizedBox(height: 20),

                // Payment Info
                _buildSection('Informasi Pembayaran', [
                  _buildRow('Metode', transactionData['payment_method']),
                  _buildRow('Status', transactionData['payment_status']),
                  if (transactionData['paid_at'] != null)
                    _buildRow('Dibayar', transactionData['paid_at']),
                ]),
                pw.SizedBox(height: 20),

                // Total
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#F5F5F5'),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'TOTAL PEMBAYARAN',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Rp ${transactionData['amount']}',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#E53935'),
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 30),

                // Footer
                pw.Divider(),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Terima kasih telah menggunakan layanan PringsTour',
                  style:
                      const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
                pw.Text(
                  'Dokumen ini sah sebagai bukti pembayaran',
                  style:
                      const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
              ],
            );
          },
        ),
      );

      return await _savePdf(pdf, 'Kuitansi_${transactionData['id']}.pdf');
    } catch (e) {
      debugPrint('Error generating kuitansi: $e');
      return null;
    }
  }

  /// Generate Boarding Pass PDF
  static Future<String?> generateBoardingPass({
    required Map<String, dynamic> bookingData,
    required List<Map<String, dynamic>> seats,
  }) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Container(
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#E53935'),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'BOARDING PASS',
                            style: pw.TextStyle(
                              fontSize: 24,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white,
                            ),
                          ),
                          pw.SizedBox(height: 8),
                          pw.Text(
                            'PringsTour',
                            style: const pw.TextStyle(
                              fontSize: 14,
                              color: PdfColors.white,
                            ),
                          ),
                        ],
                      ),
                      pw.Text(
                        bookingData['flight_number'],
                        style: pw.TextStyle(
                          fontSize: 32,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 30),

                // Flight Route
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _buildAirportInfo(bookingData['origin'], 'DEPARTURE'),
                    pw.Icon(
                      const pw.IconData(0xe530), // flight icon
                      size: 40,
                      color: PdfColor.fromHex('#E53935'),
                    ),
                    _buildAirportInfo(bookingData['destination'], 'ARRIVAL'),
                  ],
                ),
                pw.SizedBox(height: 30),

                // Flight Details
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _buildInfoBox('DATE', bookingData['departure_date']),
                    _buildInfoBox('TIME', bookingData['departure_time']),
                    _buildInfoBox('GATE', 'A12'), // Mock gate
                  ],
                ),
                pw.SizedBox(height: 30),

                // Passenger & Seat Info
                _buildSection('Passenger Information', [
                  _buildRow('Booking ID', '#${bookingData['booking_id']}'),
                  _buildRow('Passengers', '${bookingData['passengers']}'),
                  _buildRow('Airline', bookingData['airline']),
                  _buildRow('Aircraft', bookingData['aircraft_type']),
                ]),
                pw.SizedBox(height: 20),

                // Seats
                pw.Text(
                  'SEATS',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#E53935'),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: seats.map((seat) {
                    return pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: pw.BoxDecoration(
                        border:
                            pw.Border.all(color: PdfColor.fromHex('#E53935')),
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        '${seat['seat_number']} (${seat['seat_class']})',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#E53935'),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                pw.SizedBox(height: 30),

                // Barcode placeholder
                pw.Container(
                  height: 80,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      'BARCODE: ${bookingData['booking_id']}',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),

                // Footer
                pw.Divider(),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Please arrive at the gate 45 minutes before departure',
                  style:
                      const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
              ],
            );
          },
        ),
      );

      return await _savePdf(
          pdf, 'BoardingPass_${bookingData['booking_id']}.pdf');
    } catch (e) {
      debugPrint('Error generating boarding pass: $e');
      return null;
    }
  }

  // Helper methods
  static pw.Widget _buildSection(String title, List<pw.Widget> children) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromHex('#E53935'),
          ),
        ),
        pw.SizedBox(height: 10),
        ...children,
      ],
    );
  }

  static pw.Widget _buildRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(color: PdfColors.grey)),
          pw.Text(
            value,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildAirportInfo(String code, String label) {
    return pw.Column(
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          code,
          style: pw.TextStyle(
            fontSize: 32,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildInfoBox(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#F5F5F5'),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Save PDF to device storage
  static Future<String?> _savePdf(pw.Document pdf, String filename) async {
    try {
      // Request storage permission
      if (await Permission.storage.request().isGranted ||
          await Permission.manageExternalStorage.request().isGranted) {
        // Get downloads directory
        Directory? directory;
        if (Platform.isAndroid) {
          directory = Directory('/storage/emulated/0/Download');
          if (!await directory.exists()) {
            directory = await getExternalStorageDirectory();
          }
        } else {
          directory = await getApplicationDocumentsDirectory();
        }

        if (directory == null) return null;

        final file = File('${directory.path}/$filename');
        await file.writeAsBytes(await pdf.save());

        debugPrint('PDF saved to: ${file.path}');
        return file.path;
      } else {
        debugPrint('Storage permission denied');
        return null;
      }
    } catch (e) {
      debugPrint('Error saving PDF: $e');
      return null;
    }
  }
}
