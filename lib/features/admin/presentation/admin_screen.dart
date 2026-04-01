import 'package:flutter/material.dart';
import 'package:service/features/admin/presentation/admin_alerts_screen.dart';
import 'package:service/features/admin/presentation/admin_analytics_screen.dart';
import 'package:service/features/admin/presentation/admin_booking_detail_screen.dart';
import 'package:service/features/admin/presentation/admin_customers_screen.dart';
import 'package:service/features/admin/presentation/admin_settings_screen.dart';
import 'package:service/features/admin/presentation/admin_support_detail_screen.dart';
import 'package:service/features/admin/presentation/admin_technicians_screen.dart';
import 'package:service/features/auth/presentation/login_screen.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_notification_store.dart';
import 'package:service/features/user/data/user_support_store.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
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
        UserSupportStore.instance,
        UserNotificationStore.instance,
      ]),
      builder: (context, _) {
        final screens = [
          _AdminOverviewTab(onLogout: _logout),
          const _AdminBookingsTab(),
          const _AdminTeamTab(),
          const _AdminSupportTab(),
        ];

        return Scaffold(
          extendBody: true,
          drawer: _AdminMenuDrawer(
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
              const _AdminBackground(),
              SafeArea(child: screens[_currentIndex]),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: const Color(0xFF181021).withValues(alpha: 0.94),
                border: Border.all(color: const Color(0xFFFF5E8A).withValues(alpha: 0.18)),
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
                indicatorColor: const Color(0xFFFF5E8A).withValues(alpha: 0.18),
                labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
                  (states) => TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                selectedIndex: _currentIndex,
                onDestinationSelected: (value) {
                  setState(() {
                    _currentIndex = value;
                  });
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.space_dashboard_outlined),
                    selectedIcon: Icon(Icons.space_dashboard_rounded),
                    label: 'Overview',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.assignment_outlined),
                    selectedIcon: Icon(Icons.assignment_rounded),
                    label: 'Bookings',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.groups_outlined),
                    selectedIcon: Icon(Icons.groups_rounded),
                    label: 'Team',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.support_agent_outlined),
                    selectedIcon: Icon(Icons.support_agent_rounded),
                    label: 'Support',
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

class _AdminOverviewTab extends StatelessWidget {
  const _AdminOverviewTab({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final bookings = UserBookingStore.instance.bookings;
    final openTickets = UserSupportStore.instance.tickets.where((ticket) => ticket.status == 'Open').length;
    final activeJobs = bookings
        .where((booking) => booking.status == 'Booked' || booking.status == 'Repairing' || booking.status == 'Rescheduled')
        .length;
    final paidRevenue = bookings
        .where((booking) => booking.isPaid)
        .fold<int>(0, (sum, item) => sum + _parseAmount(item.amount));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AdminHeader(onLogout: onLogout),
          const SizedBox(height: 22),
          _AdminBanner(
            activeJobs: activeJobs,
            openTickets: openTickets,
          ),
          const SizedBox(height: 20),
          const _TitleRow(title: 'Overview'),
          const SizedBox(height: 14),
          _StatsGrid(
            bookingsCount: bookings.length,
            revenue: paidRevenue,
            pendingCount: activeJobs,
            onlineTechs: 8,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AdminAnalyticsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.insights_rounded),
                  label: const Text('Analytics'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AdminCustomersScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.people_alt_rounded),
                  label: const Text('Customers'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _TitleRow(title: 'Today\'s Highlights'),
          const SizedBox(height: 14),
          _InsightStrip(
            title: 'Unread Notifications',
            subtitle: '${UserNotificationStore.instance.unreadCount} service alerts need admin attention.',
            accent: const Color(0xFF77F3FF),
            icon: Icons.notifications_active_rounded,
          ),
          const SizedBox(height: 12),
          _InsightStrip(
            title: 'Support Load',
            subtitle: '$openTickets open tickets are waiting for action from the service desk.',
            accent: const Color(0xFFFF85C0),
            icon: Icons.support_agent_rounded,
          ),
          const SizedBox(height: 20),
          const _TitleRow(title: 'Live Queue'),
          const SizedBox(height: 14),
          const _QueueList(),
        ],
      ),
    );
  }
}

