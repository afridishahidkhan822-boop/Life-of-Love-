import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const LifeOfLoveApp());

// ---------------------------------------------------------------------------
// Config: সব সংখ্যা এক জায়গায়, পরে সহজে বদলানো যাবে
// ---------------------------------------------------------------------------
class AppConfig {
  static const String appName = 'Life of Love';
  static const int coinsPerTaka = 10;
  static const int signupBonusCoins = 1000;
  static const double withdrawFeePercent = 10;
  static const int minWithdrawCoins = 5000; // নমুনা
  static const int facebookFollowCoins = 100;
  static const int instagramFollowCoins = 100;
  static const int youtubeSubscribeCoins = 300;
  static const int referralTarget = 20;
  static const int referralRewardTaka = 1500;
  static const int referralMinActiveHours = 48;
  static const int referralMinLiveHours = 10;

  // অ্যাকাউন্ট খোলা হলে আসল লিংক বসবে
  static const String facebookUrl = 'https://facebook.com/YOUR_PAGE';
  static const String instagramUrl = 'https://instagram.com/YOUR_PAGE';
  static const String youtubeUrl = 'https://youtube.com/@YOUR_CHANNEL';
}

// ---------------------------------------------------------------------------
// Theme: গোলাপি ও সাদা, চারকোল লেখা
// ---------------------------------------------------------------------------
class C {
  static const pink = Color(0xFFE8336D);
  static const pinkLight = Color(0xFFFF6B97);
  static const pinkDeep = Color(0xFFA1124A);
  static const soft = Color(0xFFFDEEF3);
  static const bg = Color(0xFFFBF4F6);
  static const ink = Color(0xFF1F1A1D);
  static const muted = Color(0xFF7A6F75);
  static const line = Color(0xFFF1E4E9);
  static const gold = Color(0xFFF5B301);
  static const green = Color(0xFF1FAE6B);
  static const grad = LinearGradient(
    colors: [pinkLight, pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const avatarColors = [
    Color(0xFFE8336D),
    Color(0xFF2D2629),
    Color(0xFF0F9D8A),
    Color(0xFFF08A00),
    Color(0xFF8A7D83),
    Color(0xFFC2185B),
  ];
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.pink,
      primary: C.pink,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: C.ink,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: C.soft,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// App state (এখন মেমোরিতে, পরে Firebase)
// ---------------------------------------------------------------------------
class AppState extends ChangeNotifier {
  bool onboarded = false;
  String? country;
  String? nativeLang;
  String? learnLang;
  String? level;
  String name = '';
  String? gender;
  String? goal;
  int coins = AppConfig.signupBonusCoins;
  final Set<String> claimed = {};

  final List<Room> rooms = [
    Room('EN', 'Official', 'Who says joy as rules?', 'Tirabha', 55, official: true),
    Room('BN', 'বাংলা আড্ডা', 'গল্প করি, ভাষা শিখি', 'Rafi', 24),
    Room('EN', 'Strange Stories', 'Speak English', 'Abraham', 18),
    Room('JP', 'Interaction', '日本語を話そう', 'Yuki', 14),
    Room('KO', 'Music', '한국어 친구', 'Minho', 9),
  ];

  void finishOnboarding() {
    onboarded = true;
    notifyListeners();
  }

  void claim(String key, int amount) {
    if (claimed.add(key)) {
      coins += amount;
      notifyListeners();
    }
  }

  void addRoom(Room r) {
    rooms.insert(0, r);
    notifyListeners();
  }
}

final AppState app = AppState();

class Room {
  final String lang;
  final String tag;
  final String title;
  final String host;
  final int listeners;
  final bool official;
  Room(this.lang, this.tag, this.title, this.host, this.listeners,
      {this.official = false});
}

class Person {
  final String name;
  final String flag;
  final String from;
  final String to;
  final int level;
  final String about;
  final String active;
  final List<String> tags;
  const Person(this.name, this.flag, this.from, this.to, this.level, this.about,
      this.active, this.tags);
}

const people = <Person>[
  Person('Rafi', '🇧🇩', 'EN', 'BN', 4, 'শেখার জন্য আড্ডা দিতে চাই', 'Active now',
      ['Similar age range', 'Speaking practice']),
  Person('Yuki', '🇯🇵', 'JP', 'BN', 2, 'Wants to visit Bangladesh',
      'Active 15 min ago', ['Anime', 'Travel']),
  Person('Anna', '🇺🇸', 'EN', 'KO', 3, 'Hello! I can speak English and Spanish.',
      'Active now', ['Free to chat', 'Music']),
  Person('Minho', '🇰🇷', 'KO', 'EN', 5, 'Looking for language exchange',
      'Recently active', ['Cricket', 'Fitness']),
];

const allLanguages = [
  'Bengali',
  'English',
  'Japanese',
  'Korean',
  'Hindi',
  'Chinese',
  'Spanish',
  'French',
  'Arabic',
];

// ---------------------------------------------------------------------------
// App root
// ---------------------------------------------------------------------------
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

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => app.onboarded ? const Shell() : const Onboarding(),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: C.grad),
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

// ---------------------------------------------------------------------------
// Shared widgets
// ---------------------------------------------------------------------------
class Avatar extends StatelessWidget {
  final String name;
  final int index;
  final String? flag;
  final double size;
  const Avatar(this.name, this.index, {super.key, this.flag, this.size = 50});

  @override
  Widget build(BuildContext context) {
    final letter = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: size / 2,
            backgroundColor: C.avatarColors[index % C.avatarColors.length],
            child: Text(letter,
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: size * 0.36)),
          ),
          if (flag != null)
            Positioned(
              right: -4,
              bottom: -4,
              child: Container(
                padding: const EdgeInsets.all(1),
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: Text(flag!, style: const TextStyle(fontSize: 14)),
              ),
            ),
        ],
      ),
    );
  }
}

