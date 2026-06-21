import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/location_zone.dart';
import '../../models/match_group.dart';
import '../../models/player_availability.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../services/matching_service.dart';

class FindGameScreen extends StatefulWidget {
  const FindGameScreen({super.key});

  @override
  State<FindGameScreen> createState() => _FindGameScreenState();
}

class _FindGameScreenState extends State<FindGameScreen> {
  String? _sport;
  int _gameSize = 2;
  DateTime? _date;
  TimeOfDay? _time;
  int _duration = 1;
  final Set<LocationZone> _zones = {};
  bool _submitting = false;

  static const _sports = ['Badminton', 'Tennis', 'Basketball', 'Volleyball', 'Squash'];
  static const _quickTimes = [
    TimeOfDay(hour: 6, minute: 0),
    TimeOfDay(hour: 8, minute: 0),
    TimeOfDay(hour: 10, minute: 0),
    TimeOfDay(hour: 12, minute: 0),
    TimeOfDay(hour: 14, minute: 0),
    TimeOfDay(hour: 16, minute: 0),
    TimeOfDay(hour: 18, minute: 0),
    TimeOfDay(hour: 20, minute: 0),
  ];

  bool get _isCustomTime =>
      _time != null && !_quickTimes.any((t) => t.hour == _time!.hour && t.minute == _time!.minute);

  // ── top-level build ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final matching = context.watch<MatchingService>();
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;
    if (user == null) return const SizedBox.shrink();

    final myGroup = matching.getMyMatchGroup(user.id);
    final myAvail = matching.getMyAvailability(user.id);