class _AdminBookingsTab extends StatefulWidget {
  const _AdminBookingsTab();

  @override
  State<_AdminBookingsTab> createState() => _AdminBookingsTabState();
}

class _AdminBookingsTabState extends State<_AdminBookingsTab> {
  String _query = '';
  String _selectedStatus = 'All';

  Future<void> _acceptOrder(UserBooking booking) async {
    await UserBookingStore.instance.acceptOrder(
      booking.id,
      latestUpdate: 'Admin accepted the order from the bookings queue.',
    );
    await UserNotificationStore.instance.addNotification(
      title: 'Order Accepted',
      message: '${booking.id} was accepted by admin.',
      category: 'Booking',
      targetType: 'booking',
      targetId: booking.id,
    );
  }

  Future<void> _rejectOrder(UserBooking booking) async {
    await UserBookingStore.instance.rejectOrder(
      booking.id,
      latestUpdate: 'Admin rejected the order from the bookings queue.',
    );
    await UserNotificationStore.instance.addNotification(
      title: 'Order Rejected',
      message: '${booking.id} was rejected by admin.',
      category: 'Booking',
      targetType: 'booking',
      targetId: booking.id,
    );
  }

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

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SimpleAdminHeader(
            title: 'Bookings Queue',
            subtitle: 'Track every active, completed, and cancelled service request.',
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (value) {
              setState(() {
                _query = value;
              });
            },
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search booking ID, device, or issue',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFFF85C0)),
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
            children: const [
              'All',
              'Booked',
              'Accepted',
              'Estimate Sent',
              'Estimate Approved',
              'Rejected',
              'Repairing',
              'Completed',
              'Cancelled',
              'Rescheduled',
            ].map((status) {
              return status;
            }).map((status) {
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
                        ? const Color(0xFFFF85C0).withValues(alpha: 0.18)
                        : Colors.white.withValues(alpha: 0.06),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF85C0)
                          : const Color(0xFFFF85C0).withValues(alpha: 0.18),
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
          if (bookings.isEmpty)
            const _AdminEmptyState(
              title: 'No bookings in this view',
              message: 'Try a different filter or search term to find the booking queue you need.',
              icon: Icons.assignment_late_rounded,
            )
          else
          ...bookings.map(
            (booking) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: Colors.white.withValues(alpha: 0.05),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${booking.id} | ${booking.device}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                        _StageChip(stage: booking.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${booking.issue} | ${booking.serviceMode}',
                      style: const TextStyle(color: Color(0xFFD5DAFF)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Technician: ${booking.technician}',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      booking.latestUpdate,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.62), height: 1.35),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: booking.status == 'Rejected' ? null : () => _acceptOrder(booking),
                            child: const Text('Accept'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _rejectOrder(booking),
                            child: const Text('Reject'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AdminBookingDetailScreen(bookingId: booking.id),
                            ),
                          );
                        },
                        child: const Text('Open Control'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTeamTab extends StatelessWidget {
  const _AdminTeamTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _SimpleAdminHeader(
            title: 'Team Monitoring',
            subtitle: 'Watch technician workload, dispatch progress, and repair readiness.',
          ),
          SizedBox(height: 20),
          _AdminRouteCard(
            title: 'Open Technician Management',
            subtitle: 'View availability, utilization, and quick assignment actions for the whole field team.',
            icon: Icons.engineering_rounded,
            target: AdminTechniciansScreen(),
          ),
          SizedBox(height: 20),
          _TechnicianPanel(),
          SizedBox(height: 20),
          _TitleRow(title: 'Technician Capacity'),
          SizedBox(height: 14),
          _CapacityCard(
            name: 'Rahul Sharma',
            jobs: '3 active jobs',
            status: 'Pickup route active',
            utilization: 0.78,
          ),
          SizedBox(height: 12),
          _CapacityCard(
            name: 'Anita Verma',
            jobs: '2 active jobs',
            status: 'Bench repair in progress',
            utilization: 0.62,
          ),
          SizedBox(height: 12),
          _CapacityCard(
            name: 'Vikram Joshi',
            jobs: '1 active job',
            status: 'Ready for delivery handoff',
            utilization: 0.44,
          ),
        ],
      ),
    );
  }
}

class _AdminSupportTab extends StatefulWidget {
  const _AdminSupportTab();

  @override
  State<_AdminSupportTab> createState() => _AdminSupportTabState();
}

class _AdminSupportTabState extends State<_AdminSupportTab> {
  String _selectedStatus = 'All';
  String _selectedPriority = 'All';

  @override
  Widget build(BuildContext context) {
    final tickets = UserSupportStore.instance.tickets.where((ticket) {
      final matchesStatus = _selectedStatus == 'All' || ticket.status == _selectedStatus;
      final matchesPriority = _selectedPriority == 'All' || ticket.priority == _selectedPriority;
      return matchesStatus && matchesPriority;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SimpleAdminHeader(
            title: 'Support Oversight',
            subtitle: 'Review ticket priority, customer replies, and issue load in one place.',
          ),
          const SizedBox(height: 20),
          const _AdminRouteCard(
            title: 'Open Customer Management',
            subtitle: 'Browse service history and customer-side context from the admin console.',
            icon: Icons.people_alt_rounded,
            target: AdminCustomersScreen(),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const ['All', 'Open', 'Closed'].map((status) {
              return status;
            }).map((status) {
              final isSelected = status == _selectedStatus;
              return ChoiceChip(
                label: Text(status),
                selected: isSelected,
                onSelected: (_) {
                  setState(() {
                    _selectedStatus = status;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const ['All', 'Low', 'Medium', 'High'].map((priority) {
              return priority;
            }).map((priority) {
              final isSelected = priority == _selectedPriority;
              return ChoiceChip(
                label: Text(priority),
                selected: isSelected,
                onSelected: (_) {
                  setState(() {
                    _selectedPriority = priority;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          if (tickets.isEmpty)
            const _AdminEmptyState(
              title: 'No tickets in this view',
              message: 'Adjust the priority or status filter to review more support work.',
              icon: Icons.support_agent_rounded,
            )
          else
          ...tickets.map(
            (ticket) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: Colors.white.withValues(alpha: 0.05),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${ticket.id} | ${ticket.category}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                        _PriorityBadge(priority: ticket.priority),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${ticket.bookingId} | ${ticket.status}',
                      style: const TextStyle(color: Color(0xFF77F3FF)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ticket.message,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.72), height: 1.35),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AdminSupportDetailScreen(ticketId: ticket.id),
                                ),
                              );
                            },
                            child: const Text('Send Reply'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AdminSupportDetailScreen(ticketId: ticket.id),
                                ),
                              );
                            },
                            child: Text(ticket.status == 'Closed' ? 'Reopen Ticket' : 'Close Ticket'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Builder(
              builder: (context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu_rounded, color: Colors.white),
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AdminAlertsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.notifications_active_rounded, color: Colors.white),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Color(0xFFFF9748), Color(0xFFFF4B94)]),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              color: const Color(0xFF1E1220),
              onSelected: (value) {
                if (value == 'settings') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AdminSettingsScreen(),
                    ),
                  );
                  return;
                }
                if (value == 'logout') {
                  onLogout();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'settings',
                  child: Text('Settings', style: TextStyle(color: Colors.white)),
                ),
                PopupMenuItem<String>(
                  value: 'logout',
                  child: Text('Logout', style: TextStyle(color: Colors.white)),
                ),
              ],
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Admin Panel',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'Monitor bookings, teams, and revenue.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 14),
        ),
      ],
    );
  }
}

class _SimpleAdminHeader extends StatelessWidget {
  const _SimpleAdminHeader({
    required this.title,
    required this.subtitle,
  });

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
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.74), height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdminMenuDrawer extends StatelessWidget {
  const _AdminMenuDrawer({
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
      backgroundColor: const Color(0xFF190B18),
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
                    'Admin Menu',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Move between the main admin sections from here.',
                    style: TextStyle(color: Color(0xFFF9D8E7), height: 1.35),
                  ),
                ],
              ),
            ),
            _AdminDrawerTile(
              icon: Icons.space_dashboard_rounded,
              label: 'Overview',
              selected: currentIndex == 0,
              onTap: () => onSelectTab(0),
            ),
            _AdminDrawerTile(
              icon: Icons.assignment_rounded,
              label: 'Bookings',
              selected: currentIndex == 1,
              onTap: () => onSelectTab(1),
            ),
            _AdminDrawerTile(
              icon: Icons.groups_rounded,
              label: 'Team',
              selected: currentIndex == 2,
              onTap: () => onSelectTab(2),
            ),
            _AdminDrawerTile(
              icon: Icons.support_agent_rounded,
              label: 'Support',
              selected: currentIndex == 3,
              onTap: () => onSelectTab(3),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout_rounded, color: Color(0xFFFFB1C5)),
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

class _AdminDrawerTile extends StatelessWidget {
  const _AdminDrawerTile({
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
      leading: Icon(icon, color: selected ? const Color(0xFFFF85C0) : Colors.white70),
      title: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: selected,
      selectedTileColor: const Color(0xFFFF85C0).withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: onTap,
    );
  }
}

class _AdminBanner extends StatelessWidget {
  const _AdminBanner({
    required this.activeJobs,
    required this.openTickets,
  });

  final int activeJobs;
  final int openTickets;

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
          colors: [Color(0xFF54112A), Color(0xFF1A122D)],
        ),
        border: Border.all(color: const Color(0xFFFF5E8A).withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Operations Healthy',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  '$activeJobs active jobs and $openTickets support threads are moving through the service pipeline.',
                  style: const TextStyle(color: Color(0xFFF9D8E7), height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFFC15A).withValues(alpha: 0.14),
            ),
            child: const Icon(Icons.insights_rounded, color: Color(0xFFFFC15A), size: 40),
          ),
        ],
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
    );
  }
}

