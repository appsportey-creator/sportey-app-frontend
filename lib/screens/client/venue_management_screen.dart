import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/booking_service.dart';
import '../../models/booking_request.dart';
import '../../models/venue.dart';
import '../../models/location_zone.dart';

class VenueManagementScreen extends StatefulWidget {
  const VenueManagementScreen({super.key});

  @override
  State<VenueManagementScreen> createState() => _VenueManagementScreenState();
}

class _VenueManagementScreenState extends State<VenueManagementScreen> {
  int _selectedDayOffset = 0;
  String? _selectedSport;

  DateTime get _selectedDate =>
      DateTime.now().add(Duration(days: _selectedDayOffset));

  @override
  Widget build(BuildContext context) {
    final bookingService = context.watch<BookingService>();
    final venue = bookingService.venues.first;

    _selectedSport ??= venue.sportsOffered.first;

    final slots = bookingService.getAvailableSlots(
        venue, _selectedDate, _selectedSport!);
    final bookings =
        bookingService.getVenueBookingRequests(venue.id);

    final todayBookings = bookings
        .where((b) =>
            b.date.year == _selectedDate.year &&
            b.date.month == _selectedDate.month &&
            b.date.day == _selectedDate.day &&
            b.status == BookingStatus.approved)
        .toList();

    final availableCount =
        slots.where((s) => !s.isBooked && !s.isBlocked).length;

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVenueHeader(context, venue),
            const SizedBox(height: 16),
            _buildStatsRow(context, todayBookings.length, availableCount, slots.length),
            const SizedBox(height: 20),
            _buildDaySelector(),
            const SizedBox(height: 16),
            _buildSportSelector(venue),
            const SizedBox(height: 16),
            _buildSlotsSection(context, bookingService, venue, slots),
            const SizedBox(height: 20),
            _buildInfoSection(venue),
          ],
        ),
      ),
    );
  }

  // ── Venue header ─────────────────────────────────────────────────────────────

  Widget _buildVenueHeader(BuildContext context, Venue venue) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blueGrey.shade800,
            Colors.blueGrey.shade600,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.stadium, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(venue.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const SizedBox(height: 2),
                Text(venue.address,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12)),
                const SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.location_on,
                      size: 12,
                      color: Colors.white.withValues(alpha: 0.8)),
                  const SizedBox(width: 4),
                  Text(venue.locationZone.displayName,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12)),
                  const SizedBox(width: 12),
                  Icon(Icons.meeting_room,
                      size: 12,
                      color: Colors.white.withValues(alpha: 0.8)),
                  const SizedBox(width: 4),
                  Text('${venue.totalCourts} courts',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12)),
                ]),
              ],
            ),
          ),
          Column(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 18),
              Text(venue.rating > 0 ? venue.rating.toStringAsFixed(1) : 'New',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Stats row ─────────────────────────────────────────────────────────────────

  Widget _buildStatsRow(
      BuildContext context, int booked, int available, int total) {
    return Row(children: [
      Expanded(child: _statCard('Booked Today', '$booked', Colors.orange, Icons.event_busy)),
      const SizedBox(width: 10),
      Expanded(child: _statCard('Available', '$available', Colors.green, Icons.event_available)),
      const SizedBox(width: 10),
      Expanded(child: _statCard('Total Slots', '$total', Colors.blue, Icons.schedule)),
    ]);
  }

  Widget _statCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        Text(label,
            style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 10),
            textAlign: TextAlign.center),
      ]),
    );
  }

  // ── Day selector ──────────────────────────────────────────────────────────────

  Widget _buildDaySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Schedule',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final date = DateTime.now().add(Duration(days: i));
              final selected = i == _selectedDayOffset;
              return GestureDetector(
                onTap: () => setState(() => _selectedDayOffset = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 54,
                  decoration: BoxDecoration(
                    color: selected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('E').format(date),
                        style: TextStyle(
                          fontSize: 11,
                          color: selected ? Colors.white : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: selected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Sport selector ────────────────────────────────────────────────────────────

  Widget _buildSportSelector(Venue venue) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: venue.sportsOffered.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final sport = venue.sportsOffered[i];
          final selected = sport == _selectedSport;
          return ChoiceChip(
            label: Text(sport),
            selected: selected,
            onSelected: (_) => setState(() => _selectedSport = sport),
            selectedColor: Theme.of(context).colorScheme.primaryContainer,
            checkmarkColor: Theme.of(context).colorScheme.primary,
          );
        },
      ),
    );
  }

  // ── Slots grid ────────────────────────────────────────────────────────────────

  Widget _buildSlotsSection(BuildContext context, BookingService bookingService,
      Venue venue, List<TimeSlot> slots) {
    if (slots.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Column(children: [
              Icon(Icons.event_busy, size: 40, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text('No slots for this day',
                  style: TextStyle(color: Colors.grey.shade600)),
            ]),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Time Slots',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            _buildLegend(),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 2.2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: slots.length,
          itemBuilder: (context, i) {
            final slot = slots[i];
            final isBlocked = slot.isBlocked;
            final isBooked = slot.isBooked;

            Color bgColor;
            Color borderColor;
            Color textColor;
            IconData statusIcon;
            String statusLabel;

            if (isBooked) {
              bgColor = Colors.orange.shade50;
              borderColor = Colors.orange.shade300;
              textColor = Colors.orange.shade800;
              statusIcon = Icons.person;
              statusLabel = 'Booked';
            } else if (isBlocked) {
              bgColor = Colors.grey.shade100;
              borderColor = Colors.grey.shade400;
              textColor = Colors.grey.shade600;
              statusIcon = Icons.block;
              statusLabel = 'Blocked';
            } else {
              bgColor = Colors.green.shade50;
              borderColor = Colors.green.shade300;
              textColor = Colors.green.shade800;
              statusIcon = Icons.check_circle_outline;
              statusLabel = 'Open';
            }

            return GestureDetector(
              onTap: () {
                if (isBooked) {
                  _showBookingDetails(context, bookingService, venue, slot);
                } else {
                  bookingService.toggleSlotBlock(venue.id, slot.id);
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${slot.startTime.hour}:00',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(statusIcon, size: 10, color: textColor),
                        const SizedBox(width: 3),
                        Text(statusLabel,
                            style: TextStyle(fontSize: 9, color: textColor)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Tap an open slot to block it. Tap a blocked slot to unblock.',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    return Row(children: [
      _legendDot(Colors.green, 'Open'),
      const SizedBox(width: 8),
      _legendDot(Colors.orange, 'Booked'),
      const SizedBox(width: 8),
      _legendDot(Colors.grey, 'Blocked'),
    ]);
  }

  Widget _legendDot(Color color, String label) {
    return Row(children: [
      Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 3),
      Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
    ]);
  }

  void _showBookingDetails(
      BuildContext context, BookingService bookingService, Venue venue, TimeSlot slot) {
    final booking = bookingService.getBookingForSlot(
        venue.id, _selectedDate, _selectedSport!, slot.startTime);
    if (booking == null) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Booked Slot'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dialogRow(Icons.person, booking.userName),
            _dialogRow(Icons.phone, booking.userPhone),
            _dialogRow(Icons.sports, booking.sportType),
            _dialogRow(Icons.access_time,
                '${slot.startTime.format(context)} — ${slot.endTime.format(context)}'),
            _dialogRow(Icons.group, '${booking.numberOfPlayers} players'),
            if (booking.matchGroupId != null)
              _dialogRow(Icons.auto_awesome, 'Auto-matched group'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _dialogRow(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ]),
      );

  // ── Info section ──────────────────────────────────────────────────────────────

  Widget _buildInfoSection(Venue venue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sports & Amenities',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sports Offered',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                        fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: venue.sportsOffered
                      .map((s) => Chip(
                            avatar: const Icon(Icons.sports, size: 14),
                            label: Text(s, style: const TextStyle(fontSize: 12)),
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
                const Divider(height: 20),
                Text('Amenities',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                        fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: venue.amenities
                      .map((a) => Chip(
                            avatar: Icon(Icons.check_circle,
                                size: 14, color: Colors.green.shade600),
                            label: Text(a, style: const TextStyle(fontSize: 12)),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: Colors.green.shade50,
                          ))
                      .toList(),
                ),
                const Divider(height: 20),
                Text('Operating Hours',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                        fontSize: 13)),
                const SizedBox(height: 8),
                ...venue.operatingHours.entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(children: [
                        SizedBox(
                          width: 90,
                          child: Text(e.key.capitalize(),
                              style: const TextStyle(fontSize: 12)),
                        ),
                        Text(
                          '${e.value['open']} – ${e.value['close']}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ]),
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

extension _StringX on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
}
