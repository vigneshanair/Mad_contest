import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

void main() => runApp(const Willowmere());

class Willowmere extends StatelessWidget {
  const Willowmere({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Willowmere — Halloween Storybook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF08070A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFDA2C38), // blood-red accent
          secondary: Color(0xFF5AD1E6), // cold cyan
          surface: Color(0xFF0E0D12),
          onSurface: Color(0xFFEDEBF0),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: .4),
          bodyLarge: TextStyle(fontSize: 18, height: 1.62),
        ),
      ),
      home: const CoverPage(),
    );
  }
}

/* =============================== ASSETS =============================== */

const _WOODS = 'assets/images/woods.jpg';
const _A_GHOST = 'assets/images/ghost.png';
const _A_VAMP = 'assets/images/vampire.png';
const _A_WOLF = 'assets/images/wolf.png';
const _A_PUMPK = 'assets/images/pumpkin.png';
const _A_PUMPK_RUN = 'assets/images/pumpkin_running.png'; // optional
const _A_TOMB = 'assets/images/tombstone.png';
const _A_GRAVE = 'assets/images/graveyard.png';
const _A_EYE = 'assets/images/eye.png';
const _A_BANNER = 'assets/images/halloween-banner.png';
const _A_KNIFE = 'assets/images/knife.png';

/* =============================== STORY =============================== */

class Node {
  final String id;
  final String scene; // gate|graveyard|manor|cellar|woods
  final String text;
  final List<Choice> choices; // empty => ending
  final String? collect;
  const Node(
      {required this.id,
      required this.scene,
      required this.text,
      required this.choices,
      this.collect});
}

class Choice {
  final String label, nextId;
  const Choice(this.label, this.nextId);
}

final STORY = <String, Node>{
  'start': Node(
    id: 'start',
    scene: 'gate',
    text:
        'Halloween breath fogs the iron gate of Willowmere. Beyond the bars, the woods lean inward like listening shoulders.\n\n'
        'A jack-o’-lantern grins on a stump. It wasn’t there a heartbeat ago.',
    collect: 'pumpkin',
    choices: [
      Choice('Slip through to the graveyard', 'graveyard'),
      Choice('Skirt the path toward the manor', 'manor'),
    ],
  ),

  'graveyard': Node(
    id: 'graveyard',
    scene: 'graveyard',
    text:
        'Tombstones list like crooked teeth. Moss drinks moonlight. A kindly ghost lifts a finger to its lips.\n'
        '“The dead forget,” it whispers, “unless you help them remember.”\n\n'
        'Play **Restless Memory** to calm the sleepers.',
    collect: 'ghost',
    choices: [
      Choice('Restless Memory (mini-game)', 'memory_game'),
      Choice('Duck into the cracked crypt', 'crypt'),
      Choice('Run for the manor', 'manor'),
    ],
  ),

  'manor': Node(
    id: 'manor',
    scene: 'manor',
    text:
        'The door yawns on velvet darkness. On a settee lies a torn banner and an eye-shaped brooch that always points north.\n'
        'You feel watched from behind every mirror.',
    collect: 'eye',
    choices: [
      Choice('Search the library', 'library'),
      Choice('Descend to the cellar', 'cellar'),
    ],
  ),

  'library': Node(
    id: 'library',
    scene: 'manor',
    text:
        'Spines whisper titles as your fingers pass. Between “On Curses” and “Of Candles” rests a silver knife.\n'
        'A margin note reads: *Return what was taken.* The ink is very fresh.',
    choices: [
      Choice('Take the knife and bolt into the woods', 'ending_chase'),
      Choice('Mend the banner under lamplight', 'ending_light'),
    ],
  ),

  'cellar': Node(
    id: 'cellar',
    scene: 'cellar',
    text:
        'Steps tap under your feet that don’t belong to you. A shape paces in the corner, twice your shadow, twice your hunger.',
    choices: [
      Choice('Stand your ground', 'ending_shadow'),
      Choice('Flee back to the graves', 'graveyard'),
    ],
  ),

  'crypt': Node(
    id: 'crypt',
    scene: 'graveyard',
    text:
        'Your family name is newly carved on a stone too old to be newly carved. The ghost tilts its head, patient and almost kind.',
    choices: [
      Choice('Accept the debt of the dead', 'ending_shadow'),
      Choice('Defy it and mend the banner instead', 'ending_light'),
    ],
  ),

  // Endings
  'ending_light': Node(
    id: 'ending_light',
    scene: 'manor',
    text:
        'You stitch the banner. Thread glows like veins. The manor exhales warmth and the mirrors blink.\n'
        'For once, the night looks away first.',
    choices: const [],
  ),
  'ending_chase': Node(
    id: 'ending_chase',
    scene: 'woods',
    text:
        'Knife glittering, you sprint. Branches rake your coat. Laughter follows from no mouth you can name.\n'
        'You don’t look back. You should have.',
    choices: const [],
  ),
  'ending_shadow': Node(
    id: 'ending_shadow',
    scene: 'cellar',
    text:
        'The shadow steps into your ribs. Two heartbeats learn to share one drum. You leave… different.',
    choices: const [],
  ),
  'ending_secret': Node(
    id: 'ending_secret',
    scene: 'graveyard',
    text:
        'The sleepers remember. Stones part; stairs descend into a candlelit room that smells like rain on dust.\n'
        'You leave a flame for the lost. On All Hallows’ Eve, Willowmere will remember your name.',
    choices: const [],
  ),

  // Mini-game trigger
  'memory_game': Node(
    id: 'memory_game',
    scene: 'graveyard',
    text: 'Restless Memory begins…',
    choices: const [],
  ),
};

