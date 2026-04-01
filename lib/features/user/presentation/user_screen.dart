import 'package:flutter/material.dart';
import 'package:service/features/auth/presentation/login_screen.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_notification_store.dart';
import 'package:service/features/user/data/user_profile_store.dart';
import 'package:service/features/user/data/user_support_store.dart';
import 'package:service/features/user/presentation/booking_details_screen.dart';
import 'package:service/features/user/presentation/booking_screen.dart';
import 'package:service/features/user/presentation/edit_profile_screen.dart';
import 'package:service/features/user/presentation/notifications_screen.dart';
import 'package:service/features/user/presentation/payment_history_screen.dart';
import 'package:service/features/user/presentation/review_history_screen.dart';
import 'package:service/features/user/presentation/saved_devices_screen.dart';
import 'package:service/features/user/presentation/service_history_screen.dart';
import 'package:service/features/user/presentation/settings_screen.dart';
import 'package:service/features/user/presentation/support_screen.dart';
import 'package:service/features/user/presentation/tracking_screen.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  int _currentIndex = 0;

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        UserBookingStore.instance,
        UserProfileStore.instance,
        UserNotificationStore.instance,
        UserSupportStore.instance,
      ]),
      builder: (context, _) {
        final screens = [
          const _HomeTab(),
          const _BookingsTab(),
          _ProfileTab(onLogout: _logout),
        ];

        return Scaffold(
          extendBody: true,
          drawer: _UserMenuDrawer(
            currentIndex: _currentIndex,
            onSelectTab: (index) {
              Navigator.of(context).pop();
              setState(() {
                _currentIndex = index;
              });
            },
            onLogout: _logout,
          ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              const _DashboardBackground(),
              SafeArea(child: screens[_currentIndex]),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: const Color(0xFF141126).withValues(alpha: 0.92),
                border: Border.all(
                  color: const Color(0xFF6C5EFF).withValues(alpha: 0.22),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: NavigationBar(
                height: 66,
                backgroundColor: Colors.transparent,
                indicatorColor: const Color(0xFF7A5CFF).withValues(alpha: 0.20),
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
                  (states) => TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                selectedIndex: _currentIndex,
                onDestinationSelected: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.receipt_long_outlined),
                    selectedIcon: Icon(Icons.receipt_long_rounded),
                    label: 'Bookings',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final bookings = UserBookingStore.instance.bookings;
    final unreadCount = UserNotificationStore.instance.unreadCount;
    final hasBookings = bookings.isNotEmpty;
    final currentRepair = hasBookings ? UserBookingStore.instance.currentRepair : null;
    final upcomingPickup = hasBookings
        ? bookings.firstWhere(
            (booking) =>
                booking.status == 'Booked' ||
                booking.status == 'Accepted' ||
                booking.status == 'Estimate Sent' ||
                booking.status == 'Estimate Approved' ||
                booking.status == 'Rescheduled',
            orElse: () => currentRepair!,
          )
        : null;
    final recentTicket = UserSupportStore.instance.tickets.isNotEmpty ? UserSupportStore.instance.tickets.first : null;
    final completedBooking = hasBookings
        ? bookings.firstWhere(
            (booking) => booking.status == 'Completed',
            orElse: () => currentRepair!,
          )
        : null;
    final savedDevices = UserProfileStore.instance.savedDevices;

        return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _UserHeader(unreadCount: unreadCount),
          const SizedBox(height: 22),
          const _WelcomeBanner(),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _MiniStatCard(
                  title: 'Unread Alerts',
                  value: '$unreadCount',
                  subtitle: 'Notifications waiting',
                  color: const Color(0xFF76F4FF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStatCard(
                  title: 'Open Tickets',
                  value: '${UserSupportStore.instance.tickets.where((ticket) => ticket.status == 'Open').length}',
                  subtitle: 'Support conversations',
                  color: const Color(0xFFFF85C0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'Quick Actions'),
          const SizedBox(height: 14),
          _QuickActions(
            onBookService: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const BookingScreen(),
                ),
              );
            },
            onSupport: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SupportScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'Upcoming Pickup'),
          const SizedBox(height: 14),
          if (upcomingPickup != null)
            _SummaryCard(
              title: upcomingPickup.device,
              subtitle: '${upcomingPickup.issue} | ${upcomingPickup.slot}',
              caption: upcomingPickup.address,
              accent: const Color(0xFFFF85C0),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BookingDetailsScreen(booking: upcomingPickup),
                  ),
                );
              },
            )
          else
            const _EmptyHomeCard(
              title: 'No upcoming pickup',
              message: 'Create your first booking and it will appear here.',
            ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'Current Repair'),
          const SizedBox(height: 14),
          if (currentRepair != null)
            _TrackingCard(
              booking: currentRepair,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TrackingScreen(booking: currentRepair),
                  ),
                );
              },
            )
          else
            const _EmptyHomeCard(
              title: 'No repair in progress',
              message: 'Your repair status will show here after you place a booking.',
            ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'Recent Ticket Status'),
          const SizedBox(height: 14),
          if (recentTicket != null)
            _SummaryCard(
              title: recentTicket.id,
              subtitle: '${recentTicket.category} | ${recentTicket.status}',
              caption: recentTicket.message,
              accent: const Color(0xFF76F4FF),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SupportScreen(),
                  ),
                );
              },
            ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'Quick Rebook'),
          const SizedBox(height: 14),
          if (completedBooking != null)
            _SummaryCard(
              title: completedBooking.device,
              subtitle: 'Repeat ${completedBooking.issue} service',
              caption: 'Tap to reopen the completed booking and rebook it quickly.',
              accent: const Color(0xFFB14EFF),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BookingDetailsScreen(booking: completedBooking),
                  ),
                );
              },
            )
          else
            const _EmptyHomeCard(
              title: 'No completed booking',
              message: 'Completed services will appear here after your first repair is finished.',
            ),
          if (savedDevices.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(child: _SectionTitle(title: 'Saved Device Shortcuts')),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SavedDevicesScreen(),
                      ),
                    );
                  },
                  child: const Text('Manage'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: savedDevices.map((device) {
                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BookingScreen(
                          initialDevice: device,
                          initialIssue: device.toLowerCase().contains('iphone') ? 'Screen Damage' : 'Battery Drain',
                          initialDescription: 'Quick booking started from saved device $device.',
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: Colors.white.withValues(alpha: 0.05),
                      border: Border.all(color: const Color(0xFFB14EFF).withValues(alpha: 0.22)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.phone_iphone_rounded, color: Color(0xFFFF8CF3), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          device,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookingsTab extends StatefulWidget {
  const _BookingsTab();

  @override
  State<_BookingsTab> createState() => _BookingsTabState();
}

class _BookingsTabState extends State<_BookingsTab> {
  String _query = '';
  String _selectedStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final bookings = UserBookingStore.instance.bookings.where((booking) {
      final matchesStatus = _selectedStatus == 'All' || booking.status == _selectedStatus;
      final matchesQuery = _query.isEmpty ||
          booking.device.toLowerCase().contains(_query.toLowerCase()) ||
          booking.issue.toLowerCase().contains(_query.toLowerCase()) ||
          booking.id.toLowerCase().contains(_query.toLowerCase());
      return matchesStatus && matchesQuery;
    }).toList();
    final activeBookings = bookings
        .where(
          (booking) =>
              booking.status == 'Booked' ||
              booking.status == 'Accepted' ||
              booking.status == 'Estimate Sent' ||
              booking.status == 'Estimate Approved' ||
              booking.status == 'Repairing' ||
              booking.status == 'Rescheduled',
        )
        .toList();
    final serviceHistory = bookings
        .where((booking) => booking.status == 'Completed' || booking.status == 'Cancelled')
        .toList();

    const statuses = [
      'All',
      'Booked',
      'Accepted',
      'Estimate Sent',
      'Estimate Approved',
      'Estimate Rejected',
      'Rejected',
      'Repairing',
      'Completed',
      'Cancelled',
      'Rescheduled',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SimpleHeader(
            title: 'Bookings',
            subtitle: 'See your current and recent service requests.',
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ServiceHistoryScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.history_rounded),
              label: const Text('Full History'),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            onChanged: (value) {
              setState(() {
                _query = value;
              });
            },
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search by device, issue, or booking ID',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF76F4FF)),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: statuses.map((status) {
              final isSelected = status == _selectedStatus;
              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedStatus = status;
                  });
                },
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: isSelected
                        ? const Color(0xFF76F4FF).withValues(alpha: 0.18)
                        : Colors.white.withValues(alpha: 0.06),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF76F4FF)
                          : const Color(0xFF4AA1FF).withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'Filtered Bookings'),
          const SizedBox(height: 14),
          if (bookings.isEmpty)
            const _BookingsEmptyState(),
          if (activeBookings.isNotEmpty) ...[
            const _SectionTitle(title: 'Active Services'),
            const SizedBox(height: 14),
            ...activeBookings.map(
              (booking) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _BookingRow(
                  booking: booking,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BookingDetailsScreen(booking: booking),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
          if (serviceHistory.isNotEmpty) ...[
            const SizedBox(height: 12),
            const _SectionTitle(title: 'Service History'),
            const SizedBox(height: 14),
            ...serviceHistory.map(
              (booking) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _BookingRow(
                  booking: booking,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BookingDetailsScreen(booking: booking),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookingsEmptyState extends StatelessWidget {
  const _BookingsEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: const Color(0xFF6B5DFF).withValues(alpha: 0.18)),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_rounded, size: 42, color: Color(0xFF76F4FF)),
          SizedBox(height: 12),
          Text(
            'No bookings match this view',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8),
          Text(
            'Try a different search or filter, or create a new booking from the home dashboard.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final profile = UserProfileStore.instance;
    final unreadCount = UserNotificationStore.instance.unreadCount;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SimpleHeader(
            title: 'Profile',
            subtitle: 'Manage your account and app preferences.',
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              color: Colors.white.withValues(alpha: 0.05),
            ),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const CircleAvatar(
                      radius: 38,
                      backgroundColor: Color(0xFF2A2152),
                      child: Icon(Icons.person_rounded, color: Colors.white, size: 38),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF7CFFCE),
                        ),
                        child: const Icon(Icons.verified_rounded, color: Color(0xFF111025), size: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  profile.name,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  profile.email,
                  style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  profile.defaultAddress?.address ?? 'No default address set',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF9BA7FF), fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  'Emergency: ${profile.emergencyContact}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _ProfileTile(
            icon: Icons.edit_rounded,
            title: 'Edit Profile',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EditProfileScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.location_on_rounded,
            title: 'Saved Addresses',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EditProfileScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.devices_rounded,
            title: 'Saved Devices',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SavedDevicesScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.settings_suggest_rounded,
            title: 'Settings',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.notifications_active_rounded,
            title: 'Notifications',
            badgeCount: unreadCount,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.star_rounded,
            title: 'Review History',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ReviewHistoryScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.history_rounded,
            title: 'Service History',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ServiceHistoryScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.receipt_long_rounded,
            title: 'Payment History',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PaymentHistoryScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.support_agent_rounded,
            title: 'Support Center',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SupportScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 58,
            child: OutlinedButton.icon(
              onPressed: onLogout,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: const Color(0xFFFF7BC0).withValues(alpha: 0.45)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              icon: const Icon(Icons.logout_rounded, color: Color(0xFFFF9DBA)),
              label: const Text(
                'Logout',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserHeader extends StatelessWidget {
  const _UserHeader({required this.unreadCount});

  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final profile = UserProfileStore.instance;

    return Row(
      children: [
        Builder(
          builder: (context) => IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu_rounded, color: Colors.white),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${profile.name.split(' ').first}',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your service dashboard is ready.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 14),
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Color(0xFF2697FF), Color(0xFFB92DFF)]),
              ),
              child: const Icon(Icons.person_rounded, color: Colors.white),
            ),
            if (unreadCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: const Color(0xFFFF5A85),
                  ),
                  child: Text(
                    '$unreadCount',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SimpleHeader extends StatelessWidget {
  const _SimpleHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Builder(
          builder: (context) => IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu_rounded, color: Colors.white),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UserMenuDrawer extends StatelessWidget {
  const _UserMenuDrawer({
    required this.currentIndex,
    required this.onSelectTab,
    required this.onLogout,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF120D25),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      'assets/images/service logo.jpg',
                      height: 68,
                      width: 68,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'User Menu',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Open the main customer sections from here.',
                    style: TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
                  ),
                ],
              ),
            ),
            _DrawerTile(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: currentIndex == 0,
              onTap: () => onSelectTab(0),
            ),
            _DrawerTile(
              icon: Icons.receipt_long_rounded,
              label: 'Bookings',
              selected: currentIndex == 1,
              onTap: () => onSelectTab(1),
            ),
            _DrawerTile(
              icon: Icons.person_rounded,
              label: 'Profile',
              selected: currentIndex == 2,
              onTap: () => onSelectTab(2),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout_rounded, color: Color(0xFFFF9DBA)),
                  label: const Text('Logout', style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: selected ? const Color(0xFF76F4FF) : Colors.white70),
      title: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: selected,
      selectedTileColor: const Color(0xFF76F4FF).withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: onTap,
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2C1561), Color(0xFF151134)],
        ),
        border: Border.all(color: const Color(0xFF7E65FF)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Device Protected',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Track every repair, pickup, and status update from one place.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.76), height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF76F4FF).withValues(alpha: 0.16),
            ),
            child: const Icon(Icons.phonelink_lock_rounded, color: Color(0xFF76F4FF), size: 38),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onBookService,
    required this.onSupport,
  });

  final VoidCallback onBookService;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.add_box_rounded,
            title: 'Book Service',
            color: const Color(0xFF55B8FF),
            onTap: onBookService,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionTile(
            icon: Icons.local_shipping_rounded,
            title: 'Pickup',
            color: const Color(0xFFFF85C0),
            onTap: onBookService,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionTile(
            icon: Icons.support_agent_rounded,
            title: 'Support',
            color: const Color(0xFF7CFFCE),
            onTap: onSupport,
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white.withValues(alpha: 0.05),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackingCard extends StatelessWidget {
  const _TrackingCard({
    required this.booking,
    required this.onTap,
  });

  final UserBooking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1D1A47), Color(0xFF111025)],
          ),
          border: Border.all(color: const Color(0xFF4AA1FF).withValues(alpha: 0.38)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF2697FF).withValues(alpha: 0.18),
                  ),
                  child: const Icon(Icons.build_circle_outlined, color: Color(0xFF76F4FF)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.device,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        booking.description,
                        style: const TextStyle(color: Color(0xFFCAD2FF), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                _StatusChip(label: booking.status),
              ],
            ),
            const SizedBox(height: 20),
            const _ProgressLine(),
            const SizedBox(height: 10),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Booked', style: _smallLabel),
                Text('Repairing', style: _smallLabel),
                Text('Ready', style: _smallLabel),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingRow extends StatelessWidget {
  const _BookingRow({
    required this.booking,
    required this.onTap,
  });

  final UserBooking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white.withValues(alpha: 0.05),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: const Color(0xFFB92DFF).withValues(alpha: 0.18),
              ),
              child: const Icon(Icons.receipt_long_rounded, color: Color(0xFFFF8CF3)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.device,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${booking.issue} | ${booking.slot}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  booking.amount,
                  style: const TextStyle(color: Color(0xFF76F4FF), fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                _StatusChip(label: booking.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    this.badgeCount = 0,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final int badgeCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white.withValues(alpha: 0.05),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF76F4FF)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
            if (badgeCount > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: const Color(0xFFFF5A85),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 10),
            ],
            const Icon(Icons.chevron_right_rounded, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Color(0xFFD5DAFF), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _EmptyHomeCard extends StatelessWidget {
  const _EmptyHomeCard({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(
          color: const Color(0xFF6C5EFF).withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
              color: Color(0xFFD5DAFF),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.subtitle,
    required this.caption,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String caption;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.white.withValues(alpha: 0.05),
          border: Border.all(color: accent.withValues(alpha: 0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: accent),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(color: accent, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              caption,
              style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final color = switch (label) {
      'Completed' => const Color(0xFF8AFFBF),
      'Rejected' || 'Cancelled' => const Color(0xFFFF9DBA),
      'Estimate Sent' => const Color(0xFFFFC15A),
      'Estimate Approved' => const Color(0xFF7CFFCE),
      'Accepted' || 'Repairing' => const Color(0xFF76F4FF),
      _ => const Color(0xFF76F4FF),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.14),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        final isActive = index < 2;
        return Expanded(
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? const Color(0xFF76F4FF) : Colors.white24,
                ),
              ),
              if (index < 2)
                Expanded(
                  child: Container(
                    height: 4,
                    color: isActive ? const Color(0xFF76F4FF) : Colors.white24,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

const _smallLabel = TextStyle(color: Color(0xFFD5DAFF), fontSize: 12);

class _DashboardBackground extends StatelessWidget {
  const _DashboardBackground();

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
