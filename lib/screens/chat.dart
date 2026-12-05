import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/live.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

/// Opens the bug report sheet, then the chat
Future<void> reportBug(BuildContext context) async {
  final text = TextEditingController();
  var kind = 'Bug';
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: M.card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (c) => StatefulBuilder(
      builder: (c, set) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(c).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          sheetHeader('Report a problem'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final k in ['Bug', 'Glitch', 'Video not playing', 'Suggestion', 'Other'])
              ChoiceChip(
                label: Text(k),
                selected: kind == k,
                onSelected: (_) => set(() => kind = k),
                showCheckmark: false,
                selectedColor: M.lime,
                backgroundColor: M.card2,
                side: BorderSide.none,
                labelStyle: TextStyle(color: kind == k ? M.night : M.ink, fontWeight: FontWeight.w700),
              ),
          ]),
          const SizedBox(height: 14),
          TextField(
            controller: text,
            minLines: 3,
            maxLines: 6,
            maxLength: 600,
            style: TextStyle(color: M.ink),
            decoration: InputDecoration(
              hintText: 'What happened? Which screen? What did you tap?',
              hintStyle: TextStyle(color: M.muted),
              filled: true,
              fillColor: M.card2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 8),
          BigButton('Send report', icon: Icons.send_rounded, onTap: () async {
            final t = text.text.trim();
            if (t.length < 4) return;
            try {
              await Live.I.sendChat('[$kind] $t', kind: 'bug');
              if (c.mounted) Navigator.pop(c, true);
            } catch (_) {
              if (c.mounted) snack(c, 'Could not send. Check your internet.');
            }
          }),
        ]),
      ),
    ),
  );
  if (sent == true && context.mounted) {
    snack(context, 'Thanks! Our team will look into it 🛠️');
    Navigator.push(context, smooth(const ChatScreen()));
  }
}

/// Direct chat with the Memzy team (admin)
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();
  bool _sending = false;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream = Live.I.chatMessages.orderBy('time', descending: true).limit(200).snapshots();

  @override
  void initState() {
    super.initState();
    Live.I.addListener(_seen);
    WidgetsBinding.instance.addPostFrameCallback((_) => Live.I.chatOpened());
  }

  void _seen() => Live.I.chatOpened();

  @override
  void dispose() {
    Live.I.removeListener(_seen);
    _text.dispose();
    super.dispose();
  }

  Future<void> _send([String? quick]) async {
    final t = (quick ?? _text.text).trim();
    if (t.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await Live.I.sendChat(t);
      _text.clear();
    } catch (_) {
      if (mounted) snack(context, 'Could not send. Check your internet.');
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/logo.webp', width: 38, height: 38)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Memzy Support', style: TextStyle(color: M.ink, fontWeight: FontWeight.w800, fontSize: 17)),
            Text('We usually reply within a day', style: TextStyle(color: M.sub, fontSize: 11.5)),
          ]),
        ]),
        actions: [IconButton(onPressed: () => reportBug(context), icon: Icon(Icons.bug_report_rounded, color: M.ink))],
      ),
      body: Column(children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _stream,
            builder: (_, s) {
              final docs = s.data?.docs ?? [];
              if (!s.hasData) return const Center(child: CircularProgressIndicator(color: M.lime));
              if (docs.isEmpty) {
                return ListView(padding: const EdgeInsets.all(20), children: [
                  EmptyState(pose: 'phone', title: 'Say hi 👋', text: 'Ask anything, suggest a meme, or tell us about a problem. A real person reads every message.'),
                  Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
                    for (final q in ['Hi! I need help 🙋', 'Please add more memes in my language', 'I found a bug 🐞'])
                      ActionChip(
                        label: Text(q),
                        onPressed: () => q.contains('bug') ? reportBug(context) : _send(q),
                        backgroundColor: M.card,
                        side: BorderSide(color: M.line),
                        labelStyle: TextStyle(color: M.ink, fontWeight: FontWeight.w600),
                      ),
                  ]),
                ]);
              }
              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final m = docs[i].data();
                  final mine = m['from'] == 'user';
                  final t = (m['time'] as Timestamp?)?.toDate() ?? DateTime.now();
                  final bug = m['kind'] == 'bug';
                  return Align(
                    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .78),
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                      decoration: BoxDecoration(
                        color: mine ? M.lime : M.card,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(mine ? 20 : 6),
                          bottomRight: Radius.circular(mine ? 6 : 20),
                        ),
                        border: mine ? null : Border.all(color: M.line),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        if (bug) Align(alignment: Alignment.centerLeft, child: Text('🐞 Problem report', style: TextStyle(color: mine ? M.night : M.ink, fontWeight: FontWeight.w800, fontSize: 12))),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text((m['text'] ?? '') as String, style: TextStyle(color: mine ? M.night : M.ink, height: 1.35, fontSize: 15)),
                        ),
                        const SizedBox(height: 3),
                        Text(DateFormat('h:mm a').format(t), style: TextStyle(color: mine ? M.night.withValues(alpha: .6) : M.muted, fontSize: 10.5)),
                      ]),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(color: M.ink),
                  decoration: InputDecoration(
                    hintText: 'Type a message…',
                    hintStyle: TextStyle(color: M.muted),
                    filled: true,
                    fillColor: M.card,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide(color: M.line)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide(color: M.line)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: const BorderSide(color: M.lime)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Pressable(
                onTap: _send,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(color: M.lime, shape: BoxShape.circle, boxShadow: M.glow(M.lime, .4, 14)),
                  child: _sending
                      ? const Padding(padding: EdgeInsets.all(14), child: CircularProgressIndicator(strokeWidth: 2.4, color: M.night))
                      : const Icon(Icons.send_rounded, color: M.night),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
