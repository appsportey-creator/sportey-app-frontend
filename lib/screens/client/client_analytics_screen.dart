import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/booking_service.dart';
import '../../models/booking_request.dart';

class ClientAnalyticsScreen extends StatelessWidget {
  const ClientAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookingService = context.watch<BookingService>();
    final venue = bookingService.venues.first; // For demo, use first venue
    final allRequests = bookingService.getVenueBookingRequests(venue.id);

    // Calculate stats
    final totalBookings = allRequests.length;
    final approvedBookings = allRequests.where((r) => r.status == BookingStatus.approved).length;
    final pendingBookings = allRequests.where((r) => r.status == BookingStatus.pending).length;
    final rejectedBookings = allRequests.where((r) => r.status == BookingStatus.rejected).length;
    final approvalRate = totalBookings > 0 ? (approvedBookings / totalBookings * 100).toStringAsFixed(1) : '0';

    // Group by sport
    final sportCounts = <String, int>{};
    for (final request in allRequests) {
      sportCounts[request.sportType] = (sportCounts[request.sportType] ?? 0) + 1;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Cards
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.event,
                  label: 'Total Bookings',
                  value: '$totalBookings',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.check_circle,
                  label: 'Approved',
                  value: '$approvedBookings',
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.hourglass_empty,
                  label: 'Pending',
                  value: '$pendingBookings',
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.cancel,
                  label: 'Rejected',
                  value: '$rejectedBookings',
                  color: Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Approval Rate
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Approval Rate',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$approvalRate%',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: double.parse(approvalRate) >= 80
                              ? Colors.green
                              : double.parse(approvalRate) >= 50
                                  ? Colors.orange
                                  : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: double.parse(approvalRate) / 100,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      double.parse(approvalRate) >= 80
                          ? Colors.green
                          : double.parse(approvalRate) >= 50
                              ? Colors.orange
                              : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Sports Distribution
          Text(
            'Bookings by Sport',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (sportCounts.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No booking data available yet',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              ),
            )
          else
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sportCounts.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final entry = sportCounts.entries.elementAt(index);
                  final percentage = totalBookings > 0 ? (entry.value / totalBookings * 100) : 0;
                  return ListTile(
                    leading: const Icon(Icons.sports),
                    title: Text(entry.key),
                    trailing: Text(
                      '${entry.value} (${percentage.toStringAsFixed(0)}%)',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getSportColor(entry.key),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 24),

          // Recent Activity
          Text(
            'Recent Activity',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (allRequests.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No recent activity',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              ),
            )
          else
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: allRequests.take(5).length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final request = allRequests[index];
                  return ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _getStatusColor(request.status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.sports,
                        color: _getStatusColor(request.status),
                        size: 20,
                      ),
                    ),
                    title: Text(request.userName),
                    subtitle: Text(
                      '${request.sportType} • ${request.date.day}/${request.date.month}',
                    ),
                    trailing: _buildStatusChip(request.status, context),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Color _getSportColor(String sport) {
    switch (sport.toLowerCase()) {
      case 'badminton':
        return Colors.green;
      case 'tennis':
        return Colors.blue;
      case 'basketball':
        return Colors.orange;
      case 'volleyball':
        return Colors.purple;
      default:
        return Colors.grey;
    }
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

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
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