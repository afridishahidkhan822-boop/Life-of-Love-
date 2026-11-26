import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// সব সংখ্যা এক জায়গায়, যাতে পরে সহজে বদলানো যায়।
class AppConfig {
  static const String appName = 'Life of Love';

  // কয়েন
  static const int coinsPerTaka = 10; // 1,000 কয়েন = 100 টাকা
  static const int signupBonusCoins = 1000;
  static const double withdrawFeePercent = 10; // কয়েন ভাঙালে ১০% ফি
  static const double giftCommissionPercent = 20; // TODO: আপনার সাথে ঠিক করা হবে

  // সোশ্যাল ফলো বোনাস (প্রতিটা একবারই পাওয়া যাবে)
  static const int facebookFollowCoins = 100;
  static const int instagramFollowCoins = 100;
  static const int youtubeSubscribeCoins = 300;

  // রেফার
  static const int referralTargetCount = 20;
  static const int referralRewardTaka = 1500;
  static const int referralMinActiveHours = 48;
  static const int referralMinLiveHours = 10;

  // সোশ্যাল লিংক (অ্যাকাউন্ট খোলা হলে এখানে বসবে)
  static const String facebookUrl = 'https://facebook.com/YOUR_PAGE';
  static const String instagramUrl = 'https://instagram.com/YOUR_PAGE';
  static const String youtubeUrl = 'https://youtube.com/@YOUR_CHANNEL';

  static int coinsToTaka(int coins) => coins ~/ coinsPerTaka;

  /// ফি কেটে ব্যবহারকারী কত টাকা পাবে
  static double withdrawNetTaka(int coins) =>
      coins / coinsPerTaka * (1 - withdrawFeePercent / 100);
}



class AppColors {
  static const pink = Color(0xFFE91E63);
  static const purple = Color(0xFF4A148C);
  static const gold = Color(0xFFFFC107);
  static const bg = Color(0xFFFFF7FA);
  static const gradient = LinearGradient(
    colors: [pink, purple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.pink,
    primary: AppColors.pink,
    secondary: AppColors.purple,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.purple,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}


class Room {
  final String id;
  final String title;
  final String language;
  final String hostName;
  final int listeners;
  final int speakers;

  const Room({
    required this.id,
    required this.title,
    required this.language,
    required this.hostName,
    required this.listeners,
    required this.speakers,
  });
}

/// সাময়িক নমুনা ডেটা। পরে Firebase থেকে আসবে।
const sampleRooms = <Room>[
  Room(id: '1', title: 'বাংলা আড্ডা', language: 'বাংলা', hostName: 'Rafi', listeners: 24, speakers: 4),
  Room(id: '2', title: 'English Practice', language: 'English', hostName: 'Anna', listeners: 51, speakers: 6),
  Room(id: '3', title: '日本語を話そう', language: '日本語', hostName: 'Yuki', listeners: 18, speakers: 3),
  Room(id: '4', title: '한국어 친구', language: '한국어', hostName: 'Min', listeners: 33, speakers: 5),
  Room(id: '5', title: 'हिंदी गपशप', language: 'हिन्दी', hostName: 'Aman', listeners: 12, speakers: 2),
];

const languages = ['সব', 'বাংলা', 'English', '日本語', '한국어', 'हिन्दी'];



/// একজন রেফার করা ব্যক্তি। পরে ডেটাবেস থেকে আসবে।
class Referral {
  final String name;
  final int activeHours;
  final int liveHours;

  const Referral({
    required this.name,
    required this.activeHours,
    required this.liveHours,
  });

  /// শর্ত পূরণ হলেই গণনায় ধরা হবে
  bool get qualified =>
      activeHours >= AppConfig.referralMinActiveHours &&
      liveHours >= AppConfig.referralMinLiveHours;
}

/// নমুনা ডেটা (শুধু দেখানোর জন্য)
const sampleReferrals = <Referral>[
  Referral(name: 'Sakib', activeHours: 60, liveHours: 12),
  Referral(name: 'Nusrat', activeHours: 50, liveHours: 11),
  Referral(name: 'Tamim', activeHours: 20, liveHours: 3),
  Referral(name: 'Mim', activeHours: 49, liveHours: 4),
];



/// রুমের ডেটা কোথা থেকে আসে তার চুক্তি।
/// এখন InMemory, পরে FirebaseRoomRepository বানিয়ে শুধু নিচের `roomRepository` বদলাতে হবে।
abstract class RoomRepository extends ChangeNotifier {
  List<Room> get rooms;
  Future<Room> createRoom({
    required String title,
    required String language,
    required String hostName,
  });
}

class InMemoryRoomRepository extends RoomRepository {
  final List<Room> _rooms = [...sampleRooms];

  @override
  List<Room> get rooms => List.unmodifiable(_rooms);

  @override
  Future<Room> createRoom({
    required String title,
    required String language,
    required String hostName,
  }) async {
    final room = Room(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      language: language,
      hostName: hostName,
      listeners: 0,
      speakers: 1,
    );
    _rooms.insert(0, room);
    notifyListeners();
    return room;
  }
}

final RoomRepository roomRepository = InMemoryRoomRepository();



class ReferralCard extends StatelessWidget {
  const ReferralCard({super.key});

  // পরে লগইন করা ব্যবহারকারীর আসল কোড বসবে
  static const _code = 'LOL-4821';

  @override
  Widget build(BuildContext context) {
    final done = sampleReferrals.where((r) => r.qualified).length;
    final target = AppConfig.referralTargetCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('বন্ধুদের রেফার করুন',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.purple)),
            const SizedBox(height: 6),
            Text(
                '$target জন বন্ধু শর্ত পূরণ করলে ${AppConfig.referralRewardTaka} টাকা পাবেন। '
                'শর্ত: ${AppConfig.referralMinActiveHours} ঘণ্টা অ্যাকাউন্ট সক্রিয় ও '
                '${AppConfig.referralMinLiveHours} ঘণ্টা লাইভে থাকা।'),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (done / target).clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: AppColors.pink,
            ),
            const SizedBox(height: 6),
            Text('$done / $target জন সম্পন্ন'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('আপনার কোড: $_code',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    Clipboard.setData(const ClipboardData(text: _code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('কোড কপি হয়েছে')),
                    );
                  },
                  child: const Text('কপি'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final r in sampleReferrals)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  r.qualified ? Icons.check_circle : Icons.hourglass_bottom,
                  color: r.qualified ? Colors.green : AppColors.gold,
                ),
                title: Text(r.name),
                subtitle: Text(
                    'সক্রিয় ${r.activeHours} ঘণ্টা, লাইভ ${r.liveHours} ঘণ্টা'),
              ),
          ],
        ),
      ),
    );
  }
}



