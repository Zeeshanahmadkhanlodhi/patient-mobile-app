import 'package:flutter/material.dart';

import '../api/appointments_repository.dart';
import '../api/auth_repository.dart';
import '../api/booking_repository.dart';
import '../api/billing_repository.dart';
import '../api/messages_repository.dart';
import '../api/records_repository.dart';
import '../features/billing/billing_tab.dart';
import '../features/home/home_tab.dart';
import '../features/messages/messages_tab.dart';
import '../features/records/records_tab.dart';
import '../features/visits/visits_tab.dart';
import '../security/app_lock_controller.dart';
import '../session/portal_session.dart';
import '../widgets/clinic_header.dart';
import '../widgets/proxy_context_bar.dart';
import '../widgets/async_state.dart';
class PatientAppShell extends StatefulWidget {
  const PatientAppShell({
    super.key,
    required this.auth,
    required this.appLock,
    this.initialTab = 0,
  });

  final AuthRepository auth;
  final AppLockController appLock;
  final int initialTab;

  @override
  State<PatientAppShell> createState() => _PatientAppShellState();
}

class _PatientAppShellState extends State<PatientAppShell> {
  late final PortalSession session;
  late int tab;
  int unreadMessages = 0;
  bool billingDue = false;

  @override
  void initState() {
    super.initState();
    tab = widget.initialTab;
    session = PortalSession(widget.auth)..addListener(_onSession);
    _bootstrap();
    widget.appLock.touchActivity();
  }

  Future<void> _bootstrap() async {
    await session.refresh();
    await _refreshBadges();
  }

  Future<void> _refreshBadges() async {
    try {
      final messages = MessagesRepository(widget.auth.client);
      final billing = BillingRepository(widget.auth.client);
      final rows = await messages.list();
      var unread = 0;
      for (final row in rows) {
        if (row['read'] == false || row['unread'] == true) unread++;
      }
      final statements = await billing.statements();
      var due = false;
      for (final s in statements) {
        final cents = s['balanceCents'] ?? s['balance_cents'] ?? s['amountDueCents'];
        if (cents is num && cents > 0) due = true;
      }
      if (!mounted) return;
      setState(() {
        unreadMessages = unread;
        billingDue = due;
      });
    } catch (_) {}
  }

  void _onSession() => setState(() {});

  @override
  void dispose() {
    session.removeListener(_onSession);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appointments = AppointmentsRepository(widget.auth.client);
    final records = RecordsRepository(widget.auth.client);
    final messages = MessagesRepository(widget.auth.client);
    final billing = BillingRepository(widget.auth.client);
    final booking = BookingRepository(widget.auth.client);

    return Listener(
      onPointerDown: (_) => widget.appLock.touchActivity(),
      child: Scaffold(
        body: Column(
          children: [
            ClinicHeader(session: session, appLock: widget.appLock),
            ProxyContextBar(session: session),
            OfflineBanner(visible: session.offline),
            Expanded(
              child: IndexedStack(
                index: tab,
                children: [
                  HomeTab(
                    session: session,
                    appointments: appointments,
                    records: records,
                    messages: messages,
                    billing: billing,
                    onNavigate: (index) => setState(() => tab = index),
                  ),
                  VisitsTab(session: session, appointments: appointments, booking: booking),
                  RecordsTab(session: session, records: records),
                  MessagesTab(
                    messages: messages,
                    session: session,
                    onUnreadChanged: _refreshBadges,
                  ),
                  BillingTab(session: session, billing: billing),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (value) => setState(() => tab = value),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Visits',
            ),
            const NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'Records',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unreadMessages > 0,
                label: Text(unreadMessages > 9 ? '9+' : '$unreadMessages'),
                child: const Icon(Icons.chat_bubble_outline),
              ),
              selectedIcon: Badge(
                isLabelVisible: unreadMessages > 0,
                label: Text(unreadMessages > 9 ? '9+' : '$unreadMessages'),
                child: const Icon(Icons.chat_bubble),
              ),
              label: 'Messages',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: billingDue,
                child: const Icon(Icons.receipt_long_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: billingDue,
                child: const Icon(Icons.receipt_long),
              ),
              label: 'Billing',
            ),
          ],
        ),
      ),
    );
  }
}