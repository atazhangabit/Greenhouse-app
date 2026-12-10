import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../widgets/common.dart';

/// What the wife sees: one big instruction and one big button.
class HelperViewScreen extends StatelessWidget {
  const HelperViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SgPage(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Row(children: const [
            StatusChip('Assistant mode'),
            Spacer(),
            Text('Adilets GreenHouse',
                style: TextStyle(fontSize: 12, color: SgColors.dark)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          decoration: BoxDecoration(
            color: SgColors.alertBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE9A89B)),
          ),
          child: Column(children: const [
            Icon(Icons.warning_amber_rounded, size: 52, color: SgColors.tomato),
            SizedBox(height: 6),
            Text('Open windows',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF9B2412))),
            SizedBox(height: 6),
            Text('36°C',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700, color: SgColors.mute)),
          ]),
        ),
        const SizedBox(height: 12),
        SgCard(
          child: const Text(
              'When you open it, click "Done". The adult will receive a message that everything is in order.',
              style: TextStyle(fontSize: 14)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: SgColors.orange,
            minimumSize: const Size.fromHeight(60),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () => Navigator.pop(context),
          child: const Text('Done', style: TextStyle(fontSize: 20)),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Calling Adilet...'))),
          child: const Text('Call Adilet'),
        ),
      ],
    );
  }
}
