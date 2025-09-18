import 'package:ct484project/models/player.dart';
import 'package:ct484project/providers/player_manager.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatefulWidget {
  static const route = '/history';
  const HistoryScreen(this.name, {super.key});
  final String name;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Player> players = [];
  bool noName = false;
  int pickRank = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lịch sử chơi game')),
      body: Consumer<PlayerManager>(
        builder: (context, playerManager, _) {
          return Column(
            children: [
              RankMenu(
                onPressed: (rank) async {
                  final pickName = noName ? null : widget.name;
                  await playerManager.getGamePlayer(name: pickName, rank: rank);
                  setState(() {
                    players = playerManager.getList;
                    pickRank = rank;
                  });
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: (noName || pickRank == 0)
                        ? null
                        : () async {
                            await playerManager.getGamePlayer(rank: pickRank);
                            setState(() {
                              players = playerManager.getList;
                              noName = !noName;
                            });
                          },
                    child: Text('Tất cả'),
                  ),
                  TextButton(
                    onPressed: (!noName || pickRank == 0)
                        ? null
                        : () async {
                            await playerManager.getGamePlayer(
                              name: widget.name,
                              rank: pickRank,
                            );
                            setState(() {
                              players = playerManager.getList;
                              noName = !noName;
                            });
                          },
                    child: Text('Cá nhân'),
                  ),
                ],
              ),
              Container(
                color: Colors.blue,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'TOP',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.red,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        'PLAYER',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.red,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'TIME',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: players.length,
                  itemBuilder: (context, index) {
                    return Card(
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              (index + 1).toString(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: Text(
                              players[index].name!,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              players[index].time.toString(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class RankMenu extends StatelessWidget {
  const RankMenu({super.key, required this.onPressed});
  final void Function(int rank) onPressed;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'RANK',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        DropdownMenu<int>(
          onSelected: (value) {
            onPressed(value!);
          },
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            isDense: true,
          ),
          textAlign: TextAlign.end,
          textStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: 2, label: '2 x 2'),
            DropdownMenuEntry(value: 4, label: '4 x 4'),
            DropdownMenuEntry(value: 6, label: '6 x 6'),
          ],
        ),
      ],
    );
  }
}
