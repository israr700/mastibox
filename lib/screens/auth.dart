import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/live.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

const _countries = <(String, String, String)>[
  ('🇵🇰', 'Pakistan', '92'), ('🇮🇳', 'India', '91'), ('🇧🇩', 'Bangladesh', '880'), ('🇦🇪', 'UAE', '971'),
  ('🇸🇦', 'Saudi Arabia', '966'), ('🇶🇦', 'Qatar', '974'), ('🇰🇼', 'Kuwait', '965'), ('🇴🇲', 'Oman', '968'),
  ('🇧🇭', 'Bahrain', '973'), ('🇺🇸', 'USA / Canada', '1'), ('🇬🇧', 'United Kingdom', '44'), ('🇦🇺', 'Australia', '61'),
  ('🇩🇪', 'Germany', '49'), ('🇫🇷', 'France', '33'), ('🇮🇹', 'Italy', '39'), ('🇪🇸', 'Spain', '34'),
  ('🇹🇷', 'Turkey', '90'), ('🇪🇬', 'Egypt', '20'), ('🇳🇬', 'Nigeria', '234'), ('🇿🇦', 'South Africa', '27'),
  ('🇮🇩', 'Indonesia', '62'), ('🇲🇾', 'Malaysia', '60'), ('🇵🇭', 'Philippines', '63'), ('🇳🇵', 'Nepal', '977'),
  ('🇱🇰', 'Sri Lanka', '94'), ('🇦🇫', 'Afghanistan', '93'), ('🇧🇷', 'Brazil', '55'), ('🇲🇽', 'Mexico', '52'),
];

/// Sign up (name + phone + password) or log in (phone + password). No SMS needed.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _signup = true, _busy = false, _hide = true;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  late (String, String, String) _country = _guess();

  static (String, String, String) _guess() {
    final cc = WidgetsBinding.instance.platformDispatcher.locale.countryCode ?? '';
    const map = {'PK': '92', 'IN': '91', 'BD': '880', 'AE': '971', 'SA': '966', 'US': '1', 'GB': '44', 'TR': '90', 'ID': '62', 'EG': '20', 'NG': '234'};
    final code = map[cc];
    return _countries.firstWhere((c) => c.$3 == code, orElse: () => _countries.first);
  }

  String get _full {
    var n = Live.digits(_phone.text);
    if (n.startsWith('0')) n = n.substring(1); // 0300… → 300…
    if (n.startsWith(_country.$3) && n.length > 10) return n;
    return '${_country.$3}$n';
  }

  Future<void> _go() async {
    FocusScope.of(context).unfocus();
    final name = _name.text.trim();
    final local = Live.digits(_phone.text);
    if (_signup && name.length < 2) return snack(context, 'Please enter your name');
    if (local.length < 6 || _full.length > 15) return snack(context, 'Please enter a valid phone number');
    if (_pass.text.length < 6) return snack(context, 'Password must be at least 6 characters');
    setState(() => _busy = true);
    try {
      if (_signup) {
        await Live.I.signUp(name, _full, _pass.text);
      } else {
        await Live.I.logIn(_full, _pass.text);
      }
    } catch (e) {
      if (mounted) snack(context, niceError(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  void _pickCountry() {
    showModalBottomSheet(
      context: context,
      backgroundColor: M.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => SizedBox(
        height: MediaQuery.of(c).size.height * .7,
        child: Column(children: [
          sheetHeader('Choose your country'),
          Expanded(
            child: ListView(children: [
              for (final x in _countries)
                ListTile(
                  leading: Text(x.$1, style: const TextStyle(fontSize: 24)),
                  title: Text(x.$2, style: TextStyle(color: M.ink, fontWeight: FontWeight.w600)),
                  trailing: Text('+${x.$3}', style: TextStyle(color: M.sub, fontWeight: FontWeight.w700)),
                  onTap: () {
                    setState(() => _country = x);
                    Navigator.pop(c);
                  },
                ),
            ]),
          ),
        ]),
      ),
    );
  }

  InputDecoration _dec(String hint, IconData icon, {Widget? suffix}) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: M.muted),
        prefixIcon: Icon(icon, color: M.sub),
        suffixIcon: suffix,
        filled: true,
        fillColor: M.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: M.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: M.line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: M.lime, width: 1.6)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(22, 16, 22, 24), children: [
            FadeSlide(child: Center(child: Mascot(_signup ? 'heart' : 'phone', size: 150))),
            FadeSlide(
              delay: 60,
              child: Text(_signup ? 'Create your account' : 'Welcome back!',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: M.ink, letterSpacing: -.8)),
            ),
            const SizedBox(height: 6),
            FadeSlide(
              delay: 90,
              child: Text(_signup ? 'Like, save and share memes, chat with us and get updates.' : 'Log in with your phone number and password.',
                  textAlign: TextAlign.center, style: TextStyle(color: M.sub, height: 1.4)),
            ),
            const SizedBox(height: 22),
            FadeSlide(
              delay: 120,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: M.line)),
                child: Row(children: [
                  for (final (v, label) in [(true, 'Sign up'), (false, 'Log in')])
                    Expanded(
                      child: Pressable(
                        onTap: () => setState(() => _signup = v),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: _signup == v ? M.lime : Colors.transparent, borderRadius: BorderRadius.circular(18)),
                          child: Text(label, style: TextStyle(color: _signup == v ? M.night : M.ink, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              child: _signup
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 30,
                        style: TextStyle(color: M.ink),
                        decoration: _dec('Your name', Icons.person_rounded).copyWith(counterText: ''),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            Row(children: [
              Pressable(
                onTap: _pickCountry,
                child: Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: M.line)),
                  child: Row(children: [
                    Text(_country.$1, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 6),
                    Text('+${_country.$3}', style: TextStyle(color: M.ink, fontWeight: FontWeight.w700)),
                    Icon(Icons.expand_more_rounded, color: M.sub, size: 20),
                  ]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
                  style: TextStyle(color: M.ink),
                  decoration: _dec('Phone number', Icons.phone_rounded),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _pass,
              obscureText: _hide,
              style: TextStyle(color: M.ink),
              onSubmitted: (_) => _go(),
              decoration: _dec(_signup ? 'Create a password (6+ characters)' : 'Password', Icons.lock_rounded,
                  suffix: IconButton(
                    onPressed: () => setState(() => _hide = !_hide),
                    icon: Icon(_hide ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: M.sub),
                  )),
            ),
            const SizedBox(height: 22),
            _busy
                ? const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: M.lime)))
                : BigButton(_signup ? 'Create account' : 'Log in', icon: Icons.arrow_forward_rounded, onTap: _go),
            const SizedBox(height: 16),
            if (!_signup)
              Text('Forgot your password? Ask a friend to message us from the app, or create a new account with another number.',
                  textAlign: TextAlign.center, style: TextStyle(color: M.muted, fontSize: 12, height: 1.4)),
            if (_signup)
              Text('No SMS needed – your phone number is your login. Remember your password!',
                  textAlign: TextAlign.center, style: TextStyle(color: M.muted, fontSize: 12, height: 1.4)),
          ]),
        ),
      ),
    );
  }
}
