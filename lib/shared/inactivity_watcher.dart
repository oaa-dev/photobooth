import 'dart:async';

import 'package:flutter/widgets.dart';

import '../settings/settings_controller.dart';
import 'route_names.dart';

/// Tracks the name of the route currently on top of the navigator stack so
/// [InactivityWatcher] can tell whether it's safe to auto-return to the
/// landing page.
class InactivityRouteObserver extends NavigatorObserver {
  final ValueNotifier<String?> currentRouteName =
      ValueNotifier(GuestRoutes.landing);

  void _update(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name != null) {
      currentRouteName.value = name;
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _update(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _update(previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _update(newRoute);
}

/// Wraps the app and returns to the landing page after a configurable period
/// of no touch activity, so an idle guest session doesn't leave the booth
/// stuck mid-flow. Owner routes (PIN gate, settings) are exempt.
class InactivityWatcher extends StatefulWidget {
  const InactivityWatcher({
    required this.settings,
    required this.navigatorKey,
    required this.routeObserver,
    required this.child,
    super.key,
  });

  final SettingsController settings;
  final GlobalKey<NavigatorState> navigatorKey;
  final InactivityRouteObserver routeObserver;
  final Widget child;

  @override
  State<InactivityWatcher> createState() => _InactivityWatcherState();
}

class _InactivityWatcherState extends State<InactivityWatcher> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_resetTimer);
    _resetTimer();
  }

  @override
  void dispose() {
    widget.settings.removeListener(_resetTimer);
    _timer?.cancel();
    super.dispose();
  }

  void _resetTimer() {
    _timer?.cancel();
    if (!widget.settings.value.sessionTimeoutEnabled) {
      return;
    }
    _timer = Timer(
      Duration(seconds: widget.settings.value.sessionTimeoutSeconds),
      _onTimeout,
    );
  }

  void _onTimeout() {
    final routeName = widget.routeObserver.currentRouteName.value;
    if (routeName == null ||
        routeName == GuestRoutes.landing ||
        GuestRoutes.isOwnerRoute(routeName)) {
      _resetTimer();
      return;
    }
    widget.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _resetTimer();
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _resetTimer(),
        behavior: HitTestBehavior.translucent,
        child: widget.child,
      );
}