/* ================================ COVER =============================== */

class CoverPage extends StatelessWidget {
  const CoverPage({super.key});
  @override
  Widget build(BuildContext context) {
    // Precache for smoother first paint
    WidgetsBinding.instance.addPostFrameCallback((_) {
      const assets = [
        _WOODS,
        _A_GHOST,
        _A_VAMP,
        _A_WOLF,
        _A_PUMPK,
        _A_TOMB,
        _A_GRAVE,
        _A_EYE,
        _A_BANNER,
        _A_KNIFE,
        _A_PUMPK_RUN
      ];
      for (final a in assets) precacheImage(AssetImage(a), context);
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0A0A0F), Color(0xFF070609)]),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: BookFrame(
              child: Stack(
                children: [
                  Positioned.fill(child: SafeImg(_WOODS, fit: BoxFit.cover)),
                  const BloodVignette(),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(blurRadius: 38, color: Colors.black54)
                            ],
                          ),
                          child: SafeImg(_A_BANNER,
                              height: 130, fit: BoxFit.contain),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                              minimumSize: const Size(240, 54),
                              backgroundColor: const Color(0xFFDA2C38)),
                          icon: const Icon(Icons.menu_book_outlined),
                          label: const Text('Open the Book'),
                          onPressed: () => Navigator.of(context)
                              .pushReplacement(MaterialPageRoute(
                                  builder: (_) => const Storybook())),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* =============================== STORYBOOK ============================= */

class Storybook extends StatefulWidget {
  const Storybook({super.key});
  @override
  State<Storybook> createState() => _StorybookState();
}

class _StorybookState extends State<Storybook> {
  final StoryState state = StoryState();
  bool _forward = true;

  Future<void> _onChoose(String nextId) async {
    if (nextId == 'memory_game') {
      final won = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const RestlessMemoryGame()),
          ) ??
          false;

