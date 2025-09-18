import 'dart:async';

import 'package:ct484project/models/card_game.dart';
import 'package:ct484project/models/player.dart';
import 'package:ct484project/providers/card_manager.dart';
import 'package:ct484project/providers/player_manager.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GameScreen extends StatelessWidget {
  static const route = '/game';
  const GameScreen(this.name, this.rank,{super.key});
  final String name;
  final int rank;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Game')),
      body: Consumer<CardManager>(
        builder: (context, cardManager, _) {
          return CardListScreen(cardManager: cardManager, rank: rank, name: name);
        },
      ),
    );
  }
}

class CardListScreen extends StatefulWidget {
  const CardListScreen({
    required this.cardManager,
    required this.rank,
    required this.name,
    super.key,
  });
  final CardManager cardManager;
  final int rank;
  final String name;

  @override
  State<CardListScreen> createState() => _CardListScreenState();
}

class _CardListScreenState extends State<CardListScreen> {
  late List<GlobalKey<FlipCardState>> _keys;
  List<CardGame> cards = [];
  late int _checkIndex;
  bool _check = false;
  bool _load = true;
  int _rank = 0;
  bool _wait = false;
  @override
  void initState() {
    super.initState();
    _create();
  }

  Future<void> _create() async {
    await widget.cardManager.getCardGame();
    setState(() {
      cards = widget.cardManager.pickRank(widget.rank);
      _keys = List.generate(cards.length, (_) => GlobalKey<FlipCardState>());
      _load = false;
    });
  }

  String _endTimeFormat(int endSeconds) {
    final minutes = (endSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (endSeconds % 60).toString().padLeft(2, '0');
    return '$minutes : $seconds';
  }

  Future<void> _finishGame(int endTime) async {
    final playerManager = Provider.of<PlayerManager>(context, listen: false);
    final player = Player().copyWith(name: widget.name, time: endTime);
    await playerManager.addGamePlayer(player, widget.rank);
  }

  @override
  Widget build(BuildContext context) {
    if (_load) {
      return Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        Expanded(
          flex: 1,
          child: TimeCountScreen(_rank == (widget.rank*widget.rank~/2), (endTime) async {
            bool save;
            try {
              save = await showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Text(
                      'Kết quả',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red),
                    ),
                    content: Text(
                      _endTimeFormat(endTime),
                      textAlign: TextAlign.center,
                    ),
                    actionsAlignment: MainAxisAlignment.center,
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: Text('Lưu'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text('Hủy'),
                      ),
                    ],
                  );
                },
              );
            } catch (e) {
              save = false;
            }
            if (save) {
              await _finishGame(endTime);
            }
            Navigator.of(context).pop();
          }),
        ),
        Expanded(
          flex: 9,
          child: GridView.count(
            crossAxisCount: widget.rank,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
            padding: const EdgeInsets.all(5),
            children: List.generate(widget.rank * widget.rank, (index) {
              if (cards[index].state) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(),
                    image: DecorationImage(
                      image: NetworkImage(cards[index].url!),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              } else {
                return GestureDetector(
                  onTap: () async {
                    if (!cards[index].canFlip || _wait) {
                      return;
                    }
                    await _keys[index].currentState?.controller?.forward();
                    if (_check) {
                      setState(() {
                        _wait = true;
                      });
                      if (cards[index].id == cards[_checkIndex].id &&
                          _checkIndex != index) {
                        setState(() {
                          cards[index].state = true;
                          cards[_checkIndex].state = true;
                          _check = false;
                          _rank++;
                          _wait = false;
                        });
                      } else {
                        await Future.delayed(Duration(seconds: 1));
                        _keys[index].currentState?.controller?.reverse();
                        _keys[_checkIndex].currentState?.controller?.reverse();
                        setState(() {
                          _wait = false;
                          _check = false;
                          cards[index].canFlip = true;
                          cards[_checkIndex].canFlip = true;
                        });
                      }
                    } else {
                      setState(() {
                        cards[index].canFlip = false;
                        _check = true;
                        _checkIndex = index;
                        _wait = false;
                      });
                    }
                  },
                  child: FlipCardImage(
                    card: cards[index],
                    globalKey: _keys[index],
                  ),
                );
              }
            }),
          ),
        ),
      ],
    );
  }
}

class FlipCardImage extends StatelessWidget {
  final CardGame card;
  final GlobalKey<FlipCardState> globalKey;

  const FlipCardImage({required this.card, super.key, required this.globalKey});

  @override
  Widget build(BuildContext context) {
    return FlipCard(
      key: globalKey,
      speed: 500,
      direction: FlipDirection.HORIZONTAL,
      flipOnTouch: false,
      front: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(),
          image: DecorationImage(
            image: AssetImage('lib/assets/font_image.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
      back: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(),
          image: DecorationImage(
            image: NetworkImage(card.url!),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class TimeCountScreen extends StatefulWidget {
  const TimeCountScreen(this.end, this.onPressed, {super.key});
  final bool end;
  final void Function(int endTime) onPressed;

  @override
  State<TimeCountScreen> createState() => _TimeCountScreenState();
}

class _TimeCountScreenState extends State<TimeCountScreen> {
  Timer? _time;
  int _seconds = 0;
  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _time?.cancel();
    super.dispose();
  }

  void _start() {
    _time = Timer.periodic(Duration(seconds: 1), (time) {
      if (widget.end) {
        _time?.cancel();
        widget.onPressed(_seconds);
      } else {
        setState(() {
          _seconds++;
        });
      }
    });
  }

  String get _timeFormat {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return '$minutes : $seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        _timeFormat,
        style: TextStyle(
          fontSize: 38,
          fontWeight: FontWeight.bold,
          color: Colors.red,
        ),
      ),
    );
  }
}