/// ফেসবুক/ইনস্টাগ্রাম/ইউটিউব ফলো বোনাস।
/// ফেসবুক ও ইনস্টাগ্রামে ফলো যাচাই করা যায় না, তাই ব্যবহারকারী "ফলো করেছি" চাপলে কয়েন যোগ হয়।
/// ইউটিউবে পরে YouTube API দিয়ে আসল যাচাই বসবে (TODO)।
class BonusScreen extends StatefulWidget {
  const BonusScreen({super.key});

  @override
  State<BonusScreen> createState() => _BonusScreenState();
}

class _BonusScreenState extends State<BonusScreen> {
  final Set<String> _claimed = {}; // পরে ডেটাবেসে থাকবে
  final Set<String> _opened = {};

  Future<void> _open(String key, String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    setState(() => _opened.add(key));
  }

  void _claim(String key, int coins) {
    setState(() => _claimed.add(key));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$coins কয়েন যোগ হয়েছে!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      ('facebook', 'Facebook', Icons.facebook, AppConfig.facebookUrl,
          AppConfig.facebookFollowCoins),
      ('instagram', 'Instagram', Icons.camera_alt_rounded,
          AppConfig.instagramUrl, AppConfig.instagramFollowCoins),
      ('youtube', 'YouTube', Icons.play_circle_fill_rounded,
          AppConfig.youtubeUrl, AppConfig.youtubeSubscribeCoins),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('ফ্রি কয়েন নিন',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.purple)),
        const SizedBox(height: 6),
        const Text('আমাদের পেজ ফলো করুন, প্রতিটার জন্য একবার কয়েন পাবেন।'),
        const SizedBox(height: 16),
        for (final it in items)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(it.$3, size: 36, color: AppColors.pink),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(it.$2,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        Text('${it.$5} কয়েন',
                            style: const TextStyle(color: AppColors.purple)),
                      ],
                    ),
                  ),
                  if (_claimed.contains(it.$1))
                    const Icon(Icons.check_circle, color: Colors.green)
                  else if (_opened.contains(it.$1))
                    FilledButton(
                      onPressed: () => _claim(it.$1, it.$5),
                      child: const Text('ফলো করেছি'),
                    )
                  else
                    OutlinedButton(
                      onPressed: () => _open(it.$1, it.$4),
                      child: const Text('ফলো করুন'),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        const ReferralCard(),
      ],
    );
  }
}



