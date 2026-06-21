import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/booking_service.dart';
import '../../services/matching_service.dart';
import '../../models/booking_request.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => RequestsScreenState();
}

class RequestsScreenState extends State<RequestsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingService = context.watch<BookingService>();
    final venue = bookingService.venues.first; // For demo, use first venue
    final allRequests = bookingService.getVenueBookingRequests(venue.id);
    
    final pendingRequests = allRequests.where((r) => r.status == BookingStatus.pending).toList();
    final approvedRequests = allRequests.where((r) => r.status == BookingStatus.approved).toList();
    final otherRequests = allRequests.where((r) => 
      r.status == BookingStatus.rejected || r.status == BookingStatus.cancelled).toList();

    return Material(
      type: MaterialType.transparency,
      child: Column(
      children: [
        // Tabs
        TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Pending (${pendingRequests.length})'),
            Tab(text: 'Approved (${approvedRequests.length})'),
            Tab(text: 'Other'),
          ],
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Colors.grey,
        ),

        // Tab Views
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildRequestList(pendingRequests, context, showActions: true),
              _buildRequestList(approvedRequests, context, showActions: false),
              _buildRequestList(otherRequests, context, showActions: false),
            ],
          ),
        ),
      ],
      ),
    );
  }

  Widget _buildRequestList(List<BookingRequest> requests, BuildContext context, {required bool showActions}) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No requests found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check back later for new booking requests',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getStatusColor(request.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.sports,
                color: _getStatusColor(request.status),
              ),
            ),
            title: Text(
              request.userName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${request.sportType} • ${request.date.day}/${request.date.month} • ${request.timeSlot.format(context)}',
            ),
            trailing: showActions ? null : _buildStatusChip(request.status, context),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Venue', request.venueName),
                    _buildDetailRow('Location', request.venueLocation),
                    _buildDetailRow('Date', '${request.date.day}/${request.date.month}/${request.date.year}'),
                    _buildDetailRow('Time', request.timeSlot.format(context)),
                    _buildDetailRow('Duration', '${request.duration} hour${request.duration > 1 ? 's' : ''}'),
                    _buildDetailRow('Players', '${request.numberOfPlayers}'),
                    if (request.notes != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Notes: ${request.notes}',
                        style: TextStyle(color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      'Requested: ${request.createdAt.day}/${request.createdAt.month}/${request.createdAt.year}',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                    if (request.respondedAt != null) ...[
                      Text(
                        'Responded: ${request.respondedAt!.day}/${request.respondedAt!.month}/${request.respondedAt!.year}',
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                      ),
                    ],
                    if (showActions) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                context.read<BookingService>().rejectBookingRequest(request.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Booking request rejected')),
                                );
                              },
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: const Text('Reject', style: TextStyle(color: Colors.red)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                final approved = context
                                    .read<BookingService>()
                                    .approveBookingRequest(request.id);
                                if (approved != null &&
                                    approved.matchGroupId != null) {
                                  context
                                      .read<MatchingService>()
                                      .onBookingApproved(approved);
                                }
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Booking request approved')),
                                );
                              },
                              icon: const Icon(Icons.check),
                              label: const Text('Approve'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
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