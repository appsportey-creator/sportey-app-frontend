import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';
import '../../models/venue.dart';

class BookingFormScreen extends StatefulWidget {
  final Venue venue;

  const BookingFormScreen({super.key, required this.venue});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay? _selectedTime;
  String? _selectedSport;
  int _duration = 1;
  int _numberOfPlayers = 2;
  final TextEditingController _notesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.currentUser;
    final bookingService = context.watch<BookingService>();

    // Get available slots for selected date and sport
    final availableSlots = _selectedSport != null
        ? bookingService.getAvailableSlots(widget.venue, _selectedDate, _selectedSport!)
        : <TimeSlot>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Venue'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Venue Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.sports_tennis,
                        color: Theme.of(context).colorScheme.primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.venue.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.venue.address,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Sport Selection
            Text(
              'Sport',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedSport,
              decoration: const InputDecoration(
                hintText: 'Select a sport',
                prefixIcon: Icon(Icons.sports),
              ),
              items: widget.venue.sportsOffered
                  .map((sport) => DropdownMenuItem(value: sport, child: Text(sport)))
                  .toList(),
              onChanged: (value) => setState(() {
                _selectedSport = value;
                _selectedTime = null;
              }),
              validator: (value) => value == null ? 'Please select a sport' : null,
            ),

            const SizedBox(height: 24),

            // Date Selection
            Text(
              'Date',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Select Date'),
              subtitle: Text(
                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (picked != null) {
                  setState(() {
                    _selectedDate = picked;
                    _selectedTime = null; // Reset time when date changes
                  });
                }
              },
            ),

            const SizedBox(height: 24),