class _AdminRouteCard extends StatelessWidget {
  const _AdminRouteCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.target,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget target;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => target,
          ),
        );
      },
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white.withValues(alpha: 0.05),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: const Color(0xFFFF5E8A).withValues(alpha: 0.16),
              ),
              child: Icon(icon, color: const Color(0xFFFF85C0)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.72), height: 1.35),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}

class _AdminEmptyState extends StatelessWidget {
  const _AdminEmptyState({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: const Color(0xFFFF85C0)),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFD5DAFF), height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.bookingsCount,
    required this.revenue,
    required this.pendingCount,
    required this.onlineTechs,
  });

  final int bookingsCount;
  final int revenue;
  final int pendingCount;
  final int onlineTechs;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Bookings',
                value: '$bookingsCount',
                icon: Icons.calendar_month_rounded,
                color: const Color(0xFF77F3FF),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Revenue',
                value: 'Rs ${revenue}k',
                icon: Icons.payments_rounded,
                color: const Color(0xFFFFC15A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Pending',
                value: '$pendingCount',
                icon: Icons.pending_actions_rounded,
                color: const Color(0xFFFF7BC0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Online Techs',
                value: '$onlineTechs',
                icon: Icons.engineering_rounded,
                color: const Color(0xFF8AFFBF),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _InsightStrip extends StatelessWidget {
  const _InsightStrip({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: accent.withValues(alpha: 0.14),
            ),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.72), height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TechnicianPanel extends StatelessWidget {
  const _TechnicianPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,

          end: Alignment.bottomRight,
          colors: [Color(0xFF1D1A47), Color(0xFF111025)],
        ),
      ),
      child: const Column(
        children: [
          _TechnicianRow(name: 'Rahul', status: 'On Pickup', progress: 0.8),
          SizedBox(height: 14),
          _TechnicianRow(name: 'Anita', status: 'Repairing', progress: 0.55),
          SizedBox(height: 14),
          _TechnicianRow(name: 'Vikram', status: 'Ready for Delivery', progress: 0.95),
        ],
      ),
    );
  }
}

