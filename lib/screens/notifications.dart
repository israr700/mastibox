import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/live.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

/// Messages from the Memzy team (to everyone, or just to you)
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final DateTime _before = Live.I.lastRead;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => Live.I.markNotifsRead());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: AnimatedBuilder(
        animation: Live.I,
        builder: (_, __) {
          final list = Live.I.notifs;
          if (list.isEmpty) {
            return Center(child: EmptyState(pose: 'sleep', title: 'No notifications yet', text: 'News, new meme drops and messages from the Memzy team show up here.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final n = list[i];
              final fresh = n.time.isAfter(_before);
              return FadeSlide(
                delay: 40 * (i < 8 ? i : 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: M.card,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: fresh ? M.lime.withValues(alpha: .6) : M.line),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: (n.personal ? M.orange : M.lime).withValues(alpha: .16), borderRadius: BorderRadius.circular(14)),
                      child: Icon(n.personal ? Icons.mark_email_unread_rounded : Icons.campaign_rounded, color: n.personal ? M.orange : M.limeText),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(n.title, style: TextStyle(color: M.ink, fontWeight: FontWeight.w800, fontSize: 15))),
                          if (fresh) const Tag('NEW', fg: M.night, bg: M.lime),
                        ]),
                        const SizedBox(height: 4),
                        Text(n.body, style: TextStyle(color: M.sub, height: 1.4)),
                        const SizedBox(height: 6),
                        Text('${n.personal ? 'For you · ' : ''}${DateFormat('d MMM, h:mm a').format(n.time)}',
                            style: TextStyle(color: M.muted, fontSize: 11.5)),
                      ]),
                    ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
