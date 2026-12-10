import 'package:flutter/material.dart';

import '../app/theme.dart';
import 'painters.dart';

enum SgBackdrop { sky, teal, cream }

/// Common page frame: sky gradient, grass at the bottom, title block,
/// optional soil navigation bar (for screens opened from the Main screen).
class SgPage extends StatelessWidget {
  final String? title;
  final String? eyebrow;
  final Widget? trailing;
  final String? back;
  final List<Widget>? children;
  final Widget? child;
  final bool showNav;
  final int navIndex;
  final bool grass;
  final SgBackdrop backdrop;
  final EdgeInsets padding;

  const SgPage({
    super.key,
    this.title,
    this.eyebrow,
    this.trailing,
    this.back,
    this.children,
    this.child,
    this.showNav = false,
    this.navIndex = 0,
    this.grass = true,
    this.backdrop = SgBackdrop.sky,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 90),
  });

  List<Color> get _gradient {
    switch (backdrop) {
      case SgBackdrop.teal:
        return const [Color(0xFF7BDCD3), Color(0xFFEAF7F5)];
      case SgBackdrop.cream:
        return const [Color(0xFFDDEFF6), Color(0xFFFBF6EA)];
      case SgBackdrop.sky:
        return const [SgColors.skyTop, SgColors.skyBottom];
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = child ??
        ListView(
          padding: padding,
          children: children ?? const [],
        );
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _gradient,
              ),
            ),
          ),
        ),
        if (grass)
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 80,
            child: IgnorePointer(child: CustomPaint(painter: GrassPainter())),
          ),
        SafeArea(
          bottom: false,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _header(context),
            Expanded(child: body),
          ]),
        ),
      ]),
      bottomNavigationBar: showNav
          ? SgBottomNav(
              index: navIndex,
              onTap: (i) => Navigator.pushNamedAndRemoveUntil(
                  context, '/home', (r) => false,
                  arguments: i),
            )
          : null,
    );
  }

  Widget _header(BuildContext context) {
    if (title == null && back == null && eyebrow == null) {
      return const SizedBox(height: 8);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (back != null)
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('‹ $back',
                  style: const TextStyle(fontSize: 14, color: SgColors.dark)),
            ),
          ),
        if (eyebrow != null)
          Text(eyebrow!, style: const TextStyle(fontSize: 13, color: SgColors.dark)),
        if (title != null)
          Row(children: [
            Expanded(
              child: Text(title!,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800, color: SgColors.dark)),
            ),
            if (trailing != null) trailing!,
          ]),
      ]),
    );
  }
}

/// Brown "soil" navigation bar, same 5 tabs as in Figma.
class SgBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const SgBottomNav({super.key, required this.index, required this.onTap});

  static const _icons = [
    Icons.home_outlined,
    Icons.tune,
    Icons.show_chart,
    Icons.notifications_none,
    Icons.settings_outlined,
  ];
  static const _labels = ['Main', 'Control', 'History', 'Alerts', 'Settings'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: SgColors.soil,
      padding: EdgeInsets.only(
          top: 8, bottom: MediaQuery.of(context).padding.bottom + 8),
      child: Row(children: [
        for (int i = 0; i < 5; i++)
          Expanded(
            child: InkWell(
              onTap: () => onTap(i),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(_icons[i],
                    color: i == index ? Colors.white : const Color(0xBFFFFFFF), size: 24),
                const SizedBox(height: 2),
                Text(_labels[i],
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: i == index ? FontWeight.bold : FontWeight.normal,
                        color: i == index ? Colors.white : const Color(0xBFFFFFFF))),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// White rounded card.
class SgCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color color;
  final double bottom;

  const SgCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.bottom = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// "Online" / "Offline" pill.
class StatusChip extends StatelessWidget {
  final String text;
  final bool good;
  const StatusChip(this.text, {super.key, this.good = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: good ? const Color(0xFFDDF3E2) : const Color(0xFFEDEBDD),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text,
          style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.bold, color: SgColors.dark)),
    );
  }
}

/// Filter pill (Journal, Plot).
class SgPill extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  const SgPill(this.text, {super.key, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? SgColors.forest : Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(text,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : SgColors.dark)),
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(color: SgColors.leaf));
}

class ErrorView extends StatelessWidget {
  final Object? error;
  const ErrorView(this.error, {super.key});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Could not load data.\n$error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: SgColors.tomato)),
        ),
      );
}

class EmptyView extends StatelessWidget {
  final String text;
  const EmptyView(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: SgColors.dark)),
        ),
      );
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
        child: Text(text,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600, color: SgColors.dark)),
      );
}

/// Gradient tile with one sensor value (Main screen). [light] is the
/// beige variant used on the offline screen.
class SensorTile extends StatelessWidget {
  final String label;
  final String value;
  final List<Color> colors;
  final bool alert;
  final bool light;
  final String? note;

  const SensorTile({
    super.key,
    required this.label,
    required this.value,
    required this.colors,
    this.alert = false,
    this.light = false,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final fg = light ? SgColors.text : Colors.white;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: light ? SgColors.beige : null,
        gradient: light
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: alert ? const [Color(0xFFEF6A4C), Color(0xFFD1371F)] : colors,
              ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: TextStyle(color: fg, fontSize: 24, fontWeight: FontWeight.w800)),
            if (note != null)
              Text(note!, style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 11)),
          ]),
        ],
      ),
    );
  }
}

/// Rounded square card with title + subtitle (My garden / My site / Journal / Ask AI).
class MiniCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const MiniCard({super.key, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: SgColors.dark, fontSize: 15)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(color: SgColors.mute, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
