import 'package:flutter/widgets.dart';
import 'package:mobile/features/booking/presentation/cubit/booking_cubit.dart';
import 'package:mobile/injected_container.dart';

class BookingObserver extends NavigatorObserver {
  final _bookingCubit = injector<BookingCubit>();

  Future<void> _refresh() async {
    await _bookingCubit.loadBookings();
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    _refresh(); // 🔥 ogni volta che apro una pagina
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _refresh(); // 🔥 ogni volta che torno indietro
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    _refresh(); // 🔥 ogni volta che replace
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}