      if (won) {
        setState(() => _forward = true);
        state.go('ending_secret');
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.black87,
          content: Text('The graves still murmur… try again.'),
        ));
      }
      return;
    }

    setState(() => _forward = true);
    state.go(nextId);
  }

  void _back() {
    if (state.canGoBack()) {
      setState(() => _forward = false);
      state.backOne();
    } else {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CoverPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final node = state.current;
    return WillPopScope(
      onWillPop: () async {
        if (state.canGoBack()) {
          _back();
          return false;
        }
        return true;
      },
      child: Scaffold(
        body: LayoutBuilder(builder: (context, c) {
          final isWide = c.maxWidth >= 900 && c.maxHeight >= 600;
          final surface = BookSurface(
            left: Illustration(scene: node.scene),
            right: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              transitionBuilder: (child, anim) {
                final dx = _forward ? 1.0 : -1.0;
                return SlideTransition(
                  position:
                      Tween<Offset>(begin: Offset(dx, 0), end: Offset.zero)
                          .animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                );
              },
              child: _RightPage(
                key: ValueKey(node.id),
                node: node,
                state: state,
                onChoose: _onChoose,
                onRestart: state.restart,
              ),
            ),
            isWide: isWide,
          );

          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0D0B10), Color(0xFF08070A)]),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: surface,
                ),
              ),
            ),
          );
        }),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(children: [
              TextButton.icon(
                  onPressed: _back,
                  icon: const Icon(Icons.chevron_left),
                  label:
                      Text(state.canGoBack() ? 'Previous' : 'Back to cover')),
              const SizedBox(width: 8),
              Expanded(
                  child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                    value: _progress(state),
                    minHeight: 6,
                    backgroundColor: Colors.white10),
              )),
              const SizedBox(width: 8),
              TextButton.icon(
                  onPressed: state.restart,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Restart')),
            ]),
          ),
        ),
      ),
    );
  }

  double _progress(StoryState s) => (s.pageIndex / 6).clamp(0.0, 1.0);
}

class StoryState extends ChangeNotifier {
  final List<String> _pages = ['start'];
  final Set<String> collectibles = {};
  int get pageIndex => _pages.length;
  String get currentId => _pages.last;
  Node get current => STORY[currentId]!;

  void go(String id) {
    final n = STORY[id]!;
    if (n.collect != null) collectibles.add(n.collect!);
    _pages.add(id);
    notifyListeners();
  }

  bool canGoBack() => _pages.length > 1;
  void backOne() {
    if (canGoBack()) {
      _pages.removeLast();
      notifyListeners();
    }
  }

  void restart() {
    _pages
      ..clear()
      ..add('start');
    collectibles.clear();
    notifyListeners();
  }
}

/* ============================== BOOK SURFACE =========================== */

class BookSurface extends StatelessWidget {
  final Widget left;
  final Widget right;
  final bool isWide;
  const BookSurface(
      {super.key,
      required this.left,
      required this.right,
      required this.isWide});

  @override
  Widget build(BuildContext context) {
    final book = BookFrame(
      child: Stack(children: [
        const BookSpine(),
        if (isWide)
          Row(children: [
            Expanded(child: BookPagePaper(child: left)),
            Expanded(child: BookPagePaper(child: right)),
          ])
        else
          Column(children: [
            Expanded(child: BookPagePaper(child: left)),
            const Divider(height: 1, color: Colors.white10),
            Expanded(child: BookPagePaper(child: right)),
          ]),
      ]),
    );
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: book);
  }
}

/* ============================ RIGHT PAGE ============================== */

class _RightPage extends StatelessWidget {
  final Node node;
  final StoryState state;
  final void Function(String nextId) onChoose;
  final VoidCallback onRestart;
  const _RightPage(
      {super.key,
      required this.node,
      required this.state,
      required this.onChoose,
      required this.onRestart});

