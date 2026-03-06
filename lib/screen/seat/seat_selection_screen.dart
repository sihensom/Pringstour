import 'package:flutter/material.dart';
import 'package:pringstour/services/seat_service.dart';

class SeatSelectionScreen extends StatefulWidget {
  final int flightId;
  final String flightNumber;
  final String airline;
  final String route;
  final int passengers;

  const SeatSelectionScreen({
    super.key,
    required this.flightId,
    required this.flightNumber,
    required this.airline,
    required this.route,
    required this.passengers,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  List<Map<String, dynamic>> _seats = [];
  final List<String> _selectedSeats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSeats();
  }

  Future<void> _loadSeats() async {
    setState(() => _isLoading = true);
    try {
      final response = await SeatService.getFlightSeats(widget.flightId);
      if (response['success'] == true) {
        setState(() {
          _seats = List<Map<String, dynamic>>.from(response['data']);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Error loading seats: $e', isError: true);
    }
  }

  void _toggleSeat(String seatNumber, bool isOccupied) {
    if (isOccupied) {
      _showSnackBar('Seat $seatNumber is already occupied', isError: true);
      return;
    }

    setState(() {
      if (_selectedSeats.contains(seatNumber)) {
        _selectedSeats.remove(seatNumber);
      } else {
        if (_selectedSeats.length >= widget.passengers) {
          _showSnackBar(
            'You can only select ${widget.passengers} seat(s)',
            isError: true,
          );
          return;
        }
        _selectedSeats.add(seatNumber);
      }
    });
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _confirmSelection() {
    if (_selectedSeats.length != widget.passengers) {
      _showSnackBar(
        'Please select exactly ${widget.passengers} seat(s)',
        isError: true,
      );
      return;
    }

    Navigator.pop(context, _selectedSeats);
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
              // Header
              _buildHeader(),

              // Seat Map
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
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildSeatMap(),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.airline} ${widget.flightNumber}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.route,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatMap() {
    // Group seats by class
    final businessSeats =
        _seats.where((s) => s['seat_class'] == 'Business').toList();
    final economySeats =
        _seats.where((s) => s['seat_class'] == 'Economy').toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Legend
          _buildLegend(),
          const SizedBox(height: 24),

          // Business Class
          if (businessSeats.isNotEmpty) ...[
            _buildClassHeader('Business Class', Icons.business_center),
            const SizedBox(height: 16),
            _buildSeatGrid(businessSeats, 4), // 4 seats per row (A-D)
            const SizedBox(height: 32),
          ],

          // Economy Class
          if (economySeats.isNotEmpty) ...[
            _buildClassHeader(
                'Economy Class', Icons.airline_seat_recline_normal),
            const SizedBox(height: 16),
            _buildSeatGrid(economySeats, 6), // 6 seats per row (A-F)
          ],
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem('Available', Colors.green[100]!, Colors.green),
        _buildLegendItem('Selected', const Color(0xFFE53935), Colors.white),
        _buildLegendItem('Occupied', Colors.grey[300]!, Colors.grey),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color bgColor, Color textColor) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey[300]!),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildClassHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFE53935), size: 24),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
      ],
    );
  }

  Widget _buildSeatGrid(List<Map<String, dynamic>> seats, int seatsPerRow) {
    return Wrap(
      spacing: 8,
      runSpacing: 12,
      children: seats.map((seat) {
        final seatNumber = seat['seat_number'];
        final isOccupied = seat['is_occupied'] == 1;
        final isSelected = _selectedSeats.contains(seatNumber);

        Color bgColor;
        Color textColor;

        if (isOccupied) {
          bgColor = Colors.grey[300]!;
          textColor = Colors.grey;
        } else if (isSelected) {
          bgColor = const Color(0xFFE53935);
          textColor = Colors.white;
        } else {
          bgColor = Colors.green[100]!;
          textColor = Colors.green[800]!;
        }

        return GestureDetector(
          onTap: () => _toggleSeat(seatNumber, isOccupied),
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? const Color(0xFFE53935) : Colors.grey[300]!,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFFE53935).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                seatNumber,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
          ),
        );
      }).toList(),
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
                Text(
                  'Selected: ${_selectedSeats.length}/${widget.passengers}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_selectedSeats.isNotEmpty)
                  Text(
                    _selectedSeats.join(', '),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _selectedSeats.length == widget.passengers
                    ? _confirmSelection
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Confirm Selection',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _selectedSeats.length == widget.passengers
                        ? Colors.white
                        : Colors.grey,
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