    if (myGroup != null) {
      return myGroup.status == MatchGroupStatus.confirmed
          ? _buildConfirmed(myGroup)
          : _buildMatchFound(myGroup);
    }
    if (myAvail != null) {
      return _buildSearching(context, matching, user.id, myAvail);
    }
    return _buildForm(context);
  }

  // ── Form ─────────────────────────────────────────────────────────────────────

  Widget _buildForm(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.tertiary,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find a Game',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tell us when you\'re free and we\'ll find your perfect match',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.sports_tennis, color: Colors.white, size: 40),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Sport
          _sectionLabel('Sport'),
          DropdownButtonFormField<String>(
            initialValue: _sport,
            decoration: const InputDecoration(
              hintText: 'Select a sport',
              prefixIcon: Icon(Icons.sports),
            ),
            items: _sports
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _sport = v),
          ),
          const SizedBox(height: 20),

          // Game size
          _sectionLabel('Game Type'),
          Row(
            children: [
              Expanded(child: _gameSizeCard(2, 'Singles', Icons.person)),
              const SizedBox(width: 12),
              Expanded(child: _gameSizeCard(4, 'Doubles', Icons.group)),
            ],
          ),
          const SizedBox(height: 20),

          // Date
          _sectionLabel('Date'),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_today)),
              child: Text(
                _date == null
                    ? 'Select a date'
                    : DateFormat('EEEE, MMM d, y').format(_date!),
                style: TextStyle(
                  color: _date == null ? Colors.grey.shade600 : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Time
          _sectionLabel('Preferred Start Time'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._quickTimes.map((t) {
                final selected = _time != null &&
                    _time!.hour == t.hour &&
                    _time!.minute == t.minute;
                return ChoiceChip(
                  label: Text(t.format(context)),
                  selected: selected,
                  onSelected: (_) => setState(() => _time = t),
                  selectedColor: Theme.of(context).colorScheme.primaryContainer,
                );
              }),
              ChoiceChip(
                avatar: const Icon(Icons.edit, size: 16),
                label: Text(_isCustomTime ? _time!.format(context) : 'Custom...'),
                selected: _isCustomTime,
                onSelected: (_) => _pickTime(),
                selectedColor: Theme.of(context).colorScheme.primaryContainer,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Duration
          _sectionLabel('Duration: $_duration hour${_duration > 1 ? 's' : ''}'),
          Slider(
            value: _duration.toDouble(),
            min: 1,
            max: 3,
            divisions: 2,
            label: '$_duration hr',
            onChanged: (v) => setState(() => _duration = v.round()),
          ),
          const SizedBox(height: 20),

          // Zones
          _sectionLabel('Location Zones (select all that work for you)'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: LocationZone.values.map((zone) {
              final selected = _zones.contains(zone);
              return FilterChip(
                label: Text(zone.displayName),
                selected: selected,
                onSelected: (val) => setState(() {
                  if (val) {
                    _zones.add(zone);
                  } else {
                    _zones.remove(zone);
                  }
                }),
                selectedColor: Theme.of(context).colorScheme.primaryContainer,
                checkmarkColor: Theme.of(context).colorScheme.primary,
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          // Hint
          _buildHintBox(context),
          const SizedBox(height: 20),

          // Submit
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submitting ? null : () => _submit(context),
              icon: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: Text(_submitting ? 'Searching...' : 'Find a Game'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gameSizeCard(int size, String label, IconData icon) {
    final selected = _gameSize == size;
    return GestureDetector(
      onTap: () => setState(() => _gameSize = size),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade700,
              ),
            ),
            Text(
              '$size players',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHintBox(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.lightbulb_outline, size: 16, color: Colors.blue.shade700),
            const SizedBox(width: 6),
            Text('Quick match tips',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                    fontSize: 13)),
          ]),
          const SizedBox(height: 6),
          Text(
            '• Try Badminton Singles tomorrow afternoon in Downtown or North York\n'
            '• Try Badminton Doubles next Saturday in Scarborough\n'
            '• Try Volleyball Doubles next Sunday in Etobicoke',
            style: TextStyle(fontSize: 12, color: Colors.blue.shade800, height: 1.6),
          ),
        ],
      ),
    );
  }

  // ── Request Submitted ────────────────────────────────────────────────────────

  Widget _buildSearching(BuildContext context, MatchingService matching,
      String userId, PlayerAvailability availability) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade300, width: 3),
            ),
            child: Icon(Icons.check_circle_outline,
                size: 52, color: Colors.green.shade600),
          ),
          const SizedBox(height: 20),
          Text(
            'Request Submitted!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.notifications_active_outlined,
                    color: Colors.blue.shade700, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'We will notify you once your game is booked!',
                    style: TextStyle(
                        color: Colors.blue.shade800,
                        fontWeight: FontWeight.w600,
                        fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Request details card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Request',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                          fontSize: 13)),
                  const SizedBox(height: 14),
                  _detailRow(Icons.sports, 'Sport', availability.sport),
                  _detailRow(
                      Icons.people,
                      'Game Type',
                      availability.gameSize == 2 ? 'Singles (2 players)' : 'Doubles (4 players)'),
                  _detailRow(Icons.calendar_today, 'Date',
                      DateFormat('EEEE, MMM d, y').format(availability.date)),
                  _detailRow(Icons.access_time, 'Start Time',
                      availability.startTime.format(context)),
                  _detailRow(Icons.timelapse, 'Duration',
                      '${availability.duration} hour${availability.duration > 1 ? 's' : ''}'),
                  _detailRow(
                      Icons.location_on,
                      'Zones',
                      availability.zones
                          .map((z) => z.displayName)
                          .join(', ')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          OutlinedButton.icon(
            onPressed: () => matching.cancelAvailability(userId),
            icon: const Icon(Icons.close, color: Colors.red),
            label: const Text('Cancel Request',
                style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // ── Match Found (Booking Pending) ─────────────────────────────────────────────

  Widget _buildMatchFound(MatchGroup group) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.orange.shade200, width: 3),
            ),
            child: Icon(Icons.group, size: 48, color: Colors.orange.shade700),
          ),
          const SizedBox(height: 20),
          Text(
            'Players Matched!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.orange.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Waiting for venue to confirm your booking',
            style: TextStyle(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Details card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailRow(Icons.sports, 'Sport', group.sport),
                  _detailRow(Icons.location_on, 'Zone', group.zone.displayName),
                  _detailRow(
                      Icons.calendar_today,
                      'Date',
                      DateFormat('EEEE, MMM d, y').format(group.date)),
                  _detailRow(
                      Icons.access_time,
                      'Time',
                      '${group.time.hour}:${group.time.minute.toString().padLeft(2, '0')}'),
                  _detailRow(Icons.timelapse, 'Duration',
                      '${group.duration} hour${group.duration > 1 ? 's' : ''}'),
                  if (group.venueName != null)
                    _detailRow(Icons.stadium, 'Venue', group.venueName!),
                  const Divider(height: 24),
                  Text('Your Team',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700)),
                  const SizedBox(height: 8),
                  ...group.playerNames.map((name) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(children: [
                          const Icon(Icons.person, size: 18, color: Colors.green),
                          const SizedBox(width: 8),
                          Text(name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500)),
                        ]),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(children: [
              Icon(Icons.pending_outlined, color: Colors.orange.shade700),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'A booking request has been sent to the venue. You\'ll be notified once it\'s confirmed.',
                  style: TextStyle(color: Colors.orange.shade800, fontSize: 13),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // ── Confirmed ────────────────────────────────────────────────────────────────

  Widget _buildConfirmed(MatchGroup group) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade300, width: 3),
            ),
            child: Icon(Icons.check_circle, size: 48, color: Colors.green.shade600),
          ),
          const SizedBox(height: 20),
          Text(
            'Game Confirmed!',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your game is locked in. See you on the court!',
            style: TextStyle(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.green.shade200, width: 2)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailRow(Icons.sports, 'Sport', group.sport),
                  _detailRow(Icons.stadium, 'Venue', group.venueName ?? 'TBA'),
                  _detailRow(Icons.location_on, 'Zone', group.zone.displayName),
                  _detailRow(
                      Icons.calendar_today,
                      'Date',
                      DateFormat('EEEE, MMM d, y').format(group.date)),
                  _detailRow(
                      Icons.access_time,
                      'Time',
                      '${group.time.hour}:${group.time.minute.toString().padLeft(2, '0')}'),
                  _detailRow(Icons.timelapse, 'Duration',
                      '${group.duration} hour${group.duration > 1 ? 's' : ''}'),
                  const Divider(height: 24),
                  Text('Your Team',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700)),
                  const SizedBox(height: 8),
                  ...group.playerNames.map((name) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(children: [
                          Icon(Icons.check_circle,
                              size: 18, color: Colors.green.shade600),
                          const SizedBox(width: 8),
                          Text(name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500)),
                        ]),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                // Let user find another game by clearing their match group
                // For demo purposes show a message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Looking forward to seeing you on the court!'),
                  ),
                );
              },
              icon: const Icon(Icons.sports),
              label: const Text('Book Another Game'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      );

  Widget _detailRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 10),
          SizedBox(
              width: 70,
              child: Text(label,
                  style: TextStyle(
                      color: Colors.grey.shade600, fontSize: 13))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit(BuildContext context) async {
    if (_sport == null) {
      _showError('Please select a sport');
      return;
    }
    if (_date == null) {
      _showError('Please select a date');
      return;
    }
    if (_time == null) {
      _showError('Please select a start time');
      return;
    }
    if (_zones.isEmpty) {
      _showError('Please select at least one location zone');
      return;
    }

    setState(() => _submitting = true);

    final user = context.read<AuthService>().currentUser!;
    final bookingService = context.read<BookingService>();
    final matchingService = context.read<MatchingService>();

    await matchingService.submitAvailability(
      userId: user.id,
      userName: user.name,
      sport: _sport!,
      zones: _zones.toList(),
      date: _date!,
      startTime: _time!,
      duration: _duration,
      gameSize: _gameSize,
      bookingService: bookingService,
    );

    if (mounted) setState(() => _submitting = false);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }
}
