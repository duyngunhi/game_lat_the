import 'package:pocketbase/pocketbase.dart';
import 'package:ct484project/services/pocketbase_client.dart';

class PlayerService {
  PocketBase pb;
  String userId;

  PlayerService._(this.pb, this.userId);

  static Future<PlayerService> create() async {
    final pb = await getPocketbaseInstance();
    final userId = pb.authStore.record!.id;
    return PlayerService._(pb, userId);
  }

  Future<bool?> checkPlayer(String name) async {
    try {
      await pb.collection('player').getFirstListItem("name='$name'");
      return true;
    } on ClientException catch (e) {
      if (e.statusCode == 404) return false;
      print('_checkPlayer error: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getPlayer({
    String? name,
    int? rank,
  }) async {
    try {
      final List<Map<String, dynamic>> jsons = [];
      String? filter;
      if (name != null || rank != null) {
        List<String> conditions = [];
        if (name != null) conditions.add("name='$name'");
        if (rank != null) conditions.add("rank=$rank");
        filter = conditions.join(" && ");
      }
      final records = await pb.collection('player').getFullList(filter: filter);
      for (final record in records) {
        final json = record.data;
        jsons.add(json);
      }
      return jsons;
    } catch (e) {
      print('getPlayer error: $e');
      return [];
    }
  }

  Future<void> addPlayer(Map<String, dynamic> json) async {
    try {
      await pb.collection('player').create(body: json);
    } catch (e) {
      print('addPlayer error: $e');
    }
  }
}
