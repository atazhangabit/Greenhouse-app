import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../widgets/common.dart';

/// Assistant setup: the wife gets one simple instruction. Saving is built later.
class HelperScreen extends StatefulWidget {
  const HelperScreen({super.key});

  @override
  State<HelperScreen> createState() => _HelperScreenState();
}

class _HelperScreenState extends State<HelperScreen> {
  bool _simple = true;
  bool _telegram = true;
  bool _large = true;

  Widget _switchRow(String text, bool value, ValueChanged<bool> onChanged) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
          Switch(value: value, onChanged: onChanged),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return SgPage(
      back: 'Settings',
      title: 'Assistant',
      showNav: true,
      navIndex: 4,
      children: [
        SgCard(
          child: Column(children: [
            Row(children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: SgColors.mint,
                child: Text('W',
                    style: TextStyle(fontWeight: FontWeight.w800, color: SgColors.dark)),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Wife', style: TextStyle(fontWeight: FontWeight.w800)),
                  Text('Invitation accepted',
                      style: TextStyle(fontSize: 12, color: SgColors.mute)),
                ]),
              ),
              const StatusChip('Online'),
            ]),
            const Divider(height: 22),
            _switchRow('Send simple instructions', _simple, (v) => setState(() => _simple = v)),
            _switchRow('Duplicate to Telegram', _telegram, (v) => setState(() => _telegram = v)),
            _switchRow('Large simplified screen', _large, (v) => setState(() => _large = v)),
          ]),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: Text(
              'The assistant sees only one big status and an instruction, for example, "Open a window". Settings and history are not available to him.',
              style: TextStyle(fontSize: 12, color: SgColors.dark)),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.helperView),
          child: const Text("Watch assistant's screen"),
        ),
      ],
    );
  }
}