class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const balance = AppConfig.signupBonusCoins; // পরে ডেটাবেস থেকে আসবে
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('আপনার কয়েন',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.monetization_on_rounded,
                      color: AppColors.gold, size: 36),
                  const SizedBox(width: 8),
                  Text('$balance',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 4),
              Text('≈ ${AppConfig.coinsToTaka(balance)} টাকা',
                  style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: const Text('কয়েন কিনুন'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.currency_exchange),
                label: const Text('টাকায় তুলুন'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'কয়েন ভাঙালে ${AppConfig.withdrawFeePercent.toStringAsFixed(0)}% ফি কাটা হবে। '
              'যেমন ১০,০০০ কয়েন = ${AppConfig.withdrawNetTaka(10000).toStringAsFixed(0)} টাকা (ফি কেটে)।',
            ),
          ),
        ),
      ],
    );
  }
}



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _lang = 'সব';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: roomRepository,
      builder: (context, _) => _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final all = roomRepository.rooms;
    final rooms =
        _lang == 'সব' ? all : all.where((r) => r.language == _lang).toList();

    return Stack(children: [
      Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Life of Love',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text('ভাষা বেছে নিন, বিশ্বের মানুষের সাথে আড্ডা দিন',
                  style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: languages.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => ChoiceChip(
              label: Text(languages[i]),
              selected: _lang == languages[i],
              selectedColor: AppColors.pink,
              labelStyle: TextStyle(
                  color: _lang == languages[i] ? Colors.white : AppColors.purple),
              onSelected: (_) => setState(() => _lang = languages[i]),
            ),
          ),
        ),
        Expanded(
          child: rooms.isEmpty
              ? const Center(child: Text('এই ভাষায় এখনো কোনো রুম নেই'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: rooms.length,
                  itemBuilder: (_, i) => _RoomCard(room: rooms[i]),
                ),
        ),
      ],
      ),
      Positioned(
        right: 20,
        bottom: 20,
        child: FloatingActionButton.extended(
          backgroundColor: AppColors.pink,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateRoomScreen()),
          ),
          icon: const Icon(Icons.add),
          label: const Text('রুম খুলুন'),
        ),
      ),
    ]);
  }
}

class _RoomCard extends StatelessWidget {
  final Room room;
  const _RoomCard({required this.room});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.pink,
          child: Icon(Icons.graphic_eq_rounded, color: Colors.white),
        ),
        title: Text(room.title,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
            '${room.language} • হোস্ট: ${room.hostName}\n${room.speakers} জন বলছেন, ${room.listeners} জন শুনছেন'),
        isThreeLine: true,
        trailing: FilledButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('লাইভ অডিও পরের ধাপে যোগ হবে')),
            );
          },
          child: const Text('ঢুকুন'),
        ),
      ),
    );
  }
}



class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final _title = TextEditingController();
  String _language = languages[1];
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_title.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('রুমের নাম অন্তত ৩ অক্ষরের দিন')),
      );
      return;
    }
    setState(() => _saving = true);
    await roomRepository.createRoom(
      title: _title.text,
      language: _language,
      hostName: 'আপনি', // লগইন যোগ হলে আসল নাম বসবে
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final langs = languages.where((l) => l != 'সব').toList();
    return Scaffold(
      appBar: AppBar(title: const Text('নতুন রুম খুলুন')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _title,
            maxLength: 40,
            decoration: const InputDecoration(
              labelText: 'রুমের নাম',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('রুমের ভাষা',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final l in langs)
                ChoiceChip(
                  label: Text(l),
                  selected: _language == l,
                  selectedColor: AppColors.pink,
                  labelStyle: TextStyle(
                      color: _language == l ? Colors.white : AppColors.purple),
                  onSelected: (_) => setState(() => _language = l),
                ),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _saving ? null : _create,
            style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16)),
            child: const Text('রুম তৈরি করুন'),
          ),
        ],
      ),
    );
  }
}



/// নিচের নেভিগেশন বার। লগইন পরে যোগ হবে, তাই সরাসরি এখানে খোলে।
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _pages = <Widget>[
    HomeScreen(),
    _Placeholder('চ্যাট', Icons.chat_bubble_rounded),
    BonusScreen(),
    WalletScreen(),
    _Placeholder('প্রোফাইল', Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        indicatorColor: AppColors.pink.withValues(alpha: 0.15),
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.mic_rounded), label: 'রুম'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_rounded), label: 'চ্যাট'),
          NavigationDestination(icon: Icon(Icons.card_giftcard_rounded), label: 'বোনাস'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_rounded), label: 'ওয়ালেট'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'প্রোফাইল'),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final String title;
  final IconData icon;
  const _Placeholder(this.title, this.icon);

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.pink),
            const SizedBox(height: 12),
            Text('$title - শীঘ্রই আসছে',
                style: const TextStyle(fontSize: 18, color: AppColors.purple)),
          ],
        ),
      );
}



class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradient),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite_rounded, size: 84, color: Colors.white),
              SizedBox(height: 16),
              Text(AppConfig.appName,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800)),
              SizedBox(height: 6),
              Text('বিশ্বের সাথে কথা বলুন',
                  style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}



void main() => runApp(const LifeOfLoveApp());

class LifeOfLoveApp extends StatelessWidget {
  const LifeOfLoveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashScreen(),
    );
  }
}

