import 'package:material_ui/material_ui.dart';

class Anim {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 300);
  static const slow = Duration(milliseconds: 500);

  static const curve = Curves.easeInOut;
  static const curveOut = Curves.easeOut;
}

Route<T> slideFade<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: Anim.normal,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Anim.curve);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0.10, 0), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },
    );
