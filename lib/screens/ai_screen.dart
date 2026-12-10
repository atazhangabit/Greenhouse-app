import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../widgets/common.dart';

/// AI agronomist chat. This week: the design and ready-made answers.
/// The real AI is the extra feature of week 6.
class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _Msg {
  final String text;
  final bool mine;
  const _Msg(this.text, this.mine);
}

class _AiScreenState extends State<AiScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _messages = [
    const _Msg('Hello, Adilet! I see your greenhouse: 29 °C, soil humidity 41%. What should I ask?', false),
    const _Msg('Why do the lower leaves of tomatoes turn yellow?', true),
    const _Msg(
        'Most often, this is a lack of nitrogen or excessive watering. According to your data, the soil is not waterlogged, which means it is more likely to be nourished. Add the nettle infusion and remove the yellow leaves.\nShould I log it?',
        false),
  ];

  static const _suggestions = ['When to water', 'How to feed', 'How to tie it up'];

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _answer(String q) {
    final t = q.toLowerCase();
    if (t.contains('water')) {
      return 'Water under the root in the morning, about every 2 days. Your soil moisture is 41%, above the 30% threshold, so it is fine for now.';
    }
    if (t.contains('feed') || t.contains('fertil')) {
      return 'Feed tomatoes every 10–14 days: potassium during fruiting, nettle infusion as a natural option.';
    }
    if (t.contains('tie')) {
      return 'Tie the stem to a support with a soft loop in a figure-eight, below a leaf, and re-tie every 2 weeks as it grows.';
    }
    return 'I will answer free questions after the AI is connected (week 6). Try one of the suggestions below.';
  }

  void _send(String text) {
    final q = text.trim();
    if (q.isEmpty) return;
    setState(() {
      _messages.add(_Msg(q, true));
      _messages.add(_Msg(_answer(q), false));
    });
    _controller.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Widget _bubble(_Msg m) => Align(
        alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(maxWidth: 290),
          decoration: BoxDecoration(
            color: m.mine ? SgColors.leaf : Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(m.text,
              style: TextStyle(fontSize: 13, color: m.mine ? Colors.white : SgColors.text)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SgPage(
      eyebrow: 'Agronomist assistant',
      title: 'Ask AI',
      trailing: const StatusChip('Online'),
      showNav: true,
      child: Column(children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            children: [
              for (final m in _messages) _bubble(m),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in _suggestions)
                  SgPill(s, selected: false, onTap: () => _send(s)),
              ]),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
                child: Text("AI's answers are a hint, not a substitute for an agronomist.",
                    style: TextStyle(fontSize: 11, color: SgColors.mute)),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onSubmitted: _send,
                decoration: const InputDecoration(hintText: 'Ask question...'),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 24,
              backgroundColor: SgColors.leaf,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: () => _send(_controller.text),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
