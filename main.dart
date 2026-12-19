import 'dart:async';
import 'package:flutter/material.dart';
void main() => runApp(const GiwuApp());

class GiwuApp extends StatelessWidget {
  const GiwuApp({super.key});
  @override Widget build(BuildContext c) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'GIWU AI',
    theme: ThemeData(useMaterial3: true),
    home: const HomeScreen());
}

// WEEKLY VERSE + QUOTE - changes every week, not every day
final weekly = [
  ('"For the Lord gives wisdom; from his mouth come knowledge and understanding."', 'Proverbs 2:6', '"The best way to predict the future is to create it."', 'Peter Drucker'),
  ('"I can do all things through Christ who strengthens me."', 'Philippians 4:13', '"Knowledge is power."', 'Francis Bacon'),
  ('"Be strong and courageous."', 'Joshua 1:9', '"Time waits for no one."', 'Proverb'),
  ('"Commit your work to the Lord, and your plans will succeed."', 'Proverbs 16:3', '"Small steps every day beat big steps once."', 'GIWU'),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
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
    // 1. AUTOMATIC MARQUEE - scrolls by itself every 2 seconds
    marqueeTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!featuresCtrl.hasClients) return;
      final max = featuresCtrl.position.maxScrollExtent;
      final next = featuresCtrl.offset + 90;
      featuresCtrl.animateTo(next >= max ? 0 : next, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    });
    // 2. ADS rotate automatically
    adTimer = Timer.periodic(const Duration(seconds: 4), (_) => setState(() => adIndex = (adIndex + 1) % ads.length));
  }
  @override void dispose() { marqueeTimer?.cancel(); adTimer?.cancel(); featuresCtrl.dispose(); super.dispose(); }

  // 3. MANUAL BUTTON - user taps > to move features manually
  void moveFeaturesManually() {
    if (!featuresCtrl.hasClients) return;
    final max = featuresCtrl.position.maxScrollExtent;
    final next = featuresCtrl.offset + 180;
    featuresCtrl.animateTo(next >= max ? 0 : next, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
  }

  void send() {
    if (chatCtrl.text.trim().isEmpty) return;
    setState(() { msgs.add('You: ${chatCtrl.text}'); msgs.add('GIWU: I heard you. Here is a clear, simple answer for: ${chatCtrl.text}'); chatCtrl.clear(); });
  }

  @override Widget build(BuildContext c) {
    // WEEKLY: week number since Jan 1
    final week = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays ~/ 7;
    final w = weekly[week % weekly.length];
    return Scaffold(
      backgroundColor: const Color(0xFFF6F1FF),
      body: Stack(children: [
        SafeArea(child: ListView(padding: const EdgeInsets.all(14), children: [
          Row(children: [
            // BETTER BUTTON - visible, labelled, not invisible
            ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.menu), label: const Text('Menu'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C4DFF), foregroundColor: Colors.white)),
            const SizedBox(width: 8),
            const Text('G', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF7C4DFF))),
            const SizedBox(width: 4),
            const Text('GIWU AI', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const Spacer(),
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
            const CircleAvatar(child: Icon(Icons.person)),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF3B2E6B), borderRadius: BorderRadius.circular(18)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('☀️ Inspiration', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(w.$1, style: const TextStyle(color: Colors.white)),
                Text('- ${w.$2}', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 10),
                Text(w.$3, style: const TextStyle(color: Colors.white)),
                Text('- ${w.$4}', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 8),
                Text('Week ${week + 1} • Changes next week', style: const TextStyle(color: Colors.white54, fontSize: 11)),
              ]))),
            const SizedBox(width: 10),
            Expanded(child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: const [Text('📢 Sponsored', style: TextStyle(fontWeight: FontWeight.bold)), Spacer(), Text('Ad', style: TextStyle(color: Colors.grey, fontSize: 10))]),
                const SizedBox(height: 10),
                Text(ads[adIndex], style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 10),
                ElevatedButton(onPressed: () {}, child: const Text('Shop Now / See More')),
                const SizedBox(height: 6),
                Text('Ad ${adIndex + 1} of ${ads.length} • Auto changes', style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ]))),
          ]),
          const SizedBox(height: 18),
          const Text('What do you need today?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const Text('Let GIWU help you create, learn and do more.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          // FEATURES MARQUEE + MANUAL BUTTON
          Row(children: [
            Expanded(child: SizedBox(height: 92, child: ListView.builder(controller: featuresCtrl, scrollDirection: Axis.horizontal, itemCount: features.length, itemBuilder: (_, i) => InkWell(onTap: () {}, child: Container(width: 80, margin: const EdgeInsets.only(right: 10), child: Column(children: [CircleAvatar(radius: 26, backgroundColor: const Color(0xFFFFF0D6), child: Text(features[i].$1, style: const TextStyle(fontSize: 22))), const SizedBox(height: 6), Text(features[i].$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11))])))))),
            // VISIBLE MANUAL BUTTON
            ElevatedButton(onPressed: moveFeaturesManually, style: ElevatedButton.styleFrom(shape: const CircleBorder(), padding: const EdgeInsets.all(14), backgroundColor: const Color(0xFF7C4DFF), foregroundColor: Colors.white), child: const Icon(Icons.arrow_forward_ios)),
          ]),
          const SizedBox(height: 8),
          const Text('Features scroll automatically. Tap > to move them yourself.', style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 14),
          // MESSAGE GIWU - tapping opens chat, home fades behind
          InkWell(onTap: () => setState(() => chatOpen = true), child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Row(children: const [Icon(Icons.attach_file), SizedBox(width: 8), Expanded(child: Text('Message GIWU', style: TextStyle(color: Colors.grey))), Icon(Icons.mic), SizedBox(width: 8), Icon(Icons.send, color: Color(0xFF7C4DFF))]))),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [ActionChip(label: const Text('✨ Write a song idea'), onPressed: () {}), ActionChip(label: const Text('💡 Plan my trip'), onPressed: () {}), ActionChip(label: const Text('Help me code'), onPressed: () {})]),
        ])),
        // CHAT OVERLAY - faded original stuff behind, like your drawing
        if (chatOpen) Positioned.fill(child: Container(color: Colors.white.withOpacity(0.92), child: SafeArea(child: Column(children: [
          Row(children: [IconButton(onPressed: () => setState(() => chatOpen = false), icon: const Icon(Icons.arrow_back)), const Text('GIWU AI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), const Spacer(), const Text('Chat')]),
          Expanded(child: ListView(children: msgs.map((m) => Card(child: Padding(padding: const EdgeInsets.all(10), child: Text(m)))).toList())),
          Row(children: [IconButton(onPressed: () {}, icon: const Icon(Icons.mic)), Expanded(child: TextField(controller: chatCtrl, decoration: const InputDecoration(hintText: 'Message GIWU...'), onSubmitted: (_) => send())), IconButton(onPressed: send, icon: const Icon(Icons.send))]),
        ]))))),
      ]),
      bottomNavigationBar: BottomNavigationBar(type: BottomNavigationBarType.fixed, selectedItemColor: const Color(0xFF7C4DFF), items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Discover'), BottomNavigationBarItem(icon: Icon(Icons.chat_bubble), label: 'Chats'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')]),
    );
  }
}