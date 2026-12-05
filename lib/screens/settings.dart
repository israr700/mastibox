import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../data/live.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'chat.dart';
import 'notifications.dart';
import 'onboarding.dart';

/// "Me" tab: stats, languages, dark mode, share app, about
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    return SafeArea(
      bottom: false,
      child: ListView(padding: const EdgeInsets.fromLTRB(18, 14, 18, 130), physics: const BouncingScrollPhysics(), children: [
        FadeSlide(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2B3A12), Color(0xFF17181F)]),
              border: Border.all(color: M.lime.withValues(alpha: .35)),
            ),
            child: Column(children: [
              Row(children: [
                const Mascot('laugh', size: 74),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(Live.I.name.isEmpty ? 'Meme Lover' : Live.I.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                    Text(Live.I.phone.isEmpty ? 'Keep laughing, keep sharing!' : Live.I.phone, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                  ]),
                ),
              ]),
              const SizedBox(height: 18),
              Row(children: [
                _stat('❤️', s.liked.length, tr('Liked')),
                _stat('🔖', s.favMemes.length, tr('Saved')),
                _stat('😜', s.addedPacks.length, tr('Packs')),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 22),
        FadeSlide(delay: 80, child: _section(tr('Preferences'))),
        FadeSlide(
          delay: 110,
          child: _card([
            _row(Icons.translate_rounded, 'Meme languages', s.memeLangs.map(langLabel).join(', '), M.lime,
                () => Navigator.push(context, smooth(const LangPickScreen()))),
            _row(Icons.badge_rounded, 'Your name', Live.I.name.isEmpty ? 'Add your name' : Live.I.name, M.orange, () => _editName(context)),
            ListTile(
              onTap: () => s.setLight(!s.light),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: _icon(Icons.light_mode_rounded, M.orange),
              title: Text(tr('Light mode'), style: TextStyle(fontWeight: FontWeight.w600, color: M.ink)),
              subtitle: Text(tr('Dark is the default look'), style: TextStyle(color: M.sub, fontSize: 12)),
              trailing: Switch(value: s.light, onChanged: s.setLight),
            ),
          ]),
        ),
        const SizedBox(height: 22),
        FadeSlide(delay: 130, child: _section('Help & support')),
        FadeSlide(
          delay: 140,
          child: _card([
            _row(Icons.support_agent_rounded, 'Chat with us', 'Questions? Message the Memzy team', M.lime,
                () => Navigator.push(context, smooth(const ChatScreen())),
                badge: Live.I.unreadChat),
            _row(Icons.bug_report_rounded, 'Report a bug', 'Something not working? Tell us', M.heart, () => reportBug(context)),
            _row(Icons.notifications_rounded, 'Notifications', 'Updates from Memzy', M.orange,
                () => Navigator.push(context, smooth(const NotificationsScreen())),
                badge: Live.I.unreadNotifs),
          ]),
        ),
        const SizedBox(height: 22),
        FadeSlide(delay: 150, child: _section(tr('More'))),
        FadeSlide(
          delay: 180,
          child: _card([
            _row(Icons.share_rounded, tr('Share Memzy'), tr('Send the app to your friends'), M.whatsapp,
                () => Share.share('Get Memzy – the funniest memes, reels and WhatsApp stickers! 😂')),
            _row(Icons.star_rounded, tr('Rate us'), tr('Tell us how we are doing'), M.orange, () => snack(context, tr('Thank you! ❤️'))),
            _row(Icons.info_outline_rounded, tr('About'), 'Memzy v2.0', M.sub,
                () => showAboutDialog(context: context, applicationName: 'Memzy', applicationVersion: '2.0', applicationLegalese: 'Developed by Israr')),
            _row(Icons.logout_rounded, 'Log out', Live.I.phone, M.heart, () => _logout(context)),
          ]),
        ),
        const SizedBox(height: 28),
        Center(
          child: Column(children: [
            Text('Memzy', style: TextStyle(color: M.sub, fontWeight: FontWeight.w700)),
            Text('Developed by Israr', style: TextStyle(color: M.muted, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _stat(String e, int n, String label) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .07), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
          child: Column(children: [
            Text(e, style: const TextStyle(fontSize: 20)),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: n.toDouble()),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Text('${v.round()}', style: const TextStyle(color: M.lime, fontWeight: FontWeight.w800, fontSize: 20)),
            ),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
          ]),
        ),
      );

  Widget _section(String t) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
        child: Text(t.toUpperCase(), style: TextStyle(color: M.sub, fontSize: 12, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
      );

  Widget _card(List<Widget> rows) => Container(
        decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: M.line)),
        child: Column(children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1) Divider(height: 1, indent: 68, color: M.line),
          ],
        ]),
      );

  Widget _icon(IconData icon, Color c) => Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(color: c.withValues(alpha: .16), borderRadius: BorderRadius.circular(14)),
        child: Icon(icon, color: c == M.lime ? M.limeText : c, size: 21),
      );

  Widget _row(IconData icon, String title, String sub, Color c, VoidCallback onTap, {int badge = 0}) => ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: _icon(icon, c),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: M.ink)),
        subtitle: Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: M.sub, fontSize: 12)),
        trailing: badge > 0
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: M.orange, borderRadius: BorderRadius.circular(12)),
                child: Text('$badge', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
              )
            : Icon(Icons.chevron_right_rounded, color: M.muted),
      );

  Future<void> _editName(BuildContext context) async {
    final c = TextEditingController(text: Live.I.name);
    final n = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: M.card,
        title: Text('Your name', style: TextStyle(color: M.ink)),
        content: TextField(controller: c, autofocus: true, maxLength: 30, decoration: const InputDecoration(hintText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: M.sub))),
          TextButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: Text('Save', style: TextStyle(color: M.limeText, fontWeight: FontWeight.w800))),
        ],
      ),
    );
    if (n == null || n.length < 2) return;
    try {
      await Live.I.updateName(n);
      if (context.mounted) snack(context, 'Name updated');
    } catch (_) {
      if (context.mounted) snack(context, 'Could not update. Check your internet.');
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: M.card,
        title: Text('Log out?', style: TextStyle(color: M.ink)),
        content: Text('You can log in again with your phone number and password.', style: TextStyle(color: M.sub)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel', style: TextStyle(color: M.sub))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Log out', style: TextStyle(color: M.heart, fontWeight: FontWeight.w800))),
        ],
      ),
    );
    if (ok == true) await Live.I.logOut();
  }
}
