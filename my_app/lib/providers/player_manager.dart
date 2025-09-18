import 'package:ct484project/models/player.dart';
import 'package:ct484project/services/player_service.dart';
import 'package:flutter/widgets.dart';

class PlayerManager with ChangeNotifier {
  final List<Player> _players = [];

  List<Player> get getList {
    _players.sort(
      (a, b) =>
          (a.time ?? 0).compareTo(b.time ?? 0),
    );
    return [..._players];
  }

  Future<bool> checkGamePlayer(String name) async {
    try {
      final pb = await PlayerService.create();
      final check= await pb.checkPlayer(name);
      return check!;
    } catch (e) {
      print('checkGamePlayer error: $e');
      rethrow;
    }
  }

  Future<void> getGamePlayer({String? name, int? rank}) async {
    _players.clear();
    try {
      final pb = await PlayerService.create();
      final jsons = await pb.getPlayer(name: name, rank: rank);
      for (final json in jsons) {
        _players.add(Player.fromJson(json));
      }
      notifyListeners();
    } catch (e) {
      print('getGamePlayer error: $e');
    }
  }

  Future<void> addGamePlayer(Player player, int rank) async {
    try {
      final pb = await PlayerService.create();
      final json = player.toJson;
      json['rank'] = rank;
      await pb.addPlayer(json);
      await getGamePlayer();
      notifyListeners();
    } catch (e) {
      print('addGamePlayer error: $e');
    }
  }
}