class _TechnicianRow extends StatelessWidget {
  const _TechnicianRow({
    required this.name,
    required this.status,
    required this.progress,
  });

  final String name;
  final String status;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFF8CF3).withValues(alpha: 0.18),
          ),
          child: const Icon(Icons.person_rounded, color: Color(0xFFFF8CF3)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                status,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 13),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 96,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFC15A)),
            ),
          ),
        ),
      ],
    );
  }
}

class _CapacityCard extends StatelessWidget {
  const _CapacityCard({
    required this.name,
    required this.jobs,
    required this.status,
    required this.utilization,
  });

  final String name;
  final String jobs;
  final String status;
  final double utilization;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              Text(
                jobs,
                style: const TextStyle(color: Color(0xFF77F3FF), fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(status, style: TextStyle(color: Colors.white.withValues(alpha: 0.72))),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: utilization,
              minHeight: 9,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF5E8A)),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueList extends StatelessWidget {
  const _QueueList();

  @override
  Widget build(BuildContext context) {
    final queue = UserBookingStore.instance.bookings.take(3).toList();

    return Column(
      children: queue
          .map(
            (booking) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _QueueItem(
                orderId: booking.id,
                issue: booking.issue,
                stage: booking.status,
              ),
            ),
          )
          .toList(),
    );
  }
}

