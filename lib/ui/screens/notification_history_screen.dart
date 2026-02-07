import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expscanner/data/repositories/product_repository.dart';
import 'package:intl/intl.dart';

class NotificationHistoryScreen extends StatelessWidget {
  const NotificationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification History', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Consumer<ProductRepository>(
        builder: (context, repo, _) {
          final expiring = repo.expiringSoonProducts;
          final expired = repo.expiredProducts;
          
          final allAlerts = [
            ...expired.map((p) => {
              'title': 'Expired: ${p.name}',
              'body': 'This item expired on ${DateFormat('MMM dd').format(p.expiryDate)}.',
              'date': DateFormat('MMM dd, yyyy').format(p.expiryDate),
              'isError': true,
            }),
            ...expiring.map((p) => {
              'title': 'Expiring Soon: ${p.name}',
              'body': 'Expires in ${p.daysUntilExpiry} days.',
              'date': DateFormat('MMM dd, yyyy').format(p.expiryDate),
              'isError': false,
            }),
          ];
          
          // Sort slightly by date (mock sort as we don't have notification timestamp, using expiry)
           // In a real app, we'd store the actual notification trigger time.

          if (allAlerts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.notifications_none, size: 64, color: Colors.grey[300]),
                   const SizedBox(height: 16),
                   const Text('No notifications yet', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: allAlerts.length,
            separatorBuilder: (c, i) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notif = allAlerts[index];
              final isError = notif['isError'] as bool;
              
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                leading: CircleAvatar(
                  backgroundColor: isError ? const Color(0xFFFEE2E2) : const Color(0xFFFFF7ED),
                  child: Icon(
                    isError ? Icons.warning_rounded : Icons.access_time_filled, 
                    color: isError ? Colors.red : Colors.orange
                  ),
                ),
                title: Text(notif['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(notif['body'] as String),
                ),
                trailing: Text(
                  notif['date'] as String,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
