import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const GiwuApp());

class GiwuApp extends StatelessWidget {
  const GiwuApp({super.key});
  @override Widget build(BuildContext c) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'GIWU AI',
    theme: ThemeData(useMaterial3: true),
    home: const MainScreen());
}

// WEEKLY INSPIRATION - changes every week
final weekly = [
  ('"For the Lord gives wisdom; from his mouth come knowledge and understanding."', 'Proverbs 2:6', '"The best way to predict the future is to create it."', 'Peter Drucker'),
  ('"I can do all things through Christ who strengthens me."', 'Philippians 4:13', '"Knowledge is power."', 'Francis Bacon'),
  ('"Be strong and courageous."', 'Joshua 1:9', '"Time waits for no one."', 'Proverb'),
  ('"Commit your work to the Lord, and your plans will succeed."', 'Proverbs 16:3', '"Small steps every day beat big steps once."', 'GIWU'),
];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  bool isPro = false;
  final featuresCtrl = ScrollController();
  final chatCtrl = TextEditingController();
  final msgs = <String>['Hi! I am GIWU. Ask me anything.'];
  bool chatOpen = false;
  int adIndex = 0;
  Timer? marqueeTimer, adTimer;

  final features = const [
    ('🎵', 'Music\nProduction'), ('🎬', 'Movie\nProduction'), ('🖼️', 'Drawing\nSearches'),
    ('📷', 'Taking\nPictures'), ('Aa', 'Translation'), ('🎙️', 'Voice\nAssistant'),
    ('</>', 'Coding\nAssistant'), ('🎮', 'Games'), ('🛡️', 'Security'),
    ('📚', 'Research'), ('💬', 'Chat'), ('✍️', 'Typing Help'),
  ];
  final ads = const ['SoundPods Pro - 50% OFF Today Only', 'Explore Greece - Flights from \$299', 'Learn AI in 30 Days - Start Free Trial'];

  @override void initState() {
    super.initState();
    marqueeTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!featuresCtrl.hasClients) return;
      final max = featuresCtrl.position.maxScrollExtent;
      final next = featuresCtrl.offset + 90;
      featuresCtrl.animateTo(next >= max ? 0 : next, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    });
    adTimer = Timer.periodic(const Duration(seconds: 4), (_) => setState(() => adIndex = (adIndex + 1) % ads.length));
  }
  @override void dispose() { marqueeTimer?.cancel(); adTimer?.cancel(); featuresCtrl.dispose(); super.dispose(); }

  void moveFeatures() {
    if (!featuresCtrl.hasClients) return;
    final max = featuresCtrl.position.maxScrollExtent;
    final next = featuresCtrl.offset + 180;
    featuresCtrl.animateTo(next >= max ? 0 : next, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
  }

  String answer(String q) {
    final l = q.toLowerCase();
    if (isPro) {
      if (l.contains('bored')) return '✨ PRO: I feel you. Let us chat like friends. Want a joke, a story, or I narrate a movie like a VJ? Tell me what mood you are in.';
      if (l.contains('movie')) return '✨ PRO VJ MODE: PEOPLE... the hero enters slowly, music rising... BOOM! Chairs flying, crowd screaming... then a twist nobody saw coming...';
      if (l.contains('joke')) return '✨ PRO JOKE: Why did the phone go to school? To improve its contacts. Want another one, darker, funnier, or clean?';
      if (l.contains('song')) return '✨ PRO SONG: Verse: I woke up with a dream in my chest / Chorus: GIWU, light up the way, we will rise today... Want full lyrics?';
      if (l.contains('code')) return '✨ PRO CODE: Here is clean code, step by step:\n1. Create project\n2. Paste code\n3. Run\n4. If error, paste error here, I fix it\n\nvoid main() { print("Your app starts here"); }';
      return '✨ PRO - Full answer for "$q":\n1. Clear meaning\n2. Full explanation step by step\n3. Worldwide example anyone understands\n4. What to do next\n5. Pro tip only Pro gives you';
    }
    if (l.contains('bored')) return 'GIWU Free: Want a joke, story, or movie narration?';
    if (l.contains('movie')) return 'GIWU Free: PEOPLE... hero enters... BOOM! Unlock PRO for full VJ narration.';
    if (l.contains('joke')) return 'GIWU Free: Why did the phone go to school? To improve its contacts.';
    return 'GIWU Free: Short answer for "$q". Unlock PRO in Menu for full, better, detailed answer.';
  }

  void send() {
    if (chatCtrl.text.trim().isEmpty) return;
    final q = chatCtrl.text;
    setState(() { msgs.add('You: $q'); msgs.add(answer(q)); chatCtrl.clear(); });
  }

  @override Widget build(BuildContext c) {
    final week = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays ~/ 7;
    final w = weekly[week % weekly.length];
    return Scaffold(
      backgroundColor: tab == 0 ? const Color(0xFFF6F1FF) : const Color(0xFF0B0B18),
      drawer: Drawer(child: ListView(children: [
        DrawerHeader(decoration: const BoxDecoration(color: Color(0xFF7C4DFF)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('GIWU AI', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), Text(isPro ? '⭐ PRO - Everything Better' : 'Free Version', style: const TextStyle(color: Colors.white))])),
        ListTile(leading: const Icon(Icons.settings), title: const Text('Settings'), onTap: () {}),
        ListTile(leading: const Icon(Icons.key), title: const Text('Permission'), onTap: () {}),
        ListTile(leading: const Icon(Icons.shield), title: const Text('Security'), onTap: () { Navigator.pop(c); setState(() => tab = 0); openFeature('Security'); }),
        ListTile(leading: const Icon(Icons.mic), title: const Text('Voice Assistant'), onTap: () { Navigator.pop(c); openFeature('Voice Assistant'); }),
        ListTile(leading: const Icon(Icons.book), title: const Text('Daily Prayer'), onTap: () { Navigator.pop(c); setState(() { msgs.add(answer('daily prayer')); chatOpen = true; }); }),
        ListTile(leading: const Icon(Icons.history), title: const Text('Recent Searches'), onTap: () {}),
        ListTile(leading: const Icon(Icons.help), title: const Text('Help & Support'), onTap: () {}),
        ListTile(leading: const Icon(Icons.info), title: const Text('About GIWU'), onTap: () {}),
        const Divider(),
        Padding(padding: const EdgeInsets.all(14), child: ElevatedButton.icon(
          onPressed: () => setState(() => isPro = !isPro),
          icon: const Icon(Icons.lock_open, color: Colors.black),
          label: Text(isPro ? 'PRO ON - Tap to go Free' : '🔓 UNLOCK PRO - GOLD', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.all(16)),
        )),
        const Padding(padding: EdgeInsets.all(14), child: Text('Pro: better answers, better voice, better everything. Free: short answers.', style: TextStyle(color: Colors.grey))),
      ])),
      body: Stack(children: [
        SafeArea(child: tab == 0 ? homeScreen(c, w, week) : tab == 1 ? discoverScreen() : tab == 2 ? chatsScreen() : profileScreen()),
        if (chatOpen) Positioned.fill(child: Container(color: Colors.white.withOpacity(0.94), child: SafeArea(child: Column(children: [
          Row(children: [IconButton(onPressed: () => setState(() => chatOpen = false), icon: const Icon(Icons.arrow_back)), const Text('GIWU AI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), const Spacer(), if (isPro) const Text('⭐ PRO', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))]),
          Expanded(child: ListView(children: msgs.map((m) => Card(child: Padding(padding: const EdgeInsets.all(10), child: Text(m)))).toList())),
          Row(children: [IconButton(onPressed: () {}, icon: const Icon(Icons.attach_file), tooltip: 'Attach photo / audio / file'), Expanded(child: TextField(controller: chatCtrl, decoration: const InputDecoration(hintText: 'Message GIWU...'), onSubmitted: (_) => send())), IconButton(onPressed: () {}, icon: const Icon(Icons.mic), tooltip: 'Speak message'), IconButton(onPressed: send, icon: const Icon(Icons.send), style: IconButton.styleFrom(backgroundColor: const Color(0xFF7C4DFF), foregroundColor: Colors.white))]),
        ]))))),
      ]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab, onTap: (i) => setState(() => tab = i),
        type: BottomNavigationBarType.fixed, backgroundColor: tab == 0 ? Colors.white : const Color(0xFF141428),
        selectedItemColor: const Color(0xFF7C4DFF), unselectedItemColor: Colors.grey,
        selectedIconTheme: const IconThemeData(size: 30), unselectedIconTheme: const IconThemeData(size: 26),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: 'Discover'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), activeIcon: Icon(Icons.chat_bubble), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ]),
    );
  }

  void openFeature(String name) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => FeatureScreen(name: name, isPro: isPro, onSend: (q) { setState(() { msgs.add('You: $q'); msgs.add(answer(q)); chatOpen = true; }); })));
  }

  Widget homeScreen(BuildContext c, dynamic w, int week) => Builder(builder: (ctx) => ListView(padding: const EdgeInsets.all(14), children: [
    Row(children: [
      ElevatedButton.icon(onPressed: () => Scaffold.of(ctx).openDrawer(), icon: const Icon(Icons.menu), label: const Text('Menu'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C4DFF), foregroundColor: Colors.white)),
      const SizedBox(width: 8),
      const Text('GIWU AI', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const Spacer(),
      if (isPro) Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFD4AF37), borderRadius: BorderRadius.circular(20)), child: const Text('⭐ PRO', style: TextStyle(fontWeight: FontWeight.bold))),
      IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
      const CircleAvatar(child: Icon(Icons.person)),
    ]),
    const SizedBox(height: 14),
    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF3B2E6B), borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('☀️ Inspiration', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8), Text(w.$1, style: const TextStyle(color: Colors.white)), Text('- ${w.$2}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 10), Text(w.$3, style: const TextStyle(color: Colors.white)), Text('- ${w.$4}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8), Text('Week ${week + 1} • Changes next week', style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ]))),
      const SizedBox(width: 10),
      Expanded(child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [Text('📢 Sponsored', style: TextStyle(fontWeight: FontWeight.bold)), Spacer(), Text('Ad', style: TextStyle(color: Colors.grey, fontSize: 10))]),
        const SizedBox(height: 10), Text(ads[adIndex], style: const TextStyle(fontSize: 15)),
        const SizedBox(height: 10), ElevatedButton(onPressed: () {}, child: const Text('Shop Now / See More')),
        const SizedBox(height: 6), Text('Ad ${adIndex + 1} of ${ads.length} • Auto changes', style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ]))),
    ]),
    const SizedBox(height: 18),
    const Text('What do you need today?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    const Text('Let GIWU help you create, learn and do more.', style: TextStyle(color: Colors.grey)),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: SizedBox(height: 92, child: ListView.builder(controller: featuresCtrl, scrollDirection: Axis.horizontal, itemCount: features.length, itemBuilder: (_, i) => InkWell(onTap: () => openFeature(features[i].$2.replaceAll('\n', ' ')), child: Container(width: 80, margin: const EdgeInsets.only(right: 10), child: Column(children: [CircleAvatar(radius: 26, backgroundColor: const Color(0xFFFFF0D6), child: Text(features[i].$1, style: const TextStyle(fontSize: 22))), const SizedBox(height: 6), Text(features[i].$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11))])))))),
      ElevatedButton(onPressed: moveFeatures, style: ElevatedButton.styleFrom(shape: const CircleBorder(), padding: const EdgeInsets.all(14), backgroundColor: const Color(0xFF7C4DFF), foregroundColor: Colors.white), child: const Icon(Icons.arrow_forward_ios)),
    ]),
    const SizedBox(height: 8),
    const Text('Features scroll automatically. Tap > to move them yourself.', style: TextStyle(color: Colors.grey, fontSize: 12)),
    const SizedBox(height: 14),
    InkWell(onTap: () => setState(() => chatOpen = true), child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Row(children: const [Icon(Icons.attach_file), SizedBox(width: 8), Expanded(child: Text('Message GIWU', style: TextStyle(color: Colors.grey))), Icon(Icons.mic), SizedBox(width: 8), Icon(Icons.send, color: Color(0xFF7C4DFF))]))),
    const SizedBox(height: 10),
    Wrap(spacing: 8, children: [
      ActionChip(label: const Text('✨ Write a song idea'), onPressed: () { chatCtrl.text = 'Write a song idea'; send(); setState(() => chatOpen = true); }),
      ActionChip(label: const Text('💡 Plan my trip'), onPressed: () { chatCtrl.text = 'Plan my trip'; send(); setState(() => chatOpen = true); }),
      ActionChip(label: const Text('Help me code'), onPressed: () { chatCtrl.text = 'Help me code'; send(); setState(() => chatOpen = true); }),
    ]),
    const SizedBox(height: 12),
    ...msgs.take(2).map((m) => Card(child: Padding(padding: const EdgeInsets.all(10), child: Text(m)))),
  ]));

  Widget discoverScreen() => Stack(children: [
    Container(color: const Color(0xFF1A2A33), child: const Center(child: Text('🌄 Lake Reel\nFull screen video here', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20)))),
    Positioned(top: 10, left: 14, child: Row(children: const [Text('GIWU AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)), SizedBox(width: 8), Text('Discover', style: TextStyle(color: Colors.white70))])),
    Positioned(right: 14, bottom: 100, child: Column(children: [const CircleAvatar(radius: 26, child: Icon(Icons.person)), const SizedBox(height: 16), sideBtn(Icons.favorite, '24.6K'), sideBtn(Icons.comment, '1,284'), sideBtn(Icons.send, '842'), sideBtn(Icons.bookmark, '3,102')])),
    Positioned(left: 14, bottom: 20, right: 80, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const CircleAvatar(radius: 14, child: Icon(Icons.person, size: 16)), const SizedBox(width: 8), const Text('@lena.creates', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), const SizedBox(width: 8), OutlinedButton(onPressed: () {}, child: const Text('Follow', style: TextStyle(color: Colors.white)))]), const SizedBox(height: 8), const Text('Morning light over the lake. Finding calm in the quiet moments.', style: TextStyle(color: Colors.white)), const Text('🎵 Soft Piano - LoFi Dreams', style: TextStyle(color: Colors.white))])),
  ]);
  Widget sideBtn(IconData i, String n) => Column(children: [IconButton(onPressed: () {}, icon: Icon(i, color: Colors.white, size: 30)), Text(n, style: const TextStyle(color: Colors.white))]);

  Widget chatsScreen() => ListView(padding: const EdgeInsets.all(14), children: [
    Row(children: const [Text('GIWU AI', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), SizedBox(width: 8), Text('Chats', style: TextStyle(color: Colors.white70)), Spacer(), Icon(Icons.edit, color: Colors.white)]),
    const SizedBox(height: 12),
    TextField(decoration: InputDecoration(hintText: 'Search chats...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: const Color(0xFF1E1E33), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
    const SizedBox(height: 12),
    ListTile(tileColor: const Color(0xFF2A1B5A), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), leading: const CircleAvatar(radius: 26, child: Text('G')), title: const Text('GIWU AI ✓', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), subtitle: const Text('Your AI companion - Always here to help you create', style: TextStyle(color: Colors.white70)), trailing: const Text('AI • now', style: TextStyle(color: Colors.white)), onTap: () => setState(() => chatOpen = true)),
    const SizedBox(height: 12),
    chatRow('Lena Creates', 'Morning light over the lake was magical...', '2m', '2'),
    chatRow('Marcus', 'Sent you the new edit, check it out', '18m', ''),
    chatRow('Sofia', 'That lofi playlist you shared is perfect 🎧', '1h', ''),
    chatRow('Daniel', "Haha exactly! Let's meet tomorrow", '3h', '1'),
    chatRow('Mia Chen', 'Thank you! The photos turned out so good', 'Yesterday', ''),
    chatRow('Alex Rivera', 'You: See you at the lake spot at sunset', 'Yesterday', ''),
    chatRow('Emma', '🎤 Voice message • 0:24', 'Mon', ''),
  ]);
  Widget chatRow(String n, String m, String t, String badge) => ListTile(leading: const CircleAvatar(radius: 24, child: Icon(Icons.person)), title: Text(n, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), subtitle: Text(m, style: const TextStyle(color: Colors.white70)), trailing: Column(children: [Text(t, style: const TextStyle(color: Colors.white54)), if (badge.isNotEmpty) CircleAvatar(radius: 11, backgroundColor: const Color(0xFF7C4DFF), child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 12)))]));

  Widget profileScreen() => ListView(padding: const EdgeInsets.all(14), children: [
    Row(children: const [Text('GIWU AI', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), SizedBox(width: 8), Text('Profile', style: TextStyle(color: Colors.white70)), Spacer(), Icon(Icons.settings, color: Colors.white), SizedBox(width: 12), Icon(Icons.more_horiz, color: Colors.white)]),
    const SizedBox(height: 14),
    Row(children: [const CircleAvatar(radius: 38, child: Icon(Icons.person, size: 36)), const SizedBox(width: 16), Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: const [Column(children: [Text('128', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)), Text('Posts', style: TextStyle(color: Colors.white70))]), Column(children: [Text('24.6K', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)), Text('Followers', style: TextStyle(color: Colors.white70))]), Column(children: [Text('512', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)), Text('Following', style: TextStyle(color: Colors.white70))])]))]),
    const SizedBox(height: 12),
    Text(isPro ? 'Lena Creates ✓ ⭐ PRO' : 'Lena Creates ✓', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
    const Text('@lena.creates', style: TextStyle(color: Colors.blue)),
    const Text('Digital creator ✨\nChasing light, making memories\n📍 Lake District | She/Her\ngiwu.ai/lena', style: TextStyle(color: Colors.white)),
    const SizedBox(height: 12),
    Row(children: [Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('Edit Profile'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('✨ Personalisation')))]),
    const SizedBox(height: 14),
    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: const [Column(children: [CircleAvatar(radius: 28, child: Icon(Icons.image)), Text('Travel', style: TextStyle(color: Colors.white))]), Column(children: [CircleAvatar(radius: 28, child: Icon(Icons.work)), Text('Work', style: TextStyle(color: Colors.white))]), Column(children: [CircleAvatar(radius: 28, child: Icon(Icons.camera)), Text('Studio', style: TextStyle(color: Colors.white))]), Column(children: [CircleAvatar(radius: 28, child: Icon(Icons.people)), Text('Friends', style: TextStyle(color: Colors.white))]), Column(children: [CircleAvatar(radius: 28, child: Icon(Icons.add)), Text('New', style: TextStyle(color: Colors.white))])]),
    const SizedBox(height: 14),
    GridView.count(crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 4, crossAxisSpacing: 4, children: ['12.4K', '8.1K', '21.7K', '6.9K', '9.3K', '18.2K', '7.5K', '11.8K', '5.6K'].map((v) => Container(color: const Color(0xFF2E2E4A), alignment: Alignment.bottomLeft, child: Padding(padding: const EdgeInsets.all(6), child: Text('▶ $v', style: const TextStyle(color: Colors.white))))).toList()),
  ]);
}