class _QueueItem extends StatelessWidget {
  const _QueueItem({
    required this.orderId,
    required this.issue,
    required this.stage,
  });

  final String orderId;
  final String issue;
  final String stage;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              color: const Color(0xFFFF9748).withValues(alpha: 0.16),
            ),
            child: const Icon(Icons.assignment_turned_in_rounded, color: Color(0xFFFFC15A)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(orderId, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(issue, style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 13)),
              ],
            ),
          ),
          _StageChip(stage: stage),
        ],
      ),
    );
  }
}

class _StageChip extends StatelessWidget {
  const _StageChip({required this.stage});

  final String stage;

  @override
  Widget build(BuildContext context) {
    final color = switch (stage) {
      'Completed' => const Color(0xFF8AFFBF),
      'Accepted' => const Color(0xFF76F4FF),
      'Estimate Sent' => const Color(0xFFFFC15A),
      'Estimate Approved' => const Color(0xFF7CFFCE),
      'Rejected' => const Color(0xFFFF9DBA),
      'Cancelled' => const Color(0xFFFF9DBA),
      'Repairing' => const Color(0xFFFFC15A),
      _ => const Color(0xFF77F3FF),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.14),
      ),
      child: Text(
        stage,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority});

  final String priority;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      'High' => const Color(0xFFFF9DBA),
      'Low' => const Color(0xFF8AFFBF),
      _ => const Color(0xFFFFC15A),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.14),
      ),
      child: Text(
        '$priority Priority',
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

class _AdminBackground extends StatelessWidget {
  const _AdminBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: const [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.85, -0.95),
              radius: 1.45,
              colors: [Color(0xFF2A0D22), Color(0xFF09061A)],
            ),
          ),
        ),
        Positioned(
          top: -40,
          right: -60,
          child: _AdminGlow(color: Color(0x35FF5E8A), size: 280),
        ),
        Positioned(
          left: -70,
          bottom: 120,
          child: _AdminGlow(color: Color(0x30FF9748), size: 250),
        ),
      ],
    );
  }
}

class _AdminGlow extends StatelessWidget {
  const _AdminGlow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}

int _parseAmount(String amount) {
  final digits = amount.replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(digits) ?? 0;
}
