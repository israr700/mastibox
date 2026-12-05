import 'package:flutter/material.dart';

/// Demo content for the UI preview. In the Firebase step this comes from the admin panel.
class Category {
  final String id;
  final Map<String, String> name; // en / ur / hi
  final String? image;
  final String emoji;
  final Color color;
  const Category(this.id, this.name, this.emoji, this.color, {this.image});
}

class Meme {
  final String id, title, lang, cat, url, emoji;
  final int likes, views, sec;
  final Color c1, c2;
  final bool isNew;
  const Meme({required this.id, required this.title, required this.lang, required this.cat, required this.likes, required this.views,
      required this.sec, required this.url, required this.emoji, required this.c1, required this.c2, this.isNew = false});
}

class Sticker {
  final String id;
  final String? image;
  final String emoji;
  final String caption;
  const Sticker(this.id, {this.image, this.emoji = '', this.caption = ''});
}

class StickerPack {
  final String id, name, author;
  final Color color;
  final bool animated;
  final List<Sticker> stickers;
  const StickerPack(this.id, this.name, this.color, this.stickers, {this.author = 'Masti Box', this.animated = false});
}

const kCategories = <Category>[
  Category('funny', {'en': 'Funny', 'ur': 'مزاحیہ', 'hi': 'फ़नी'}, '😂', Color(0xFFFFC83D), image: 'assets/images/cat_funny.webp'),
  Category('dosti', {'en': 'Dosti', 'ur': 'دوستی', 'hi': 'दोस्ती'}, '🤝', Color(0xFFC8F560), image: 'assets/images/cat_dosti.webp'),
  Category('love', {'en': 'Love', 'ur': 'محبت', 'hi': 'प्यार'}, '❤️', Color(0xFFFF3D6E), image: 'assets/images/cat_love.webp'),
  Category('reactions', {'en': 'Reactions', 'ur': 'ری ایکشن', 'hi': 'रिएक्शन'}, '😮', Color(0xFFFFB020), image: 'assets/images/cat_reactions.webp'),
  Category('birthday', {'en': 'Birthday', 'ur': 'سالگرہ', 'hi': 'बर्थडे'}, '🎂', Color(0xFFFF7A1A), image: 'assets/images/cat_birthday.webp'),
  Category('eid', {'en': 'Eid', 'ur': 'عید', 'hi': 'ईद'}, '🌙', Color(0xFFFFD84D), image: 'assets/images/cat_eid.webp'),
  Category('cricket', {'en': 'Cricket', 'ur': 'کرکٹ', 'hi': 'क्रिकेट'}, '🏏', Color(0xFF2ED47A), image: 'assets/images/cat_cricket.webp'),
  Category('office', {'en': 'Office', 'ur': 'آفس', 'hi': 'ऑफ़िस'}, '💼', Color(0xFFFF8C42), image: 'assets/images/cat_office.webp'),
  Category('school', {'en': 'School', 'ur': 'سکول', 'hi': 'स्कूल'}, '📚', Color(0xFF4FC3F7), image: 'assets/images/cat_school.webp'),
  Category('shaadi', {'en': 'Shaadi', 'ur': 'شادی', 'hi': 'शादी'}, '💍', Color(0xFFFFB347), image: 'assets/images/cat_shaadi.webp'),
];

Category catOf(String id) => kCategories.firstWhere((c) => c.id == id, orElse: () => kCategories.first);

