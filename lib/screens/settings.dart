import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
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
                    Text(tr('Meme Lover'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                    Text(tr('Keep laughing, keep sharing!'), style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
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
            _row(Icons.translate_rounded, tr('Languages'),
                '${langLabel(s.uiLang)} · ${tr('Memes')}: ${s.memeLangs.map(langLabel).join(', ')}', M.lime,
                () => Navigator.push(context, smooth(const LangPickScreen()))),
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
        FadeSlide(delay: 150, child: _section(tr('More'))),
        FadeSlide(
          delay: 180,
          child: _card([
            _row(Icons.share_rounded, tr('Share Masti Box'), tr('Send the app to your friends'), M.whatsapp,
                () => Share.share(tr('Download Masti Box for the funniest memes and stickers in Urdu, Hindi and English!'))),
            _row(Icons.star_rounded, tr('Rate us'), tr('Tell us how we are doing'), M.orange, () => snack(context, tr('Thank you! ❤️'))),
            _row(Icons.info_outline_rounded, tr('About'), 'Masti Box v1.0 · UI preview', M.sub,
                () => showAboutDialog(context: context, applicationName: 'Masti Box', applicationVersion: '1.0 (UI preview)', applicationLegalese: 'Developed by Israr')),
          ]),
        ),
        const SizedBox(height: 28),
        Center(
          child: Column(children: [
            Text('Masti Box', style: TextStyle(color: M.sub, fontWeight: FontWeight.w700)),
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

  Widget _row(IconData icon, String title, String sub, Color c, VoidCallback onTap) => ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: _icon(icon, c),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: M.ink)),
        subtitle: Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: M.sub, fontSize: 12)),
        trailing: Icon(Icons.chevron_right_rounded, color: M.muted),
      );
}
