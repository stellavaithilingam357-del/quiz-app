import 'package:material_ui/material_ui.dart';

/// Breakpoint helpers so layouts feel intentional on mobile, tablet, and desktop.
class Responsive {
  Responsive._();

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 640;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 640 && width < 1024;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1024;

  static EdgeInsets horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1024) return const EdgeInsets.symmetric(horizontal: 40);
    if (width >= 640) return const EdgeInsets.symmetric(horizontal: 28);
    return const EdgeInsets.symmetric(horizontal: 18);
  }
}

/// Centers content inside a clean readable column across wide screens.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 760,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? Responsive.horizontalPadding(context),
          child: child,
        ),
      ),
    );
  }
}