  @override
  Widget build(BuildContext context) {
    final title = switch (node.scene) {
      'graveyard' => 'Chapter: The Graveyard',
      'manor' => 'Chapter: The Manor',
      'cellar' => 'Chapter: The Cellar',
      'woods' => 'Chapter: The Woods',
      _ => 'Chapter: The Gate',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const _Ribbon(),
          const SizedBox(width: 10),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          _CollectiblesRow(state: state),
        ]),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0).withOpacity(.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
              boxShadow: const [
                BoxShadow(
                    blurRadius: 22, color: Colors.black26, spreadRadius: -14)
              ],
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x22FFFFFF), Color(0x11000000)]),
            ),
            child: SingleChildScrollView(
                child: Text(node.text,
                    style: Theme.of(context).textTheme.bodyLarge)),
          ),
        ),
        const SizedBox(height: 12),
        if (node.choices.isEmpty)
          FilledButton.icon(
              icon: const Icon(Icons.menu_book),
              label: const Text('Back to the beginning'),
              onPressed: onRestart)
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: node.choices
                .map((c) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                          backgroundColor: const Color(0xFF1A1316),
                        ),
                        onPressed: () => onChoose(c.nextId),
                        child: Text(c.label),
                      ),
                    ))
                .toList(),
          ),
      ]),
    );
  }
}

/* ============================== ILLUSTRATION =========================== */

class Illustration extends StatelessWidget {
  final String scene;
  const Illustration({super.key, required this.scene});

  @override
  Widget build(BuildContext context) {
    final layers = switch (scene) {
      'graveyard' => [_WOODS, _A_GRAVE, _A_TOMB, _A_GHOST],
      'manor' => [_WOODS, _A_GRAVE, _A_BANNER, _A_EYE],
      'cellar' => [_WOODS, _A_GRAVE, _A_WOLF],
      'woods' => [_WOODS, _A_GRAVE, _A_VAMP],
      _ => [_WOODS, _A_GRAVE, _A_PUMPK],
    };

    return Stack(fit: StackFit.expand, children: [
      ...List.generate(
          layers.length,
          (i) => SafeImg(layers[i],
              fit: i == layers.length - 1 ? BoxFit.contain : BoxFit.cover)),
      const BloodVignette(),
      _CornerKnifeSparkle(), // stateful: don’t mark const
    ]);
  }
}

/* ====================== MINI-GAME: RESTLESS MEMORY =====================

A classic memory match:
- Grid of face-down cards (pairs of: ghost, vampire, wolf, pumpkin).
- Tap to reveal; match pairs before the timer ends.
- Subtle flicker and slight shake on mismatch.
- Beginner-friendly: setState + a couple of Timers.
========================================================================= */

class RestlessMemoryGame extends StatefulWidget {
  const RestlessMemoryGame({super.key});
  @override
  State<RestlessMemoryGame> createState() => _RestlessMemoryGameState();
}

class _RestlessMemoryGameState extends State<RestlessMemoryGame> {
  static const int totalSeconds = 45;
  static const List<String> faces = [
    _A_GHOST,
    _A_VAMP,
    _A_WOLF,
    _A_PUMPK
  ]; // 4 pairs => 8 cards

  final rnd = Random();
  late Timer _timer;
  int remaining = totalSeconds;
  int moves = 0;

