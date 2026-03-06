import 'package:flutter/material.dart';
import 'package:pringstour/services/notification_service.dart';
import 'package:pringstour/services/user_service.dart';
import 'notification_detail_screen.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final userId = await UserService.getCurrentUserId();
      if (userId == null) throw Exception('User not logged in');

      final response = await NotificationService.getUserNotifications(userId);
      if (response['success'] == true && mounted) {
        setState(() {
          _notifications =
              List<Map<String, dynamic>>.from(response['data'] ?? []);
          _unreadCount = response['unreadCount'] ?? 0;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _markAsRead(int notificationId, int index) async {
    try {
      await NotificationService.markAsRead(notificationId);
      setState(() {
        _notifications[index]['is_read'] = 1;
        if (_unreadCount > 0) _unreadCount--;
      });
    } catch (_) {}
  }

  Future<void> _markAllAsRead() async {
    try {
      final userId = await UserService.getCurrentUserId();
      if (userId == null) return;
      await NotificationService.markAllAsRead(userId);
      setState(() {
        for (var notif in _notifications) {
          notif['is_read'] = 1;
        }
        _unreadCount = 0;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Semua notifikasi telah dibaca'),
              backgroundColor: Colors.green),
        );
      }
    } catch (_) {}
  }

  void _openDetail(Map<String, dynamic> notif, int index) {
    final isUnread = notif['is_read'] == 0;
    if (isUnread) {
      _markAsRead(notif['id'], index);
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationDetailScreen(notification: notif),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Notifikasi',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: Text(
                'Baca Semua',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Header strip
          Container(
            width: double.infinity,
            color: const Color(0xFFC62828),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pusat Notifikasi',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _unreadCount > 0
                          ? '$_unreadCount pesan belum dibaca'
                          : 'Semua sudah dibaca',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 13),
                    ),
                  ],
                ),
                if (_unreadCount > 0)
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$_unreadCount',
                        style: const TextStyle(
                            color: Color(0xFFC62828),
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFC62828)))
                : _notifications.isEmpty
                    ? _buildEmpty()
                    : RefreshIndicator(
                        onRefresh: _loadNotifications,
                        color: const Color(0xFFC62828),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          itemCount: _notifications.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final notif = _notifications[index];
                            return _buildCard(notif, index);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> notif, int index) {
    final isUnread = notif['is_read'] == 0;
    final title = notif['title'] ?? '';
    final message = notif['message'] ?? '';
    final createdAt = notif['created_at'] ?? '';

    return GestureDetector(
      onTap: () => _openDetail(notif, index),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isUnread
              ? Border.all(
                  color: const Color(0xFFC62828).withValues(alpha: 0.3))
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon container
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _getIconBgColor(title),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(_getIcon(title),
                    color: _getIconColor(title), size: 22),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (isUnread)
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(right: 6, top: 1),
                            decoration: const BoxDecoration(
                              color: Color(0xFFC62828),
                              shape: BoxShape.circle,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  isUnread ? FontWeight.bold : FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(createdAt),
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined,
              size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('Belum ada notifikasi',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF444444))),
          const SizedBox(height: 8),
          Text('Notifikasi akan muncul di sini',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
        ],
      ),
    );
  }

  IconData _getIcon(String title) {
    final t = title.toLowerCase();
    if (t.contains('delay') ||
        t.contains('flight') ||
        t.contains('penerbangan')) {
      return Icons.flight;
    } else if (t.contains('promo') ||
        t.contains('offer') ||
        t.contains('special')) {
      return Icons.local_offer;
    } else if (t.contains('booking') ||
        t.contains('confirmed') ||
        t.contains('pesan')) {
      return Icons.check_circle;
    } else if (t.contains('gate') || t.contains('change')) {
      return Icons.door_front_door;
    }
    return Icons.notifications;
  }

  Color _getIconColor(String title) {
    final t = title.toLowerCase();
    if (t.contains('delay') || t.contains('flight')) return Colors.white;
    if (t.contains('promo') || t.contains('offer')) return Colors.white;
    if (t.contains('booking') || t.contains('confirmed')) return Colors.white;
    if (t.contains('gate') || t.contains('change')) return Colors.white;
    return Colors.white;
  }

  Color _getIconBgColor(String title) {
    final t = title.toLowerCase();
    if (t.contains('delay') || t.contains('flight')) {
      return const Color(0xFFC62828);
    } else if (t.contains('promo') || t.contains('offer')) {
      return Colors.blue;
    } else if (t.contains('booking') || t.contains('confirmed')) {
      return Colors.green;
    } else if (t.contains('gate') || t.contains('change')) {
      return Colors.orange;
    }
    return Colors.grey;
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inDays == 0) {
        return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      } else if (diff.inDays == 1) {
        return 'Kemarin';
      } else if (diff.inDays < 7) {
        return '${diff.inDays} hari lalu';
      } else {
        const months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'Mei',
          'Jun',
          'Jul',
          'Agu',
          'Sep',
          'Okt',
          'Nov',
          'Des'
        ];
        return '${dt.day} ${months[dt.month - 1]}';
      }
    } catch (_) {
      return dateStr;
    }
  }
}
