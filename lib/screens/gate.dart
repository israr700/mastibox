import 'package:flutter/material.dart';
import '../data/live.dart';
import '../data/native.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'auth.dart';
import 'shell.dart';

/// Decides what to show: app closed by admin → blocked → sign in → the app
class Gate extends StatefulWidget {
  const Gate({super.key});
  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> {
  bool _asked = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Live.I,
      builder: (_, __) {
        final l = Live.I;
        final Widget page;
        if (!l.appOpen) {
          page = _Message(
            key: const ValueKey('closed'),
            pose: 'sleep',
            title: 'We\'ll be back soon',
            text: l.closedMsg.isNotEmpty ? l.closedMsg : 'Memzy is getting an upgrade right now. Please check again in a little while. 🛠️',
          );
        } else if (!l.signedIn) {
          page = const AuthScreen(key: ValueKey('auth'));
        } else if (!l.profileLoaded) {
          page = const Scaffold(key: ValueKey('wait'), body: Center(child: CircularProgressIndicator(color: M.lime)));
        } else if (l.blocked) {
          page = _Message(
            key: const ValueKey('blocked'),
            pose: 'sad',
            title: 'Account blocked',
            text: 'Your account has been blocked by the Memzy team.${l.supportEmail.isNotEmpty ? '\nContact: ${l.supportEmail}' : ''}',
            action: TextButton(onPressed: l.logOut, child: Text('Log out', style: TextStyle(color: M.sub, fontWeight: FontWeight.w700))),
          );
        } else {
          if (!_asked) {
            _asked = true;
            Future.delayed(const Duration(seconds: 2), Native.askNotifyPermission);
          }
          page = const Shell(key: ValueKey('shell'));
        }
        return AnimatedSwitcher(duration: const Duration(milliseconds: 400), child: page);
      },
    );
  }
}

class _Message extends StatelessWidget {
  final String pose, title, text;
  final Widget? action;
  const _Message({super.key, required this.pose, required this.title, required this.text, this.action});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: GlowBackground(child: Center(child: SingleChildScrollView(child: EmptyState(pose: pose, title: title, text: text, action: action)))),
      );
}