const kMemes = <Meme>[
  Meme(id: 'm1', title: 'Jab ammi ne report card dekh liya', lang: 'ur', cat: 'funny', likes: 39685, views: 436535, sec: 38, url: 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4', emoji: '😱', c1: const Color(0xFFFFC93C), c2: const Color(0xFFFF8A3C), isNew: true),
  Meme(id: 'm2', title: 'Exam se pehle wali raat', lang: 'ur', cat: 'school', likes: 15101, views: 90606, sec: 12, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4', emoji: '📚', c1: const Color(0xFFFF6B4A), c2: const Color(0xFFF2456B), isNew: false),
  Meme(id: 'm3', title: 'Dost jab kehta hai "bas 5 minute"', lang: 'ur', cat: 'dosti', likes: 2029, views: 10145, sec: 40, url: 'https://test-videos.co.uk/vids/jellyfish/mp4/h264/360/Jellyfish_360_10s_1MB.mp4', emoji: '⏳', c1: const Color(0xFF2EC4A6), c2: const Color(0xFF1F8FCF), isNew: false),
  Meme(id: 'm4', title: 'Shaadi mein khana khulte hi', lang: 'ur', cat: 'shaadi', likes: 42022, views: 462242, sec: 45, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', emoji: '🍗', c1: const Color(0xFF14213D), c2: const Color(0xFF3A5BA0), isNew: false),
  Meme(id: 'm5', title: 'Bijli wapas aa gayi!', lang: 'ur', cat: 'funny', likes: 845, views: 10140, sec: 10, url: 'https://test-videos.co.uk/vids/sintel/mp4/h264/360/Sintel_360_10s_1MB.mp4', emoji: '💡', c1: const Color(0xFFFFB36B), c2: const Color(0xFFFF5E7E), isNew: true),
  Meme(id: 'm6', title: 'Last ball pe 6 chahiye', lang: 'ur', cat: 'cricket', likes: 443, views: 3101, sec: 44, url: 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4', emoji: '🏏', c1: const Color(0xFF8BD450), c2: const Color(0xFF2EA66B), isNew: false),
  Meme(id: 'm7', title: 'Boss ka call chhutti wale din', lang: 'ur', cat: 'office', likes: 33404, views: 367444, sec: 43, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4', emoji: '📞', c1: const Color(0xFF4FC3F7), c2: const Color(0xFF2962FF), isNew: false),
  Meme(id: 'm8', title: 'Ye kya keh diya tum ne', lang: 'ur', cat: 'reactions', likes: 1000, views: 8000, sec: 37, url: 'https://test-videos.co.uk/vids/jellyfish/mp4/h264/360/Jellyfish_360_10s_1MB.mp4', emoji: '😳', c1: const Color(0xFFFFC93C), c2: const Color(0xFFFF8A3C), isNew: false),
  Meme(id: 'm9', title: 'Eidi ginte hue', lang: 'ur', cat: 'eid', likes: 218, views: 2398, sec: 23, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', emoji: '💸', c1: const Color(0xFFFF6B4A), c2: const Color(0xFFF2456B), isNew: true),
  Meme(id: 'm10', title: 'Jab woh "seen" kar ke reply na kare', lang: 'ur', cat: 'love', likes: 1866, views: 14928, sec: 26, url: 'https://test-videos.co.uk/vids/sintel/mp4/h264/360/Sintel_360_10s_1MB.mp4', emoji: '💔', c1: const Color(0xFF2EC4A6), c2: const Color(0xFF1F8FCF), isNew: false),
  Meme(id: 'm11', title: 'Cake kaatne se pehle sab ki mehnat', lang: 'ur', cat: 'birthday', likes: 36612, views: 146448, sec: 10, url: 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4', emoji: '🎂', c1: const Color(0xFF14213D), c2: const Color(0xFF3A5BA0), isNew: false),
  Meme(id: 'm12', title: 'Rishta wali aunty ki entry', lang: 'ur', cat: 'funny', likes: 642, views: 5136, sec: 30, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4', emoji: '👀', c1: const Color(0xFFFFB36B), c2: const Color(0xFFFF5E7E), isNew: false),
  Meme(id: 'm13', title: 'जब मम्मी ने चप्पल उठाई', lang: 'hi', cat: 'funny', likes: 473, views: 3311, sec: 19, url: 'https://test-videos.co.uk/vids/jellyfish/mp4/h264/360/Jellyfish_360_10s_1MB.mp4', emoji: '🩴', c1: const Color(0xFF8BD450), c2: const Color(0xFF2EA66B), isNew: true),
  Meme(id: 'm14', title: 'टीचर: कल टेस्ट है', lang: 'hi', cat: 'school', likes: 33801, views: 338010, sec: 32, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', emoji: '📝', c1: const Color(0xFF4FC3F7), c2: const Color(0xFF2962FF), isNew: false),
  Meme(id: 'm15', title: 'दोस्त की शादी में नागिन डांस', lang: 'hi', cat: 'dosti', likes: 499, views: 3992, sec: 27, url: 'https://test-videos.co.uk/vids/sintel/mp4/h264/360/Sintel_360_10s_1MB.mp4', emoji: '🐍', c1: const Color(0xFFFFC93C), c2: const Color(0xFFFF8A3C), isNew: false),
  Meme(id: 'm16', title: 'सोमवार सुबह का मूड', lang: 'hi', cat: 'office', likes: 23395, views: 93580, sec: 32, url: 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4', emoji: '😴', c1: const Color(0xFFFF6B4A), c2: const Color(0xFFF2456B), isNew: false),
  Meme(id: 'm17', title: 'भाई ने आउट होकर बैट फेंका', lang: 'hi', cat: 'cricket', likes: 683, views: 3415, sec: 6, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4', emoji: '😤', c1: const Color(0xFF2EC4A6), c2: const Color(0xFF1F8FCF), isNew: true),
  Meme(id: 'm18', title: 'अरे वाह! क्या बात है', lang: 'hi', cat: 'reactions', likes: 33470, views: 200820, sec: 41, url: 'https://test-videos.co.uk/vids/jellyfish/mp4/h264/360/Jellyfish_360_10s_1MB.mp4', emoji: '🤩', c1: const Color(0xFF14213D), c2: const Color(0xFF3A5BA0), isNew: false),
  Meme(id: 'm19', title: 'पापा की परी', lang: 'hi', cat: 'love', likes: 971, views: 5826, sec: 32, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', emoji: '🧚', c1: const Color(0xFFFFB36B), c2: const Color(0xFFFF5E7E), isNew: false),
  Meme(id: 'm20', title: 'बर्थडे पर दोस्तों की मार', lang: 'hi', cat: 'birthday', likes: 10635, views: 106350, sec: 19, url: 'https://test-videos.co.uk/vids/sintel/mp4/h264/360/Sintel_360_10s_1MB.mp4', emoji: '🥳', c1: const Color(0xFF8BD450), c2: const Color(0xFF2EA66B), isNew: false),
  Meme(id: 'm21', title: 'जब वाई-फाई चला गया', lang: 'hi', cat: 'funny', likes: 20681, views: 82724, sec: 19, url: 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4', emoji: '📶', c1: const Color(0xFF4FC3F7), c2: const Color(0xFF2962FF), isNew: true),
  Meme(id: 'm22', title: 'रिश्तेदार: बेटा क्या कर रहे हो आजकल?', lang: 'hi', cat: 'shaadi', likes: 967, views: 3868, sec: 15, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4', emoji: '🙄', c1: const Color(0xFFFFC93C), c2: const Color(0xFFFF8A3C), isNew: false),
  Meme(id: 'm23', title: 'Me pretending to work', lang: 'en', cat: 'funny', likes: 31936, views: 127744, sec: 45, url: 'https://test-videos.co.uk/vids/jellyfish/mp4/h264/360/Jellyfish_360_10s_1MB.mp4', emoji: '💻', c1: const Color(0xFFFF6B4A), c2: const Color(0xFFF2456B), isNew: false),
  Meme(id: 'm24', title: 'When the meeting could have been an email', lang: 'en', cat: 'office', likes: 22419, views: 112095, sec: 10, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', emoji: '📧', c1: const Color(0xFF2EC4A6), c2: const Color(0xFF1F8FCF), isNew: false),
  Meme(id: 'm25', title: 'Wait… what?', lang: 'en', cat: 'reactions', likes: 569, views: 2276, sec: 44, url: 'https://test-videos.co.uk/vids/sintel/mp4/h264/360/Sintel_360_10s_1MB.mp4', emoji: '🤯', c1: const Color(0xFF14213D), c2: const Color(0xFF3A5BA0), isNew: true),
  Meme(id: 'm26', title: 'Best friends at 3 AM', lang: 'en', cat: 'dosti', likes: 27359, views: 164154, sec: 43, url: 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4', emoji: '🌙', c1: const Color(0xFFFFB36B), c2: const Color(0xFFFF5E7E), isNew: false),
  Meme(id: 'm27', title: 'When the teacher says "group project"', lang: 'en', cat: 'school', likes: 2181, views: 21810, sec: 17, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4', emoji: '😩', c1: const Color(0xFF8BD450), c2: const Color(0xFF2EA66B), isNew: false),
  Meme(id: 'm28', title: 'Single and loving the snacks', lang: 'en', cat: 'love', likes: 831, views: 5817, sec: 18, url: 'https://test-videos.co.uk/vids/jellyfish/mp4/h264/360/Jellyfish_360_10s_1MB.mp4', emoji: '🍿', c1: const Color(0xFF4FC3F7), c2: const Color(0xFF2962FF), isNew: false),
  Meme(id: 'm29', title: 'Rain stopped play. Again.', lang: 'en', cat: 'cricket', likes: 849, views: 8490, sec: 36, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', emoji: '🌧️', c1: const Color(0xFFFFC93C), c2: const Color(0xFFFF8A3C), isNew: true),
  Meme(id: 'm30', title: 'Another year of not adulting', lang: 'en', cat: 'birthday', likes: 521, views: 2605, sec: 12, url: 'https://test-videos.co.uk/vids/sintel/mp4/h264/360/Sintel_360_10s_1MB.mp4', emoji: '🎈', c1: const Color(0xFFFF6B4A), c2: const Color(0xFFF2456B), isNew: false),
  Meme(id: 'm31', title: 'Diet starts tomorrow', lang: 'en', cat: 'funny', likes: 36577, views: 256039, sec: 31, url: 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4', emoji: '🍕', c1: const Color(0xFF2EC4A6), c2: const Color(0xFF1F8FCF), isNew: false),
  Meme(id: 'm32', title: 'Family photo takes 40 attempts', lang: 'en', cat: 'eid', likes: 30578, views: 244624, sec: 39, url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4', emoji: '📸', c1: const Color(0xFF14213D), c2: const Color(0xFF3A5BA0), isNew: false),
];

const kPacks = <StickerPack>[
  StickerPack('p1', 'Masti Mascot', Color(0xFFC8F560), [
    Sticker('s1', image: 'assets/images/mascot_laugh.webp'),
    Sticker('s2', image: 'assets/images/mascot_phone.webp'),
    Sticker('s3', image: 'assets/images/mascot_heart.webp'),
    Sticker('s4', image: 'assets/images/mascot_sleep.webp'),
    Sticker('s5', image: 'assets/images/mascot_search.webp'),
    Sticker('s6', image: 'assets/images/mascot_sad.webp'),
  ]),
  StickerPack('p5', '3D Fun', Color(0xFFFF7A1A), [
    Sticker('s27', image: 'assets/images/cat_funny.webp'),
    Sticker('s28', image: 'assets/images/cat_reactions.webp'),
    Sticker('s29', image: 'assets/images/cat_love.webp'),
    Sticker('s30', image: 'assets/images/cat_dosti.webp'),
    Sticker('s31', image: 'assets/images/cat_birthday.webp'),
    Sticker('s32', image: 'assets/images/cat_eid.webp'),
  ]),
  StickerPack('p2', 'Desi Reactions', Color(0xFFFF6B4A), [
    Sticker('s8', emoji: '😂', caption: 'Hahaha!'),
    Sticker('s9', emoji: '🙄', caption: 'Bas kar'),
    Sticker('s10', emoji: '😎', caption: 'Kya baat'),
    Sticker('s11', emoji: '🤥', caption: 'Chal jhoota'),
    Sticker('s12', emoji: '😤', caption: 'Ghussa'),
    Sticker('s13', emoji: '🥲', caption: 'Dil toota'),
    Sticker('s14', emoji: '🤯', caption: 'Dimagh kharab'),
    Sticker('s15', emoji: '😴', caption: 'So jao'),
  ], animated: true),
  StickerPack('p3', 'Dosti Pack', Color(0xFF2EC4A6), [
    Sticker('s16', emoji: '🤝', caption: 'Yaar hai'),
    Sticker('s17', emoji: '🫂', caption: 'Jhappi'),
    Sticker('s18', emoji: '🍔', caption: 'Treat de'),
    Sticker('s19', emoji: '📞', caption: 'Call kar'),
    Sticker('s20', emoji: '🏃', caption: 'Aa ja'),
    Sticker('s21', emoji: '🎉', caption: 'Party!'),
  ]),
  StickerPack('p4', 'Eid & Events', Color(0xFF3A5BA0), [
    Sticker('s22', emoji: '🌙', caption: 'Eid Mubarak'),
    Sticker('s23', emoji: '💸', caption: 'Eidi do'),
    Sticker('s24', emoji: '🎂', caption: 'Happy B\'day'),
    Sticker('s25', emoji: '💍', caption: 'Mubarak ho'),
    Sticker('s26', emoji: '🏏', caption: 'Pakistan!'),
  ]),
];