class LevelDots extends StatelessWidget {
  final int level;
  const LevelDots(this.level, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(right: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < level ? C.pink : C.line,
          ),
        ),
      ),
    );
  }
}

class GradButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const GradButton(this.label, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: C.grad,
            borderRadius: BorderRadius.circular(99),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: onTap,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              alignment: Alignment.center,
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
        child: Text(text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      );
}

class WalletCard extends StatelessWidget {
  const WalletCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: C.grad,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('আপনার কয়েন', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.monetization_on_rounded,
                    color: C.gold, size: 34),
                const SizedBox(width: 8),
                Text('${app.coins}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
                '${AppConfig.coinsPerTaka} কয়েন = ১ টাকা • এখন ≈ ${app.coins ~/ AppConfig.coinsPerTaka} টাকা',
                style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Onboarding
// ---------------------------------------------------------------------------
class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  int step = 0;
  final nameCtrl = TextEditingController();
  DateTime? birthday;

  static const total = 7;

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  bool get canNext {
    switch (step) {
      case 0:
        return app.country != null;
      case 1:
        return app.nativeLang != null;
      case 2:
        return app.learnLang != null;
      case 3:
        return app.level != null;
      case 4:
        return nameCtrl.text.trim().length > 1 && app.gender != null;
      case 5:
        return true;
      default:
        return app.goal != null;
    }
  }

  void next() {
    if (step == 4) app.name = nameCtrl.text.trim();
    if (step == total - 1) {
      app.finishOnboarding();
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => const Shell()));
    } else {
      setState(() => step++);
    }
  }

  Widget pill(String label, bool on, VoidCallback tap) {
    return GestureDetector(
      onTap: () => setState(tap),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: on ? C.pink : C.line, width: 2),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget body() {
    switch (step) {
      case 0:
        const list = [
          ['Bangladesh', '🇧🇩'],
          ['India', '🇮🇳'],
          ['Japan', '🇯🇵'],
          ['Korea', '🇰🇷'],
          ['United States', '🇺🇸'],
          ['Other', '🌍'],
        ];
        return Column(
          children: [
            for (final c in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: double.infinity,
                  child: pill('${c[1]}  ${c[0]}', app.country == c[0],
                      () => app.country = c[0]),
                ),
              ),
          ],
        );
      case 1:
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final l in allLanguages)
            pill(l, app.nativeLang == l, () => app.nativeLang = l),
        ]);
      case 2:
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final l in allLanguages)
            pill(l, app.learnLang == l, () => app.learnLang = l),
        ]);
      case 3:
        const levels = [
          'Beginner',
          'Elementary',
          'Intermediate',
          'Advanced',
          'Proficient'
        ];
        return Column(
          children: [
            for (var i = 0; i < levels.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => setState(() => app.level = levels[i]),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: app.level == levels[i] ? C.pink : C.line,
                          width: 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(levels[i],
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        LevelDots(i + 1),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: nameCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'আপনার নাম',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: C.line)),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2000),
                  firstDate: DateTime(1940),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => birthday = d);
              },
              child: Text(birthday == null
                  ? 'জন্মদিন বেছে নিন'
                  : '${birthday!.day}/${birthday!.month}/${birthday!.year}'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              pill('Male', app.gender == 'Male', () => app.gender = 'Male'),
              const SizedBox(width: 10),
              pill('Female', app.gender == 'Female',
                  () => app.gender = 'Female'),
            ]),
          ],
        );
      case 5:
        return Center(
          child: Container(
            margin: const EdgeInsets.only(top: 20),
            width: 140,
            height: 140,
            decoration:
                const BoxDecoration(gradient: C.grad, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              app.name.isEmpty ? 'A' : app.name.characters.first.toUpperCase(),
              style: const TextStyle(
                  color: Colors.white, fontSize: 54, fontWeight: FontWeight.w700),
            ),
          ),
        );
      default:
        return Column(
          children: [
            for (final g in [
              ['skills', '🎓  ভাষার দক্ষতা বাড়ানো'],
              ['friends', '🤝  আন্তর্জাতিক বন্ধু বানানো'],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: double.infinity,
                  child: pill(g[1], app.goal == g[0], () => app.goal = g[0]),
                ),
              ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      ['আপনার দেশ', 'এটা পরে বদলানো যাবে না।'],
      ['আপনার মাতৃভাষা', ''],
      ['আপনি কোন ভাষা শিখছেন?', ''],
      ['আপনার ${app.learnLang ?? ''} স্তর', ''],
      ['ব্যক্তিগত তথ্য', 'বয়স ও লিঙ্গ পরে বদলানো যাবে না।'],
      ['প্রোফাইল ছবি', 'স্পষ্ট মুখ আর সাম্প্রতিক ছবি দিলে বন্ধু বানানো সহজ হয়।'],
      ['আপনার উদ্দেশ্য কী?', ''],
    ];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF9D9E8), Colors.white],
            stops: [0, 0.45],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Opacity(
                      opacity: step == 0 ? 0 : 1,
                      child: IconButton.filled(
                        style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: C.ink),
                        onPressed:
                            step == 0 ? null : () => setState(() => step--),
                        icon: const Icon(Icons.arrow_back),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (step + 1) / total,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(9),
                        color: C.pink,
                        backgroundColor: C.line,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(titles[step][0],
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800)),
                if (titles[step][1].isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(titles[step][1],
                        style: const TextStyle(color: C.muted)),
                  ),
                const SizedBox(height: 18),
                Expanded(child: SingleChildScrollView(child: body())),
                const SizedBox(height: 10),
                GradButton(step == total - 1 ? 'শুরু করুন' : 'পরের ধাপ',
                    onTap: canNext ? next : null),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shell: পাঁচ ট্যাব