  late List<_Card> deck;
  _Card? first;
  bool inputLocked = false;
  double shake = 0;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    final pairs = [...faces, ...faces];
    pairs.shuffle(rnd);
    deck = List.generate(pairs.length, (i) => _Card(id: i, face: pairs[i]));
    remaining = totalSeconds;
    moves = 0;
    first = null;
    inputLocked = false;
    shake = 0;

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        remaining -= 1;
        shake *= 0.85;
      });
      if (remaining <= 0) _lose();
    });
    setState(() {});
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _onTap(_Card c) {
    if (inputLocked || c.matched || c.revealed) return;
    setState(() {
      c.revealed = true;
    });

    if (first == null) {
      first = c;
      return;
    }

    // second reveal
    moves += 1;
    if (c.face == first!.face) {
      // match
      setState(() {
        c.matched = true;
        first!.matched = true;
        first = null;
      });
      if (deck.every((d) => d.matched)) _win();
    } else {
      // mismatch: brief lock + shake + hide later
      inputLocked = true;
      setState(() {
        shake = 10;
      });
      Future.delayed(const Duration(milliseconds: 650), () {
        if (!mounted) return;
        setState(() {
          c.revealed = false;
          first!.revealed = false;
          first = null;
          inputLocked = false;
        });
      });
    }
  }

  void _win() {
    _timer.cancel();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) Navigator.of(context).pop(true);
    });
  }

  void _lose() {
    _timer.cancel();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) Navigator.of(context).pop(false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, c) {
        final cols = (c.maxWidth < 500) ? 2 : 4;
        final cardW = (c.maxWidth - 32 - (cols - 1) * 12) / cols;
        final rows = (deck.length / cols).ceil();
        final cardH = min((c.maxHeight - 120) / rows, cardW * 1.25);

        return Stack(fit: StackFit.expand, children: [
          SafeImg(_WOODS, fit: BoxFit.cover),
          SafeImg(_A_GRAVE, fit: BoxFit.cover),

          // Flicker overlay every few seconds
          IgnorePointer(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: (remaining % 4 == 0) ? 0.18 : 0.06,
              child: Container(color: Colors.black),
            ),
          ),

          // HUD
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                _GlassPill(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Row(children: const [
                      Icon(Icons.memory_outlined),
                      SizedBox(width: 8),
                      Text('Restless Memory'),
                    ]),
                  ),
                ),
                const Spacer(),
                _GlassPill(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Row(children: [
                      const Icon(Icons.timer_outlined),
                      const SizedBox(width: 6),
                      Text('${remaining}s'),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                _GlassPill(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Row(children: [
                      const Icon(Icons.touch_app_outlined),
                      const SizedBox(width: 6),
                      Text('$moves moves'),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                _GlassPill(
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close, color: Colors.white),
                    label: const Text('Quit',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ]),
            ),
          ),

          // Grid
          Center(
            child: Transform.translate(
              offset: Offset((Random().nextDouble() - .5) * shake,
                  (Random().nextDouble() - .5) * shake),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 70, 16, 20),
                child: GridView.builder(
                  itemCount: deck.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: cardW / cardH,
                  ),
                  itemBuilder: (_, i) => _MemoryCardWidget(
                    card: deck[i],
                    onTap: () => _onTap(deck[i]),
                  ),
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

class _Card {
  final int id;
  final String face;
  bool revealed = false;
  bool matched = false;
  _Card({required this.id, required this.face});
}

class _MemoryCardWidget extends StatelessWidget {
  final _Card card;
  final VoidCallback onTap;
  const _MemoryCardWidget({required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final front = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
        color: Colors.black26,
      ),
      child: Center(
          child:
              SafeImg(card.face, width: 72, height: 72, fit: BoxFit.contain)),
    );

    final back = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
            colors: [Color(0xFF1A1316), Color(0xFF0F0B0E)]),
        border: Border.all(color: Colors.white12),
      ),
      child: Center(
          child:
              Icon(Icons.question_mark, color: Colors.white.withOpacity(.8))),
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      transitionBuilder: (child, anim) => ScaleTransition(
          scale: Tween(begin: .9, end: 1.0).animate(anim), child: child),
      child: InkWell(
        key: ValueKey(card.revealed || card.matched),
        onTap: onTap,
        child: Opacity(
          opacity: card.matched ? .85 : 1,
          child: card.revealed || card.matched ? front : back,
        ),
      ),
    );
  }
}

/* =============================== BOOK CHROME ========================== */

class BookFrame extends StatelessWidget {
  final Widget child;
  const BookFrame({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(fit: StackFit.expand, children: [
        Container(
            decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF16131A), Color(0xFF0B0A0F)]),
        )),
        Container(
            decoration: BoxDecoration(boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.65),
              blurRadius: 60,
              spreadRadius: -20),
        ])),
        child,
      ]),
    );
  }
}

class BookPagePaper extends StatelessWidget {
  final Widget child;
  const BookPagePaper({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 14, 10, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0).withOpacity(.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 22, spreadRadius: -16)
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(fit: StackFit.expand, children: [
          child,
          const _DeckledEdges(),
        ]),
      ),
    );
  }
}

