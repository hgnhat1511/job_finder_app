import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/notification_item.dart';
import 'package:job_finder_app/notification_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class NotificationsPage extends StatefulWidget {
  final String title;
  const NotificationsPage({super.key, required this.title});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String? _memberId;
  bool _isLoading = true;
  bool _unreadOnly = false;
  List<AppNotification> _items = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final String? mid = await SessionHelper.memberId;
    List<AppNotification> list = [];
    if (mid != null) {
      list = await NotificationRepository.getByRecipient(
        mid,
        unreadOnly: _unreadOnly,
      );
    }
    if (!mounted) return;
    setState(() {
      _memberId = mid;
      _items = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int unreadCount = _items.where((e) => !e.isRead).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (_memberId != null && unreadCount > 0)
            TextButton.icon(
              onPressed: _onMarkAllRead,
              icon: const Icon(Icons.done_all, size: 18),
              label: const Text('Đọc tất cả'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _memberId == null
              ? const Center(child: Text('Vui lòng đăng nhập để xem thông báo.'))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Tất cả'),
                            selected: !_unreadOnly,
                            onSelected: (_) {
                              setState(() => _unreadOnly = false);
                              _loadNotifications();
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Chưa đọc'),
                            selected: _unreadOnly,
                            onSelected: (_) {
                              setState(() => _unreadOnly = true);
                              _loadNotifications();
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _items.isEmpty
                          ? Center(
                              child: Text(
                                _unreadOnly
                                    ? 'Không có thông báo chưa đọc.'
                                    : 'Chưa có thông báo nào.',
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadNotifications,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(12),
                                itemCount: _items.length,
                                itemBuilder: (context, index) =>
                                    _buildNotificationCard(_items[index]),
                              ),
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildNotificationCard(AppNotification item) {
    final _NotifStyle style = _styleForType(item.type);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: item.isRead ? null : Colors.blue.shade50.withAlpha(110),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: style.color.withAlpha(32),
          child: Icon(style.icon, color: style.color),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                item.title,
                style: TextStyle(
                  fontWeight: item.isRead ? FontWeight.w500 : FontWeight.bold,
                ),
              ),
            ),
            if (!item.isRead)
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.message),
              if (item.createdAt != null && item.createdAt!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.createdAt!,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        ),
        trailing: IconButton(
          tooltip: 'Xóa thông báo',
          icon: const Icon(Icons.delete_outline, size: 20),
          onPressed: () => _onDelete(item),
        ),
        onTap: () => _onTapNotification(item),
      ),
    );
  }

  _NotifStyle _styleForType(String type) {
    switch (type) {
      case 'interview':
        return _NotifStyle(Icons.event_available, Colors.purple);
      case 'response_accept':
        return _NotifStyle(Icons.check_circle, Colors.green.shade700);
      case 'response_decline':
        return _NotifStyle(Icons.cancel, Colors.red);
      case 'response_reschedule':
        return _NotifStyle(Icons.schedule, Colors.orange.shade800);
      case 'application':
        return _NotifStyle(Icons.assignment_ind, Colors.blue.shade700);
      case 'job_status':
        return _NotifStyle(Icons.fact_check, Colors.teal);
      default:
        return _NotifStyle(Icons.notifications, Colors.blueGrey);
    }
  }

  Future<void> _onTapNotification(AppNotification item) async {
    if (item.id != null && !item.isRead) {
      await NotificationRepository.markAsRead(item.id!);
    }
    if (!mounted) return;
    final String? route = item.targetRoute;
    if (route != null && route.isNotEmpty) {
      await Navigator.pushNamed(
        context,
        route,
        arguments: (route == '/details' || route == '/employer_applications')
            ? item.relatedJobId
            : null,
      );
    }
    await _loadNotifications();
  }

  Future<void> _onMarkAllRead() async {
    if (_memberId == null) return;
    await NotificationRepository.markAllAsRead(_memberId!);
    if (!mounted) return;
    showMessage(context, 'Đã đánh dấu tất cả thông báo là đã đọc');
    await _loadNotifications();
  }

  Future<void> _onDelete(AppNotification item) async {
    if (item.id == null) return;
    await NotificationRepository.delete(item.id!);
    if (!mounted) return;
    await _loadNotifications();
  }
}

class _NotifStyle {
  final IconData icon;
  final Color color;
  _NotifStyle(this.icon, this.color);
}