// ---------------------------------------------------------------------------
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 1;

  @override
  Widget build(BuildContext context) {
    const pages = <Widget>[
      ChatTab(),
      ConnectTab(),
      MomentsTab(),
      VoiceTab(),
      MeTab(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              selectedIcon: Icon(Icons.chat_bubble_rounded, color: C.pink),
              label: 'চ্যাট'),
          NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded, color: C.pink),
              label: 'Connect'),
          NavigationDestination(
              icon: Icon(Icons.public_outlined),
              selectedIcon: Icon(Icons.public, color: C.pink),
              label: 'Moments'),
          NavigationDestination(
              icon: Icon(Icons.mic_none_rounded),
              selectedIcon: Icon(Icons.mic_rounded, color: C.pink),
              label: 'Voiceroom'),
          NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded, color: C.pink),
              label: 'Me'),
        ],
      ),
    );
  }
}

class TabHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const TabHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Row(
          children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800))),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

class FilterChips extends StatelessWidget {
  final List<String> items;
  final String selected;
  final ValueChanged<String> onSelect;
  const FilterChips(
      {super.key,
      required this.items,
      required this.selected,
      required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => ChoiceChip(
          label: Text(items[i]),
          selected: selected == items[i],
          showCheckmark: false,
          selectedColor: C.pink,
          backgroundColor: C.soft,
          side: BorderSide.none,
          shape: const StadiumBorder(),
          labelStyle: TextStyle(
              color: selected == items[i] ? Colors.white : C.pinkDeep,
              fontWeight: FontWeight.w600),
          onSelected: (_) => onSelect(items[i]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Chat
// ---------------------------------------------------------------------------
class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const TabHeader('চ্যাট'),
        for (var i = 0; i < 3; i++)
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Avatar(people[i].name, i, flag: people[i].flag),
            title: Text(people[i].name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(i == 0 ? 'কেমন আছেন?' : 'Nice to meet you'),
            trailing: Text('${i + 1}h',
                style: const TextStyle(color: C.muted, fontSize: 12)),
          ),
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text('আসল চ্যাট পরের ধাপে যোগ হবে।',
              textAlign: TextAlign.center, style: TextStyle(color: C.muted)),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Connect
// ---------------------------------------------------------------------------
class ConnectTab extends StatefulWidget {
  const ConnectTab({super.key});

  @override
  State<ConnectTab> createState() => _ConnectTabState();
}

class _ConnectTabState extends State<ConnectTab> {
  String filter = 'All';
  final waved = <String>{};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TabHeader('Find Partners'),
        FilterChips(
          items: const ['All', 'Serious Learners', 'Nearby', 'City', 'Gender'],
          selected: filter,
          onSelect: (v) => setState(() => filter = v),
        ),
        Expanded(
          child: filter == 'City'
              ? const Center(
                  child: Text('ম্যাপে বন্ধু খোঁজা\nগুগল ম্যাপ যুক্ত হলে চালু হবে',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: C.muted)))
              : ListView.separated(
                  itemCount: people.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: C.line),
                  itemBuilder: (_, i) {
                    final p = people[i];
                    final done = waved.contains(p.name);
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Avatar(p.name, i, flag: p.flag),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 3),
                                Row(children: [
                                  Text('${p.from} ⇄ ${p.to}',
                                      style: const TextStyle(
                                          color: C.muted, fontSize: 12)),
                                  const SizedBox(width: 6),
                                  LevelDots(p.level),
                                ]),
                                const SizedBox(height: 3),
                                Text('${p.active} • ${p.about}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        color: C.muted, fontSize: 13)),
                                const SizedBox(height: 6),
                                Wrap(spacing: 6, runSpacing: 6, children: [
                                  for (final t in p.tags)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                          color: C.soft,
                                          borderRadius:
                                              BorderRadius.circular(99)),
                                      child: Text(t,
                                          style:
                                              const TextStyle(fontSize: 12)),
                                    ),
                                ]),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: done
                                ? null
                                : () => setState(() => waved.add(p.name)),
                            style: FilledButton.styleFrom(
                                backgroundColor: C.pink,
                                shape: const StadiumBorder()),
                            child: Text(done ? '✓' : '👋'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Moments
// ---------------------------------------------------------------------------
class MomentsTab extends StatelessWidget {
  const MomentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    const posts = [
      ['Rafi', '🇧🇩', 'আজ প্রথম ইংরেজিতে ৫ মিনিট কথা বললাম! 🎉', '36 মিনিট আগে'],
      ['Anna', '🇺🇸', 'My favorite word in Bengali is "ভালোবাসা".', '1 ঘণ্টা আগে'],
      ['Yuki', '🇯🇵', 'Tongue twister practice today!', '2 ঘণ্টা আগে'],
    ];
    return ListView(
      children: [
        TabHeader('Moments',
            trailing: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('পোস্ট'),
              style: FilledButton.styleFrom(backgroundColor: C.pink),
            )),
        const FilterChips(
            items: ['Recent', 'Help', 'Following', 'Learn'],
            selected: 'Recent',
            onSelect: _noop),
        for (var i = 0; i < posts.length; i++)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: C.bg, width: 8))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Avatar(posts[i][0], i + 1, flag: posts[i][1], size: 44),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(posts[i][0],
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(posts[i][3],
                          style:
                              const TextStyle(color: C.muted, fontSize: 12)),
                    ],
                  ),
                ]),
                const SizedBox(height: 10),
                Text(posts[i][2], style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 10),
                const Row(children: [
                  Icon(Icons.thumb_up_alt_outlined, color: C.muted),
                  SizedBox(width: 22),
                  Icon(Icons.chat_bubble_outline, color: C.muted),
                  SizedBox(width: 22),
                  Icon(Icons.translate, color: C.muted),
                  SizedBox(width: 22),
                  Icon(Icons.card_giftcard, color: C.muted),
                ]),
              ],
            ),
          ),
      ],
    );
  }
}

