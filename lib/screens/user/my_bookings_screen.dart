import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';
import '../../models/booking_request.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final bookingService = context.watch<BookingService>();
    final user = authService.currentUser;
    final bookings = bookingService.getUserBookingRequests(user?.id ?? '');

    // Group bookings by status
    final pendingBookings = bookings.where((b) => b.status == BookingStatus.pending).toList();
    final approvedBookings = bookings.where((b) => b.status == BookingStatus.approved).toList();
    final otherBookings = bookings.where((b) => 
      b.status == BookingStatus.rejected || b.status == BookingStatus.cancelled).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'My Bookings',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Stats Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Pending',
                  count: pendingBookings.length,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Approved',
                  count: approvedBookings.length,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Total',
                  count: bookings.length,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Bookings List
        Expanded(
          child: bookings.isEmpty
              ? _buildEmptyState(context)
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    if (pendingBookings.isNotEmpty) ...[
                      _buildSectionTitle(context, 'Pending Requests'),
                      ...pendingBookings.map((booking) => _BookingCard(
                        booking: booking,
                        onTap: () => _showBookingDetails(context, booking),
                      )),
                      const SizedBox(height: 16),
                    ],
                    if (approvedBookings.isNotEmpty) ...[
                      _buildSectionTitle(context, 'Approved Bookings'),
                      ...approvedBookings.map((booking) => _BookingCard(
                        booking: booking,
                        onTap: () => _showBookingDetails(context, booking),
                      )),
                      const SizedBox(height: 16),
                    ],
                    if (otherBookings.isNotEmpty) ...[
                      _buildSectionTitle(context, 'Other'),
                      ...otherBookings.map((booking) => _BookingCard(
                        booking: booking,
                        onTap: () => _showBookingDetails(context, booking),
                      )),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No bookings yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Search for venues and make your first booking!',
            style: TextStyle(color: Colors.grey.shade500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.search),
            label: const Text('Find Venues'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }

  void _showBookingDetails(BuildContext context, BookingRequest booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Status and Title
              Row(
                children: [
                  _buildStatusChip(booking.status, context),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      booking.venueName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Details
              _buildDetailRow(Icons.location_on, 'Location', booking.venueLocation),
              _buildDetailRow(Icons.calendar_today, 'Date', 
                '${booking.date.day}/${booking.date.month}/${booking.date.year}'),
              _buildDetailRow(Icons.access_time, 'Time', booking.timeSlot.format(context)),
              _buildDetailRow(Icons.timer, 'Duration', '${booking.duration} hour${booking.duration > 1 ? 's' : ''}'),
              _buildDetailRow(Icons.sports, 'Sport', booking.sportType),
              _buildDetailRow(Icons.people, 'Players', '${booking.numberOfPlayers}'),

              if (booking.notes != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Notes',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(booking.notes!),
              ],

              const SizedBox(height: 24),

              // Created at
              Text(
                'Requested on ${booking.createdAt.day}/${booking.createdAt.month}/${booking.createdAt.year}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),

              if (booking.respondedAt != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Responded on ${booking.respondedAt!.day}/${booking.respondedAt!.month}/${booking.respondedAt!.year}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],

              const SizedBox(height: 32),

              // Actions
              if (booking.status == BookingStatus.pending)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final bookingService = context.read<BookingService>();
                      bookingService.cancelBookingRequest(booking.id);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Booking request cancelled')),
                      );
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancel Request'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(BookingStatus status, BuildContext context) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case BookingStatus.pending:
        color = Colors.orange;
        label = 'Pending';
        icon = Icons.hourglass_empty;
        break;
      case BookingStatus.approved:
        color = Colors.green;
        label = 'Approved';
        icon = Icons.check_circle;
        break;
      case BookingStatus.rejected:
        color = Colors.red;
        label = 'Rejected';
        icon = Icons.cancel;
        break;
      case BookingStatus.cancelled:
        color = Colors.grey;
        label = 'Cancelled';
        icon = Icons.event_busy;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingRequest booking;
  final VoidCallback onTap;

  const _BookingCard({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getStatusColor(booking.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.sports,
                  color: _getStatusColor(booking.status),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.venueName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${booking.date.day}/${booking.date.month} • ${booking.timeSlot.format(context)}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _buildStatusChip(booking.status, context),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.approved:
        return Colors.green;
      case BookingStatus.rejected:
        return Colors.red;
      case BookingStatus.cancelled:
        return Colors.grey;
    }
  }

  Widget _buildStatusChip(BookingStatus status, BuildContext context) {
    Color color = _getStatusColor(status);
    String label;

    switch (status) {
      case BookingStatus.pending:
        label = 'Pending';
        break;
      case BookingStatus.approved:
        label = 'Approved';
        break;
      case BookingStatus.rejected:
        label = 'Rejected';
        break;
      case BookingStatus.cancelled:
        label = 'Cancelled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}