            // Duration
            Text(
              'Duration',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  onPressed: _duration > 1
                      ? () => setState(() {
                            _duration--;
                            _selectedTime = null;
                          })
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$_duration hour${_duration > 1 ? 's' : ''}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _duration < 4
                      ? () => setState(() {
                            _duration++;
                            _selectedTime = null;
                          })
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Time Slot Selection
            if (_selectedSport != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Time Slot',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (availableSlots.isNotEmpty) _buildLegend(),
                ],
              ),
              const SizedBox(height: 8),
              availableSlots.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.orange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'No available slots for this date. Please try another date.',
                              style: TextStyle(color: Colors.orange.shade700),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSlotGroup(context, bookingService, 'Morning',
                            availableSlots.where((s) => s.startTime.hour < 12).toList()),
                        _buildSlotGroup(
                            context,
                            bookingService,
                            'Afternoon',
                            availableSlots
                                .where((s) => s.startTime.hour >= 12 && s.startTime.hour < 17)
                                .toList()),
                        _buildSlotGroup(context, bookingService, 'Evening',
                            availableSlots.where((s) => s.startTime.hour >= 17).toList()),
                      ],
                    ),
              _buildSelectedRangeSummary(context),
            ],

            const SizedBox(height: 24),

            // Number of Players
            Text(
              'Number of Players',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  onPressed: _numberOfPlayers > 1 ? () => setState(() => _numberOfPlayers--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$_numberOfPlayers player${_numberOfPlayers > 1 ? 's' : ''}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _numberOfPlayers < 8 ? () => setState(() => _numberOfPlayers++) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Notes
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'Any special requirements?',
                prefixIcon: Icon(Icons.note),
              ),
            ),

            const SizedBox(height: 32),

            // Submit Button
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: () => _submitBooking(context, user),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'SUBMIT BOOKING REQUEST',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Time slot grid ───────────────────────────────────────────────────────────

  Widget _buildSlotGroup(BuildContext context, BookingService bookingService, String label,
      List<TimeSlot> slots) {
    if (slots.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w600, color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2,
            ),
            itemCount: slots.length,
            itemBuilder: (context, index) => _buildSlotCell(context, bookingService, slots[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCell(BuildContext context, BookingService bookingService, TimeSlot slot) {
    final inSelectedRange = _isInSelectedRange(slot.startTime);
    final rangeAvailable = !slot.isBooked &&
        !slot.isBlocked &&
        bookingService.isRangeAvailable(
            widget.venue, _selectedDate, _selectedSport!, slot.startTime, _duration);

    Color bgColor;
    Color borderColor;
    Color textColor;
    String statusLabel;

    if (inSelectedRange) {
      bgColor = Theme.of(context).colorScheme.primary;
      borderColor = Theme.of(context).colorScheme.primary;
      textColor = Colors.white;
      statusLabel = 'Selected';
    } else if (slot.isBooked) {
      bgColor = Colors.orange.shade50;
      borderColor = Colors.orange.shade300;
      textColor = Colors.orange.shade800;
      statusLabel = 'Booked';
    } else if (slot.isBlocked) {
      bgColor = Colors.grey.shade200;
      borderColor = Colors.grey.shade400;
      textColor = Colors.grey.shade600;
      statusLabel = 'Blocked';
    } else if (!rangeAvailable) {
      bgColor = Colors.grey.shade100;
      borderColor = Colors.grey.shade300;
      textColor = Colors.grey.shade400;
      statusLabel = 'Unavailable';
    } else {
      bgColor = Colors.white;
      borderColor = Colors.green.shade300;
      textColor = Colors.green.shade800;
      statusLabel = 'Open';
    }

    return GestureDetector(
      onTap: rangeAvailable ? () => setState(() => _selectedTime = slot.startTime) : null,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              slot.startTime.format(context),
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(statusLabel, style: TextStyle(fontSize: 9, color: textColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _legendDot(Colors.green, 'Open'),
      const SizedBox(width: 8),
      _legendDot(Colors.orange, 'Booked'),
      const SizedBox(width: 8),
      _legendDot(Colors.grey, 'Blocked'),
    ]);
  }

  Widget _legendDot(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 3),
      Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
    ]);
  }

  Widget _buildSelectedRangeSummary(BuildContext context) {
    if (_selectedTime == null) return const SizedBox.shrink();
    final end = _addHours(_selectedTime!, _duration);
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.access_time, color: Colors.blue.shade700, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Selected: ${_selectedTime!.format(context)} – ${end.format(context)}',
              style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  bool _isInSelectedRange(TimeOfDay slotStart) {
    if (_selectedTime == null) return false;
    final slotMin = slotStart.hour * 60 + slotStart.minute;
    final startMin = _selectedTime!.hour * 60 + _selectedTime!.minute;
    final endMin = startMin + _duration * 60;
    return slotMin >= startMin && slotMin < endMin;
  }

  TimeOfDay _addHours(TimeOfDay t, int hours) {
    final total = t.hour * 60 + t.minute + hours * 60;
    return TimeOfDay(hour: (total ~/ 60) % 24, minute: total % 60);
  }

  Future<void> _submitBooking(BuildContext context, user) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a time slot')),
      );
      return;
    }

    final bookingService = context.read<BookingService>();

    if (!bookingService.isRangeAvailable(
        widget.venue, _selectedDate, _selectedSport!, _selectedTime!, _duration)) {
      setState(() => _selectedTime = null);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('That time slot is no longer available. Please choose another.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    bookingService.createBookingRequest(
      userId: user?.id ?? 'demo_user',
      userName: user?.name ?? 'Demo User',
      userPhone: user?.phone ?? '555-0000',
      venueId: widget.venue.id,
      date: _selectedDate,
      timeSlot: _selectedTime!,
      duration: _duration,
      sportType: _selectedSport!,
      numberOfPlayers: _numberOfPlayers,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    // Show success dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 64),
        title: const Text('Booking Request Sent!'),
        content: Text(
          'Your booking request for ${widget.venue.name} has been submitted. '
          'You will be notified once the venue confirms your booking.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to search
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
