import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/notification_model.dart';
import '../network/notification_service.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  String _timeAgo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return "now";
    if (diff.inMinutes < 60) return "${diff.inMinutes}m";
    if (diff.inHours < 24) return "${diff.inHours}h";
    return "${diff.inDays}d";
  }

  String _group(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return "TODAY";
    if (diff == 1) return "YESTERDAY";
    return DateFormat('MMM d, yyyy').format(t).toUpperCase();
  }

  ({IconData icon, Color color, Color bg}) _style(String type) {
    switch (type) {
      case 'canceled':
        return (
          icon: Icons.event_busy_outlined,
          color: Colors.red,
          bg: Color(0xFFFFE5E5),
        );
      case 'changed':
        return (
          icon: Icons.edit_calendar_outlined,
          color: Color(0xff2C3A52),
          bg: Color(0xFFF7F8FA),
        );
      default:
        return (
          icon: Icons.event_available_outlined,
          color: Colors.green,
          bg: Color(0xFFDFF3E8),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Notification"),
        actions: [
          StreamBuilder<int>(
            stream: NotificationService.unreadCount(),
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;
              if (count == 0) return SizedBox.shrink();
              return Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0xFFF7F8FA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text("$count New", style: TextStyle(fontSize: 12)),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: NotificationService.notifications(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return Center(child: Text("No notifications yet"));
          }

          final groups = <String, List<NotificationModel>>{};
          for (final n in list) {
            groups.putIfAbsent(_group(n.createdAt), () => []).add(n);
          }

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: NotificationService.markAllAsRead,
                  child: Text(
                    "Mark all as read",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF246BFD),
                    ),
                  ),
                ),
              ),

              for (final entry in groups.entries) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF9AA0A6),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                for (final n in entry.value)
                  Builder(
                    builder: (context) {
                      final s = _style(n.type);
                      return GestureDetector(
                        onTap: () {
                          if (!n.isRead) NotificationService.markAsRead(n.id);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: n.isRead ? Colors.white : Color(0xFFF7F8FA),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Color(0xFFE8EAED)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 12,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: s.bg,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(s.icon, color: s.color, size: 20),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 4,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            n.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),

                                        SizedBox(width: 8),

                                        Text(
                                          _timeAgo(n.createdAt),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF9AA0A6),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      n.body,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF9AA0A6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}
