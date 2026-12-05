import 'data/content.dart';

/// The app is English everywhere (international). Meme languages are chosen separately.
bool get isRtl => false;

String tr(String en) => en;

String catName(Category c) => c.name['en'] ?? c.id;
