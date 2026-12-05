import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint;
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import 'content.dart';
import 'native.dart';

final _db = FirebaseFirestore.instance;
final _auth = FirebaseAuth.instance;

class Notif {
  final String id, title, body;
  final DateTime time;
  final bool personal;
  Notif(this.id, this.title, this.body, this.time, this.personal);
}

/// Everything that comes from Firebase, live (real-time listeners).
class Live extends ChangeNotifier {
  static final Live I = Live._();
  Live._();

  // content
  List<Category> cats = [], allCats = [];
  List<Meme> memes = [], sounds = [];
  List<StickerPack> packs = [];
  bool contentReady = false;
  String contentError = '';
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _memeDocs = [];

  // app settings from admin
  bool appOpen = true;
  String closedMsg = '';
  String notice = '';
  bool noticeOn = false;
  String supportEmail = '';

  // account
  User? user;
  Map<String, dynamic> profile = {};
  bool profileLoaded = false;
  bool get signedIn => user != null && !user!.isAnonymous;
  bool get blocked => profile['blocked'] == true;
  String get name => (profile['name'] ?? user?.displayName ?? '') as String;
  String get phone => (profile['phone'] ?? '') as String;

  // notifications + support chat
  List<Notif> _all = [], _mine = [];
  List<Notif> get notifs => [..._all, ..._mine]..sort((a, b) => b.time.compareTo(a.time));
  DateTime lastRead = DateTime.fromMillisecondsSinceEpoch(0);
  int get unreadNotifs => notifs.where((n) => n.time.isAfter(lastRead)).length;
  int unreadChat = 0;

  final _subs = <StreamSubscription>[];
  final _userSubs = <StreamSubscription>[];
  late SharedPreferences _p;
  bool _started = false;
  bool _chatSeen = false;
  DateTime _notified = DateTime.now();

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _p = await SharedPreferences.getInstance();
    lastRead = DateTime.fromMillisecondsSinceEpoch(_p.getInt('notifRead') ?? 0);
    final n = _p.getInt('notified');
    _notified = n == null ? DateTime.now() : DateTime.fromMillisecondsSinceEpoch(n);

    _subs.add(_db.collection('config').doc('app').snapshots().listen((d) {
      final m = d.data() ?? {};
      appOpen = m['appOpen'] != false;
      closedMsg = (m['closedMsg'] ?? '') as String;
      notice = (m['notice'] ?? '') as String;
      noticeOn = m['noticeOn'] == true;
      supportEmail = (m['supportEmail'] ?? '') as String;
      notifyListeners();
    }, onError: (_) {}));

    _subs.add(_db.collection('categories').orderBy('order').snapshots().listen((s) {
      allCats = s.docs.map((d) => Category.fromDoc(d.id, d.data())).toList();
      cats = [
        for (var i = 0; i < s.docs.length; i++)
          if (s.docs[i].data()['enabled'] != false) allCats[i],
      ];
      _parseMemes();
    }, onError: _err));

    _subs.add(_db.collection('memes').where('enabled', isEqualTo: true).limit(1500).snapshots().listen((s) {
      _memeDocs = s.docs;
      _parseMemes();
    }, onError: _err));

    _subs.add(_db.collection('packs').where('enabled', isEqualTo: true).snapshots().listen((s) {
      packs = s.docs.map((d) => StickerPack.fromDoc(d.id, d.data())).where((p) => p.stickers.length >= 3).toList()
        ..sort((a, b) => a.order.compareTo(b.order));
      notifyListeners();
    }, onError: _err));