class BookSpine extends StatelessWidget {
  const BookSpine({super.key});
  @override
  Widget build(BuildContext context) {
    return Align(
        alignment: Alignment.center,
        child: Container(
          width: 10,
          margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [
              Color(0x33000000),
              Color(0x11000000),
              Color(0x33000000)
            ], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(4),
          ),
        ));
  }
}

class BloodVignette extends StatelessWidget {
  const BloodVignette({super.key});
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
        child: Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [Colors.transparent, Color(0xC0000000)],
            stops: [.6, 1]),
      ),
    ));
  }
}

class _DeckledEdges extends StatelessWidget {
  const _DeckledEdges({super.key});
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
        child: Container(
            decoration: BoxDecoration(
      border: Border(
        left: BorderSide(color: Colors.white.withOpacity(.06), width: 1),
        right: BorderSide(color: Colors.white.withOpacity(.06), width: 1),
      ),
    )));
  }
}

class _Ribbon extends StatelessWidget {
  const _Ribbon({super.key});
  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -pi / 12,
      child: Container(
        width: 20,
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFFDA2C38),
          borderRadius: BorderRadius.circular(6),
          boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black45)],
        ),
      ),
    );
  }
}

class _CollectiblesRow extends StatelessWidget {
  final StoryState state;
  const _CollectiblesRow({required this.state});
  @override
  Widget build(BuildContext context) {
    Widget chip(String id, String asset) {
      final has = state.collectibles.contains(id);
      return Opacity(
        opacity: has ? 1 : .35,
        child: Container(
          margin: const EdgeInsets.only(left: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: has
                ? Theme.of(context).colorScheme.primary.withOpacity(.28)
                : Colors.black26,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(children: [
            SafeImg(asset, width: 16, height: 16),
            const SizedBox(width: 6),
            Text(id),
          ]),
        ),
      );
    }

    return Row(children: [
      chip('pumpkin', _A_PUMPK),
      chip('ghost', _A_GHOST),
      chip('eye', _A_EYE),
    ]);
  }
}

/* ============================== UTILITIES ============================= */

class SafeImg extends StatelessWidget {
  final String path;
  final BoxFit? fit;
  final double? width, height;
  const SafeImg(this.path, {super.key, this.fit, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      width: width,
      height: height,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) =>
          _MissingAssetCard(filename: path.split('/').last),
    );
  }
}

class _MissingAssetCard extends StatelessWidget {
  final String filename;
  const _MissingAssetCard({required this.filename});
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      color: const Color(0xFF1E2129),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.image_not_supported_outlined,
            size: 36, color: Colors.white54),
        const SizedBox(height: 8),
        Text('Missing asset',
            style: TextStyle(color: Colors.redAccent.withOpacity(.9))),
        const SizedBox(height: 4),
        Text(filename, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        const Text('Place this file under assets/images/',
            style: TextStyle(color: Colors.white38, fontSize: 12)),
      ]),
    );
  }
}

/// Frosted glass pill used in HUDs
class _GlassPill extends StatelessWidget {
  final Widget child;
  const _GlassPill({required this.child});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(.35),
            border: Border.all(color: Colors.white12),
          ),
          child: child,
        ),
      ),
    );
  }
}

/* ======================= CORNER KNIFE SPARKLE (Stateful) ============== */

class _CornerKnifeSparkle extends StatefulWidget {
  @override
  State<_CornerKnifeSparkle> createState() => _CornerKnifeSparkleState();
}

class _CornerKnifeSparkleState extends State<_CornerKnifeSparkle>
    with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))
        ..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CurvedAnimation(parent: c, curve: Curves.easeInOut);
    return Positioned(
      left: 10,
      top: 10,
      child: Stack(clipBehavior: Clip.none, children: [
        SafeImg(_A_KNIFE, width: 40),
        Positioned(
          left: 8 + 12 * t.value,
          top: -4 + 8 * t.value,
          child: Opacity(
            opacity: .25 + .5 * (sin(t.value * 2 * pi).abs()),
            child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                    color: Colors.white70, shape: BoxShape.circle)),
          ),
        ),
      ]),
    );
  }
}