class FeatureScreen extends StatefulWidget {
  final String name; final bool isPro; final Function(String) onSend;
  const FeatureScreen({super.key, required this.name, required this.isPro, required this.onSend});
  @override State<FeatureScreen> createState() => _FeatureScreenState();
}
class _FeatureScreenState extends State<FeatureScreen> {
  final ctrl = TextEditingController(); String out = ''; int score = 0; int guess = 0; final pts = <Offset>[];
  final random = Random();
  @override void initState() { super.initState(); guess = random.nextInt(10) + 1; }
  void run() {
    final t = ctrl.text.trim(); final pro = widget.isPro ? '✨ PRO: ' : '';
    setState(() {
      if (widget.name.contains('Game')) { out = '$pro Tap the PLAY button to score. Guess the number 1-10: you typed $t, answer was $guess. ${t == '$guess' ? 'YOU WIN!' : 'Try again!'}'; guess = random.nextInt(10) + 1; }
      else if (widget.name.contains('Music')) { out = '$pro Song for "$t":\nVerse: I woke up with a dream in my chest\nChorus: Light up the way, we will rise today'; }
      else if (widget.name.contains('Movie')) { out = '$pro VJ MODE: PEOPLE... "$t" begins... hero runs, music fast, BOOM, a twist nobody expected...'; }
      else if (widget.name.contains('Drawing')) { out = '$pro Draw below. If you drew a circle / face / house, GIWU guesses it. Draw more lines to make the shape clear.'; }
      else if (widget.name.contains('Translation')) { out = '$pro Translate "$t":\nEnglish: Hello = Luganda: Oli otya = French: Bonjour = Swahili: Habari'; }
      else if (widget.name.contains('Voice')) { out = '$pro Voice Assistant: I heard your voice. Say it clearly, I follow your feelings and flow. Type what you want to say, I answer like a human.'; }
      else if (widget.name.contains('Coding')) { out = '$pro Clean code for "$t":\n\nvoid main() {\n  print("Your app starts here");\n}\n\nSteps: 1. Create project 2. Paste 3. Run 4. Paste error here if any, I fix it'; }
      else if (widget.name.contains('Security')) { out = '$pro 15 Security Tools:\n1 Fake call in danger\n2 Live location to trusted people\n3 Scam alerts\n4 App scan\n5 Virus scan\n6 Intruder photo after 2 wrong passwords\n7 Account protection\n8 Password checker\n9 Suspicious link checker\n10 Permission checker\n11 Safe browsing\n12 Emergency SOS\n13 Trusted contacts\n14 Login alerts\n15 Privacy check'; }
      else if (widget.name.contains('Research')) { out = '$pro Research "$t":\nShort: Clear meaning.\nDetailed: Full explanation step by step.\nExample: Worldwide example anyone understands.'; }
      else if (widget.name.contains('Typing')) { out = '$pro Typing Help - Paste your chat here, GIWU continues it perfectly in your style:\n"Hey, I was thinking about you..." -> "Hey, I was thinking about you, how has your day been? I missed talking to you."'; }
      else { out = '$pro GIWU is working on: "$t" in ${widget.name}. Type something and press Start.'; }
    });
  }
  @override Widget build(BuildContext c) => Scaffold(appBar: AppBar(title: Text(widget.name)), body: ListView(padding: const EdgeInsets.all(16), children: [
    Text(widget.isPro ? '⭐ PRO MODE - Better everything' : 'Free Mode - Unlock PRO in Menu for better answers', style: const TextStyle(fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    if (widget.name.contains('Game')) ...[Text('Tap Game Score: $score', style: const TextStyle(fontSize: 22)), ElevatedButton(onPressed: () => setState(() => score++), child: const Text('PLAY - TAP ME')), const SizedBox(height: 10), const Text('Guess a number 1-10 below:')],
    if (widget.name.contains('Drawing')) GestureDetector(onPanUpdate: (d) => setState(() => pts.add(d.localPosition)), child: Container(height: 260, color: Colors.white, child: CustomPaint(painter: Painter(pts)))),
    const SizedBox(height: 10),
    TextField(controller: ctrl, maxLines: 4, decoration: const InputDecoration(hintText: 'Describe what you want...', border: OutlineInputBorder())),
    const SizedBox(height: 10),
    Row(children: [IconButton(onPressed: () {}, icon: const Icon(Icons.mic)), IconButton(onPressed: () {}, icon: const Icon(Icons.attach_file)), Expanded(child: ElevatedButton(onPressed: run, child: const Text('Start with GIWU')))]),
    const SizedBox(height: 16), SelectableText(out),
  ]));
}
class Painter extends CustomPainter { final List<Offset> pts; Painter(this.pts);
  @override void paint(Canvas cv, Size s) { final p = Paint()..color = Colors.black..strokeWidth = 4; for (final x in pts) cv.drawCircle(x, 3, p); }
  @override bool shouldRepaint(covariant CustomPainter o) => true; }