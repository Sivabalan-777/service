import 'package:flutter/material.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_notification_store.dart';
import 'package:service/features/user/data/user_support_store.dart';
import 'package:service/features/user/presentation/booking_details_screen.dart';
import 'package:service/features/user/presentation/invoice_screen.dart';
import 'package:service/features/user/presentation/support_ticket_detail_screen.dart';
import 'package:service/features/user/presentation/tracking_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  Future<void> _openNotification(BuildContext context, UserNotification item) async {
    await UserNotificationStore.instance.markAsRead(item.id);
    if (!context.mounted) return;

    if (item.targetType == 'booking' && item.targetId != null) {
      final booking = UserBookingStore.instance.bookingById(item.targetId!);
      if (booking != null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BookingDetailsScreen(booking: booking),
          ),
        );
      }
      return;
    }

    if (item.targetType == 'tracking' && item.targetId != null) {
      final booking = UserBookingStore.instance.bookingById(item.targetId!);
      if (booking != null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TrackingScreen(booking: booking),
          ),
        );
      }
      return;
    }

    if (item.targetType == 'invoice' && item.targetId != null) {
      final booking = UserBookingStore.instance.bookingById(item.targetId!);
      if (booking != null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => InvoiceScreen(booking: booking),
          ),
        );
      }
      return;
    }

    if (item.targetType == 'ticket' && item.targetId != null) {
      final ticket = UserSupportStore.instance.ticketById(item.targetId!);
      if (ticket != null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SupportTicketDetailScreen(ticket: ticket),
          ),
        );
      }
    }
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Booking':
        return Icons.receipt_long_rounded;
      case 'Payment':
        return Icons.account_balance_wallet_rounded;
      case 'Support':
        return Icons.support_agent_rounded;
      case 'Service':
      case 'Tracking':
        return Icons.local_shipping_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: UserNotificationStore.instance,
      builder: (context, _) {
        final notifications = UserNotificationStore.instance.notifications;
        final grouped = <String, List<UserNotification>>{};
        for (final notification in notifications) {
          grouped.putIfAbsent(notification.category, () => []).add(notification);
        }

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const _NotificationsBackground(),
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Notifications',
                              style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              UserNotificationStore.instance.clearReadNotifications();
                            },
                            child: const Text('Clear read'),
                          ),
                          TextButton(
                            onPressed: () {
                              UserNotificationStore.instance.markAllAsRead();
                            },
                            child: const Text('Mark all read'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${UserNotificationStore.instance.unreadCount} unread updates',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
                      ),
                      const SizedBox(height: 20),
                      if (notifications.isEmpty)
                        const _NotificationsEmptyState()
                      else
                        ...grouped.entries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ...entry.value.map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: InkWell(
                                      onTap: () {
                                        _openNotification(context, item);
                                      },
                                      borderRadius: BorderRadius.circular(22),
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(22),
                                          color: item.isRead
                                              ? Colors.white.withValues(alpha: 0.05)
                                              : const Color(0xFF76F4FF).withValues(alpha: 0.10),
                                          border: Border.all(
                                            color: item.isRead
                                                ? Colors.white.withValues(alpha: 0.08)
                                                : const Color(0xFF76F4FF).withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 42,
                                              height: 42,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(14),
                                                color: const Color(0xFF76F4FF).withValues(alpha: 0.12),
                                              ),
                                              child: Icon(_iconForCategory(item.category), color: const Color(0xFF76F4FF)),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          item.title,
                                                          style: const TextStyle(
                                                            color: Colors.white,
                                                            fontWeight: FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                      if (!item.isRead)
                                                        Container(
                                                          width: 10,
                                                          height: 10,
                                                          decoration: const BoxDecoration(
                                                            shape: BoxShape.circle,
                                                            color: Color(0xFF76F4FF),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    item.message,
                                                    style: TextStyle(
                                                      color: Colors.white.withValues(alpha: 0.72),
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        item.timeLabel,
                                                        style: TextStyle(
                                                          color: Colors.white.withValues(alpha: 0.55),
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      const Spacer(),
                                                      IconButton(
                                                        onPressed: () {
                                                          UserNotificationStore.instance.deleteNotification(item.id);
                                                        },
                                                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.white54),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationsEmptyState extends StatelessWidget {
  const _NotificationsEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: const Column(
        children: [
          Icon(Icons.notifications_off_rounded, size: 42, color: Color(0xFF76F4FF)),
          SizedBox(height: 12),
          Text(
            'All caught up',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8),
          Text(
            'New booking, payment, and support updates will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _NotificationsBackground extends StatelessWidget {
  const _NotificationsBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.85, -0.95),
          radius: 1.45,
          colors: [Color(0xFF1C0E3D), Color(0xFF09061A)],
        ),
      ),
    );
  }
}
