import 'package:ct484project/providers/card_manager.dart';
import 'package:ct484project/providers/player_manager.dart';
import 'package:ct484project/screens/card_create_screen.dart';
import 'package:ct484project/screens/card_screen.dart';
import 'package:ct484project/screens/game_screen.dart';
import 'package:ct484project/screens/history_screen.dart';
import 'package:ct484project/services/pocketbase_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  final pb = await getPocketbaseInstance();
  await pb.collection('users').authWithPassword('admin@gmail.com', '12345678');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.lightBlueAccent,
      surface: Colors.yellow[100],
      surfaceTint: Colors.grey[200],
    );
    final themeData = ThemeData(
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 4,
        shadowColor: colorScheme.shadow,
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: TextStyle(color: colorScheme.onSurface, fontSize: 20),
      ),
    );
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (ctx) => CardManager()),
        ChangeNotifierProvider(create: (ctx) => PlayerManager()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Trò chơi lật hình',
        theme: themeData,
        routes: {
          CardCreateScreen.route: (ctx) => CardCreateScreen(),
          CardScreen.route: (ctx) => CardScreen(),
        },
        home: Builder(
          builder: (ctx) => Scaffold(
            appBar: AppBar(title: Center(child: Text('Trò chơi lật hình'))),
            body: Consumer<CardManager>(
              builder: (context, cardManager, _) => LogGameScreen(cardManager),
            ),
          ),
        ),
      ),
    );
  }
}

class LogGameScreen extends StatefulWidget {
  const LogGameScreen(this.cardManager, {super.key});
  final CardManager cardManager;

  @override
  State<LogGameScreen> createState() => _LogGameScreenState();
}

class _LogGameScreenState extends State<LogGameScreen> {
  final TextEditingController _controller = TextEditingController(text: '');
  bool checkName = false;
  String? playerName;
  late final CardManager cardManager;
  @override
  void initState() {
    super.initState();
    _create();
  }

  Future<void> _create() async {
    cardManager = widget.cardManager;
    await cardManager.getCardGame();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: 15),
        Center(
          child: Container(
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(),
              image: DecorationImage(
                image: AssetImage('lib/assets/logo.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        (playerName != null)
            ? Text(
                playerName == 'admin'
                    ? 'ADMIN'
                    : (checkName ? 'NGƯỜI CHƠI CŨ' : 'NGƯỜI CHƠI MỚI'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              )
            : Text(
                'TÊN NGƯỜI CHƠI',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
        (playerName == null)
            ? Center(
                child: Container(
                  margin: EdgeInsets.all(5),
                  width: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: TextField(
                    controller: _controller,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                    ],
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 8),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              )
            : Text(
                '$playerName',
                style: TextStyle(color: Colors.blue, fontSize: 16),
              ),
        (playerName == null)
            ? ElevatedButton(
                onPressed: () async {
                  if (_controller.text.trim() == '') return;
                  final check = await PlayerManager().checkGamePlayer(
                    _controller.text,
                  );
                  setState(() {
                    checkName = check;
                    playerName = _controller.text;
                  });
                },
                child: Text('Bắt Đầu'),
              )
            : ElevatedButton(
                onPressed: () async {
                  setState(() {
                    checkName = false;
                    playerName = null;
                  });
                },
                child: Text('Sửa Đổi'),
              ),
        (playerName != null)
            ? Expanded(
                child: Column(
                  children: [
                    (playerName == 'admin')
                        ? ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pushNamed(CardScreen.route);
                            },
                            child: Text('Quản lý Card'),
                          )
                        : SizedBox.shrink(),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => HistoryScreen(playerName!),
                          ),
                        );
                      },
                      child: Text('Lịch sử chơi game'),
                    ),
                    Text(
                      'Chế độ',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: SizedBox(
                        width: 130,
                        child: ListView.builder(
                          itemCount: cardManager.maxRank,
                          itemBuilder: (context, index) =>
                              ((index + 1) % 2 == 0 && index > 0)
                              ? ElevatedButton(
                                  onPressed: () {
                                    if (playerName != null) {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => GameScreen(
                                            playerName!,
                                            index + 1,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: Text('${index + 1} x ${index + 1}'),
                                )
                              : SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox.shrink(),
      ],
    );
  }
}