void _noop(String _) {}

// ---------------------------------------------------------------------------
// Voiceroom
// ---------------------------------------------------------------------------
class VoiceTab extends StatefulWidget {
  const VoiceTab({super.key});

  @override
  State<VoiceTab> createState() => _VoiceTabState();
}

class _VoiceTabState extends State<VoiceTab> {
  String cat = 'All';
  String top = 'Voice';

  void createRoom() {
    final ctrl = TextEditingController();
    String lang = 'BN';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 8, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('নতুন রুম খুলুন',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                maxLength: 40,
                decoration: const InputDecoration(
                    labelText: 'রুমের নাম', border: OutlineInputBorder()),
              ),
              Wrap(spacing: 8, children: [
                for (final l in ['BN', 'EN', 'JP', 'KO', 'HI'])
                  ChoiceChip(
                    label: Text(l),
                    selected: lang == l,
                    showCheckmark: false,
                    selectedColor: C.pink,
                    labelStyle:
                        TextStyle(color: lang == l ? Colors.white : C.ink),
                    onSelected: (_) => setSheet(() => lang = l),
                  ),
              ]),
              const SizedBox(height: 18),
              GradButton('রুম তৈরি করুন', onTap: () {
                if (ctrl.text.trim().length < 3) return;
                app.addRoom(Room(lang, 'নতুন', ctrl.text.trim(),
                    app.name.isEmpty ? 'আপনি' : app.name, 1));
                Navigator.pop(ctx);
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        const cats = ['All', 'English', 'Bengali', 'Interaction', 'Music', 'Learn'];
        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(bottom: 90),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final t in ['Voice', 'Live', 'Learn'])
                        TextButton(
                          onPressed: () => setState(() => top = t),
                          child: Text(t,
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: top == t
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: top == t ? C.ink : C.muted)),
                        ),
                    ],
                  ),
                ),
                FilterChips(
                    items: cats,
                    selected: cat,
                    onSelect: (v) => setState(() => cat = v)),
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      gradient: C.grad,
                      borderRadius: BorderRadius.circular(20)),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('আজকের থিম: নিজের গল্প বলুন',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text('কোনো সময়সীমা নেই, যত খুশি কথা বলুন',
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                for (var i = 0; i < app.rooms.length; i++)
                  RoomCard(room: app.rooms[i], index: i),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.extended(
                backgroundColor: C.pink,
                foregroundColor: Colors.white,
                onPressed: createRoom,
                icon: const Icon(Icons.mic),
                label: const Text('রুম খুলুন'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class RoomCard extends StatelessWidget {
  final Room room;
  final int index;
  const RoomCard({super.key, required this.room, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: room.official ? const Color(0xFFFFE0EA) : C.soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('লাইভ অডিও পরের ধাপে যোগ হবে')),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(spacing: 6, children: [
              _tag(room.lang),
              _tag(room.tag),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.graphic_eq_rounded, color: C.pink, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(room.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 10),
            Row(
              children: [
                Avatar(room.host, index, size: 34),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(room.host,
                        style: const TextStyle(fontWeight: FontWeight.w600))),
                Text('${room.listeners} জন',
                    style: const TextStyle(color: C.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(8)),
        child: Text(t, style: const TextStyle(fontSize: 12)),
      );
}

// ---------------------------------------------------------------------------
// Me
// ---------------------------------------------------------------------------
class MeTab extends StatelessWidget {
  const MeTab({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String title, String sub, Widget page) {
      return ListTile(
        leading: Icon(icon, color: C.pink, size: 26),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      );
    }

    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => ListView(
        children: [
          const TabHeader('Me'),
          ListTile(
            leading: Avatar(app.name.isEmpty ? 'Afridi' : app.name, 0, flag: '🇧🇩'),
            title: Text(app.name.isEmpty ? 'আপনার নাম' : app.name,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(
                '${(app.nativeLang ?? 'Bengali').substring(0, 2).toUpperCase()} ⇄ ${(app.learnLang ?? 'English').substring(0, 2).toUpperCase()}'),
          ),
          const SizedBox(height: 8),
          const WalletCard(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                      backgroundColor: C.pink,
                      padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: const Text('কয়েন কিনুন'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                      foregroundColor: C.pink,
                      side: const BorderSide(color: C.pink),
                      padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: const Text('টাকায় তুলুন'),
                ),
              ),
            ]),
          ),
          item(Icons.bar_chart_rounded, 'আয়ের হিসাব',
              'কয়েন, শর্ত ও ফি এক জায়গায়', const EarnScreen()),
          item(Icons.card_giftcard_rounded, 'ফলো বোনাস',
              'ফেসবুক, ইনস্টাগ্রাম, ইউটিউব', const BonusScreen()),
          item(Icons.handshake_rounded, 'রেফার করুন',
              '${AppConfig.referralTarget} জনে ${AppConfig.referralRewardTaka} টাকা',
              const ReferralScreen()),
          const ListTile(
            leading: Icon(Icons.workspace_premium_rounded, color: C.gold, size: 26),
            title: Text('VIP', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('শীঘ্রই আসছে'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Earn screen: সব শর্ত খোলাখুলি
// ---------------------------------------------------------------------------
class EarnScreen extends StatelessWidget {
  const EarnScreen({super.key});

  Widget row(String title, String sub, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                if (sub.isNotEmpty)
                  Text(sub,
                      style: const TextStyle(color: C.muted, fontSize: 12)),
              ],
            ),
          ),
          Text(value,
              style: TextStyle(fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget box(List<Widget> children) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
            border: Border.all(color: C.line),
            borderRadius: BorderRadius.circular(18)),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              children[i],
              if (i != children.length - 1)
                const Divider(height: 1, color: C.line),
            ]
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('আয়ের হিসাব')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final progress =
              (app.coins / AppConfig.minWithdrawCoins).clamp(0.0, 1.0);
          return ListView(
            children: [
              const SizedBox(height: 8),
              const WalletCard(),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: C.soft, borderRadius: BorderRadius.circular(16)),
                child: const Text(
                    '🎉 লঞ্চ অফার: এখন কথা বলার সময়ের কোনো সীমা নেই। সীমা বদলালে ৩০ দিন আগে আপনাকে জানানো হবে।'),
              ),
              const SectionTitle('কীভাবে কয়েন পাবেন'),
              box([
                row('নতুন অ্যাকাউন্ট', 'একবার', '+${AppConfig.signupBonusCoins}'),
                row('ইউটিউব সাবস্ক্রাইব', 'একবার', '+${AppConfig.youtubeSubscribeCoins}'),
                row('ফেসবুক ফলো', 'একবার', '+${AppConfig.facebookFollowCoins}'),
                row('ইনস্টাগ্রাম ফলো', 'একবার', '+${AppConfig.instagramFollowCoins}'),
                row('বন্ধু রেফার', '${AppConfig.referralTarget} জন শর্ত পূরণ করলে',
                    '${AppConfig.referralRewardTaka} টাকা'),
                row('উপহার পাওয়া', 'বন্ধুদের কাছ থেকে', 'গিফট অনুযায়ী'),
              ]),
              const SectionTitle('টাকা তোলার শর্ত'),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    border: Border.all(color: C.line),
                    borderRadius: BorderRadius.circular(18)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('ন্যূনতম কয়েন'),
                        Text('${app.coins} / ${AppConfig.minWithdrawCoins}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(9),
                      color: C.pink,
                      backgroundColor: C.line,
                    ),
                    const SizedBox(height: 10),
                    const Text('অ্যাকাউন্ট ${AppConfig.referralMinActiveHours} ঘণ্টা সক্রিয় থাকা: নমুনা শর্ত',
                        style: TextStyle(color: C.muted, fontSize: 12)),
                  ],
                ),
              ),
              const SectionTitle('ফি কত কাটে'),
              box([
                row('১০,০০০ কয়েন', '', '= ১,০০০ টাকা'),
                row('সার্ভিস ফি (${AppConfig.withdrawFeePercent.toStringAsFixed(0)}%)',
                    '', '−১০০ টাকা',
                    color: C.pink),
                row('আপনি পাবেন', '', '৯০০ টাকা'),
              ]),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                    'এই সংখ্যাগুলো নমুনা। চূড়ান্ত সংখ্যা অ্যাপ চালুর আগে ঠিক করা হবে।',
                    style: TextStyle(color: C.muted, fontSize: 12)),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Follow bonus
// ---------------------------------------------------------------------------
class BonusScreen extends StatefulWidget {
  const BonusScreen({super.key});

  @override
  State<BonusScreen> createState() => _BonusScreenState();
}

class _BonusScreenState extends State<BonusScreen> {
  final opened = <String>{};

  Future<void> open(String key, String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (mounted) setState(() => opened.add(key));
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      ['facebook', 'Facebook', AppConfig.facebookUrl, AppConfig.facebookFollowCoins],
      ['instagram', 'Instagram', AppConfig.instagramUrl, AppConfig.instagramFollowCoins],
      ['youtube', 'YouTube', AppConfig.youtubeUrl, AppConfig.youtubeSubscribeCoins],
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('ফলো বোনাস')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('আমাদের পেজ ফলো করুন, প্রতিটার জন্য একবার কয়েন পাবেন।'),
            const SizedBox(height: 16),
            for (final it in items)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    border: Border.all(color: C.line),
                    borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(it[1] as String,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                          Text('${it[3]} কয়েন',
                              style: const TextStyle(color: C.pinkDeep)),
                        ],
                      ),
                    ),
                    if (app.claimed.contains(it[0]))
                      const Icon(Icons.check_circle, color: C.green)
                    else if (opened.contains(it[0]))
                      FilledButton(
                        onPressed: () {
                          app.claim(it[0] as String, it[3] as int);
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${it[3]} কয়েন যোগ হয়েছে!')));
                        },
                        style: FilledButton.styleFrom(backgroundColor: C.pink),
                        child: const Text('ফলো করেছি'),
                      )
                    else
                      OutlinedButton(
                        onPressed: () => open(it[0] as String, it[2] as String),
                        style: OutlinedButton.styleFrom(
                            foregroundColor: C.pink,
                            side: const BorderSide(color: C.pink)),
                        child: const Text('ফলো করুন'),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Referral
// ---------------------------------------------------------------------------
class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  static const code = 'LOL-4821';

  @override
  Widget build(BuildContext context) {
    const refs = [
      ['Sakib', 60, 12],
      ['Nusrat', 50, 11],
      ['Tamim', 20, 3],
      ['Mim', 49, 4],
    ];
    bool ok(List r) =>
        (r[1] as int) >= AppConfig.referralMinActiveHours &&
        (r[2] as int) >= AppConfig.referralMinLiveHours;
    final done = refs.where(ok).length;

    return Scaffold(
      appBar: AppBar(title: const Text('রেফার করুন')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
              '${AppConfig.referralTarget} জন বন্ধু শর্ত পূরণ করলে ${AppConfig.referralRewardTaka} টাকা পাবেন। শর্ত: ${AppConfig.referralMinActiveHours} ঘণ্টা অ্যাকাউন্ট সক্রিয় ও ${AppConfig.referralMinLiveHours} ঘণ্টা লাইভে থাকা।'),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: done / AppConfig.referralTarget,
            minHeight: 10,
            borderRadius: BorderRadius.circular(9),
            color: C.pink,
            backgroundColor: C.line,
          ),
          const SizedBox(height: 6),
          Text('$done / ${AppConfig.referralTarget} জন সম্পন্ন'),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: C.soft, borderRadius: BorderRadius.circular(14)),
                child: const Text('আপনার কোড: $code',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () {
                Clipboard.setData(const ClipboardData(text: code));
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('কোড কপি হয়েছে')));
              },
              style: FilledButton.styleFrom(backgroundColor: C.pink),
              child: const Text('কপি'),
            ),
          ]),
          const SizedBox(height: 14),
          for (final r in refs)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(ok(r) ? Icons.check_circle : Icons.hourglass_bottom,
                  color: ok(r) ? C.green : C.gold),
              title: Text(r[0] as String),
              subtitle: Text('সক্রিয় ${r[1]} ঘণ্টা, লাইভ ${r[2]} ঘণ্টা'),
            ),
          const Text('তালিকাটি নমুনা। আসল ট্র্যাকিং ডেটাবেস যুক্ত হলে চালু হবে।',
              style: TextStyle(color: C.muted, fontSize: 12)),
        ],
      ),
    );
  }
}
