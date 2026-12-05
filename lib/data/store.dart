import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';
import 'content.dart';
import 'live.dart';

/// App state saved on the phone: likes, favourites, languages, theme
class Store extends ChangeNotifier {
  static final Store I = Store._();
  Store._();

  late SharedPreferences _p;
  bool loaded = false;

  bool onboarded = false;
  String uiLang = 'en'; // the app is English
  Set<String> memeLangs = {for (final l in kLangList) l.$1}; // which memes to show
  bool light = false; // dark is the default look
  final Set<String> liked = {};
  final Set<String> favMemes = {};
  final Set<String> favPacks = {};
  final Set<String> addedPacks = {};
  final Set<String> saved = {};
  final List<String> searches = [];

  Future<void> load() async {
    if (loaded) return;
    _p = await SharedPreferences.getInstance();
    onboarded = _p.getBool('onboarded') ?? false;
    uiLang = 'en';
    light = _p.getBool('light') ?? false;
    M.light = light;
    final ml = _p.getStringList('memeLangs');
    if (ml != null && ml.isNotEmpty) memeLangs = ml.toSet();
    liked.addAll(_p.getStringList('liked') ?? []);
    favMemes.addAll(_p.getStringList('favMemes') ?? []);
    favPacks.addAll(_p.getStringList('favPacks') ?? []);
    addedPacks.addAll(_p.getStringList('addedPacks') ?? []);
    saved.addAll(_p.getStringList('saved') ?? []);
    searches.addAll(_p.getStringList('searches') ?? []);
    loaded = true;
  }

  Future<void> save() async {
    await _p.setBool('onboarded', onboarded);
    await _p.setString('uiLang', uiLang);
    await _p.setBool('light', light);
    await _p.setStringList('memeLangs', memeLangs.toList());
    await _p.setStringList('liked', liked.toList());
    await _p.setStringList('favMemes', favMemes.toList());
    await _p.setStringList('favPacks', favPacks.toList());
    await _p.setStringList('addedPacks', addedPacks.toList());
    await _p.setStringList('saved', saved.toList());
    await _p.setStringList('searches', searches.take(8).toList());
    notifyListeners();
  }

  void refresh() => notifyListeners();

  void setLight(bool v) {
    light = v;
    M.light = v;
    save();
  }

  // ── content (filtered by the chosen meme languages) ──
  List<Meme> get memes => kMemes.where((m) => memeLangs.contains(m.lang)).toList();
  List<Meme> get sounds => kSounds.where((m) => memeLangs.contains(m.lang)).toList();
  List<Meme> get featured {
    final f = memes.where((m) => m.featured).toList();
    return f.isNotEmpty ? f : trending.take(5).toList();
  }
  List<Meme> byCat(String cat) => memes.where((m) => m.cat == cat).toList();
  List<Meme> get trending => [...memes]..sort((a, b) => likesOf(b).compareTo(likesOf(a)));
  List<Meme> get fresh => memes.take(30).toList();
  List<Meme> search(String q) {
    final s = q.toLowerCase().trim();
    if (s.isEmpty) return [];
    return memes.where((m) => m.title.toLowerCase().contains(s) || catOf(m.cat).name.values.any((n) => n.toLowerCase().contains(s))).toList();
  }

  int likesOf(Meme m) => m.likes < 0 ? 0 : m.likes;

  void toggleLike(Meme m) {
    final on = !liked.contains(m.id);
    on ? liked.add(m.id) : liked.remove(m.id);
    Live.I.setLike(m, on);
    save();
  }

  void like(Meme m) {
    if (liked.add(m.id)) {
      Live.I.setLike(m, true);
      save();
    }
  }

  void toggleFav(Meme m) {
    favMemes.contains(m.id) ? favMemes.remove(m.id) : favMemes.add(m.id);
    save();
  }

  void toggleFavPack(StickerPack p) {
    favPacks.contains(p.id) ? favPacks.remove(p.id) : favPacks.add(p.id);
    save();
  }

  void addSearch(String q) {
    final s = q.trim();
    if (s.isEmpty) return;
    searches
      ..remove(s)
      ..insert(0, s);
    save();
  }

  static String compact(int n) => NumberFormat.compact(locale: 'en').format(n);
}
