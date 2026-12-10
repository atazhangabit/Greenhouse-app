import 'dart:async';

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/models/device.dart';
import '../data/repositories/devices_repository.dart';
import '../widgets/common.dart';

/// Control: reads devices from the database and writes the new state.
/// "Manual" lets you switch devices; in "Auto" the greenhouse reacts to the
/// thresholds from the settings (automation is built in week 5).
class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final _repo = DevicesRepository();
  bool _auto = false;
  final Set<String> _pending = {};

  /// Writes the new state and confirms it by reading it back from the server (max 5 s).
  Future<void> _toggle(Device d, bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _pending.add(d.id));
    String msg;
    try {
      final took = await _repo.setStateConfirmed(d.id, on);
      final secs = (took.inMilliseconds / 1000).toStringAsFixed(1);
      msg = '${d.title}: ${on ? 'on' : 'off'}. Saved in the database in $secs s';
    } on TimeoutException {
      msg = 'No answer from the database within 5 seconds. Check the internet and try again.';
    } catch (e) {
      msg = 'Could not change ${d.title}: $e';
    }
    if (!mounted) return;
    setState(() => _pending.remove(d.id));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  static const _order = ['drip_irrigation', 'supply_vent', 'exhaust_vent', 'lighting', 'thermobox'];

  IconData _icon(String type) {
    switch (type) {
      case 'drip_irrigation':
        return Icons.water_drop_outlined;
      case 'supply_vent':
        return Icons.air;
      case 'exhaust_vent':
        return Icons.window;
      case 'lighting':
        return Icons.wb_sunny_outlined;
      default:
        return Icons.local_fire_department_outlined; // thermobox
    }
  }

  Widget _tab(String text, bool selected, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(text,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? SgColors.dark : SgColors.mute)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SgPage(
      title: 'Control',
      backdrop: SgBackdrop.teal,
      child: StreamBuilder<List<Device>>(
        stream: _repo.watchAll(),
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const LoadingView();
          final devices = [...snap.data!]
            ..sort((a, b) => _order.indexOf(a.type).compareTo(_order.indexOf(b.type)));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFD0D6D3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  _tab('Manual', !_auto, () => setState(() => _auto = false)),
                  _tab('Auto', _auto, () => setState(() => _auto = true)),
                ]),
              ),
              const SizedBox(height: 12),
              if (devices.isEmpty)
                const SgCard(child: Text('No devices. Settings → "Load test data".'))
              else
                SgCard(
                  padding: const EdgeInsets.all(8),
                  child: Column(children: [
                    for (final d in devices)
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                        decoration: BoxDecoration(
                          color: d.state ? SgColors.waterLight : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(children: [
                          Icon(_icon(d.type), color: SgColors.dark, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(d.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: SgColors.dark)),
                                  Text(
                                      _pending.contains(d.id)
                                          ? 'Sending...'
                                          : d.powerSource.isEmpty
                                              ? d.stateText
                                              : '${d.stateText} · ${d.powerSource}',
                                      style: const TextStyle(
                                          fontSize: 12, color: SgColors.mute)),
                                ]),
                          ),
                          Switch(
                            value: d.state,
                            onChanged: (_auto || _pending.contains(d.id))
                                ? null
                                : (v) => _toggle(d, v),
                          ),
                        ]),
                      ),
                  ]),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                    _auto
                        ? 'Auto mode is on: the greenhouse reacts to thresholds from the settings. Switch to Manual to control devices yourself.'
                        : 'In the "Auto" mode, the greenhouse reacts to thresholds from the settings.',
                    style: const TextStyle(fontSize: 12, color: SgColors.dark)),
              ),
            ],
          );
        },
      ),
    );
  }
}