    _subs.add(_auth.authStateChanges().listen(_onUser));
  }

  void _err(Object e) {
    contentError = e.toString();
    contentReady = true;
    notifyListeners();
  }

  void _parseMemes() {
    final all = _memeDocs.map((d) => Meme.fromDoc(d.id, d.data())).where((m) => m.url.isNotEmpty).toList()
      ..sort((a, b) => b.created.compareTo(a.created));
    memes = all.where((m) => !m.sound).toList();
    sounds = all.where((m) => m.sound).toList();
    contentReady = true;
    contentError = '';
    notifyListeners();
  }

  void _onUser(User? u) {
    for (final s in _userSubs) {
      s.cancel();
    }
    _userSubs.clear();
    user = u;
    profile = {};
    profileLoaded = false;
    _all = [];
    _mine = [];
    unreadChat = 0;
    _chatSeen = false;
    notifyListeners();
    if (u == null || u.isAnonymous) return;

    final me = _db.collection('users').doc(u.uid);
    _userSubs.add(me.snapshots().listen((d) {
      profile = d.data() ?? {};
      profileLoaded = true;
      notifyListeners();
    }, onError: (_) {
      profileLoaded = true;
      notifyListeners();
    }));
    me.update({'lastSeen': FieldValue.serverTimestamp()}).catchError((_) {});

    _userSubs.add(_db.collection('notifications').orderBy('time', descending: true).limit(30).snapshots().listen((s) {
      _all = s.docs.map((d) => _notif(d, false)).toList();
      _afterNotifs();
    }, onError: (_) {}));
    _userSubs.add(me.collection('inbox').orderBy('time', descending: true).limit(30).snapshots().listen((s) {
      _mine = s.docs.map((d) => _notif(d, true)).toList();
      _afterNotifs();
    }, onError: (_) {}));
    _userSubs.add(_db.collection('chats').doc(u.uid).snapshots().listen((d) {
      final before = unreadChat;
      unreadChat = ((d.data()?['unreadUser'] ?? 0) as num).toInt();
      final first = !_chatSeen;
      _chatSeen = true;
      if (!first && unreadChat > before && d.data()?['lastFrom'] == 'admin') {
        Native.notify(9000, 'Memzy Support', (d.data()?['lastMsg'] ?? 'New reply') as String);
      }
      notifyListeners();
    }, onError: (_) {}));
  }

  Notif _notif(QueryDocumentSnapshot<Map<String, dynamic>> d, bool personal) {
    final m = d.data();
    return Notif(d.id, (m['title'] ?? 'Memzy') as String, (m['body'] ?? '') as String,
        (m['time'] as Timestamp?)?.toDate() ?? DateTime.now(), personal);
  }

  /// Pop a phone notification for anything new since last time
  void _afterNotifs() {
    final fresh = notifs.where((n) => n.time.isAfter(_notified)).toList();
    for (final n in fresh.take(3)) {
      Native.notify(n.id.hashCode & 0x7fffffff, n.title, n.body);
    }
    if (fresh.isNotEmpty) {
      _notified = fresh.first.time;
      _p.setInt('notified', _notified.millisecondsSinceEpoch);
    }
    notifyListeners();
  }

  void markNotifsRead() {
    lastRead = DateTime.now();
    _p.setInt('notifRead', lastRead.millisecondsSinceEpoch);
    notifyListeners();
  }

  // ── account ──
  static String digits(String phone) => phone.replaceAll(RegExp(r'[^0-9]'), '');
  static String _email(String phone) => '${digits(phone)}@$kPhoneDomain';

  Future<void> signUp(String name, String phone, String password) async {
    final c = await _auth.createUserWithEmailAndPassword(email: _email(phone), password: password);
    await c.user!.updateDisplayName(name);
    await _db.collection('users').doc(c.user!.uid).set({
      'name': name,
      'phone': '+${digits(phone)}',
      'blocked': false,
      'createdAt': FieldValue.serverTimestamp(),
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  Future<void> logIn(String phone, String password) => _auth.signInWithEmailAndPassword(email: _email(phone), password: password);

  Future<void> logOut() => _auth.signOut();

  Future<void> updateName(String n) async {
    if (user == null) return;
    await user!.updateDisplayName(n);
    await _db.collection('users').doc(user!.uid).update({'name': n});
  }

  // ── counters (likes / views / shares / pack adds) ──
  final _viewed = <String>{};

  Future<void> setLike(Meme m, bool on) async {
    final u = user;
    if (u == null || blocked) return;
    final ref = _db.collection('memes').doc(m.id);
    try {
      if (on) {
        await ref.collection('likes').doc(u.uid).set({'t': FieldValue.serverTimestamp()});
        await ref.update({'likes': FieldValue.increment(1)});
      } else {
        await ref.collection('likes').doc(u.uid).delete();
        await ref.update({'likes': FieldValue.increment(-1)});
      }
    } catch (_) {}
  }

  void view(Meme m) {
    if (user == null || blocked || !_viewed.add(m.id)) return;
    _db.collection('memes').doc(m.id).update({'views': FieldValue.increment(1)}).catchError((_) {});
  }

  void shared(Meme m) {
    if (user == null || blocked) return;
    _db.collection('memes').doc(m.id).update({'shares': FieldValue.increment(1)}).catchError((_) {});
  }

  void packAdded(StickerPack p) {
    if (user == null || blocked) return;
    _db.collection('packs').doc(p.id).update({'downloads': FieldValue.increment(1)}).catchError((_) {});
  }

  Future<void> reportMeme(Meme m, String reason) async {
    final u = user;
    if (u == null) return;
    await _db.collection('reports').add({'memeId': m.id, 'reason': reason, 'uid': u.uid, 'time': FieldValue.serverTimestamp()});
  }

  // ── support chat ──
  CollectionReference<Map<String, dynamic>> get chatMessages => _db.collection('chats').doc(user!.uid).collection('messages');

  Future<void> sendChat(String text, {String kind = 'chat'}) async {
    final u = user!;
    await chatMessages.add({'text': text, 'from': 'user', 'kind': kind, 'time': FieldValue.serverTimestamp()});
    await _db.collection('chats').doc(u.uid).set({
      'name': name,
      'phone': phone,
      'lastMsg': kind == 'bug' ? '🐞 $text' : text,
      'lastFrom': 'user',
      'lastTime': FieldValue.serverTimestamp(),
      'unreadAdmin': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  void chatOpened() {
    final u = user;
    if (u == null || unreadChat == 0) return;
    unreadChat = 0;
    notifyListeners();
    _db.collection('chats').doc(u.uid).set({'unreadUser': 0}, SetOptions(merge: true)).catchError((_) {});
  }
}

/// Friendly error text for sign-in / Firebase errors
String niceError(Object e) {
  final s = e.toString();
  if (s.contains('email-already-in-use')) return 'This phone number already has an account. Please log in.';
  if (s.contains('invalid-credential') || s.contains('wrong-password') || s.contains('user-not-found')) {
    return 'Wrong phone number or password.';
  }
  if (s.contains('weak-password')) return 'Password is too weak – use at least 6 characters.';
  if (s.contains('too-many-requests')) return 'Too many tries. Please wait a few minutes.';
  if (s.contains('network')) return 'No internet connection.';
  if (s.contains('permission-denied')) return 'Not allowed right now.';
  debugPrint(s);
  return s.replaceAll(RegExp(r'^\[[^\]]+\]\s*'), '');
}
