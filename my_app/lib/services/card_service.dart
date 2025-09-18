import 'dart:io';
import 'package:pocketbase/pocketbase.dart';
import 'package:ct484project/services/pocketbase_client.dart';
import 'package:http/http.dart' as http;

class CardService {
  PocketBase pb;
  String userId;

  CardService._(this.pb, this.userId);

  static Future<CardService> create() async {
    final pb = await getPocketbaseInstance();
    final userId = pb.authStore.record!.id;
    return CardService._(pb, userId);
  }

  Future<List<Map<String, dynamic>>> getCard() async {
    final List<Map<String, dynamic>> jsons = [];
    try {
      final records = await pb.collection('card').getFullList();
      for (final record in records) {
        final json = record.data;
        final fileName = record.getStringValue('image');
        json['url'] = pb.files.getUrl(record, fileName).toString();
        jsons.add(json);
      }
      return jsons;
    } catch (e) {
      print('getCards error: $e');
      return [];
    }
  }

  Future<void> addCard(Map<String, dynamic> json, {File? file}) async {
    try {
      List<http.MultipartFile>? files;
      if (file != null) {
        final multipartFile = http.MultipartFile.fromBytes(
          'image',
          await file.readAsBytes(),
          filename: '${DateTime.now().toIso8601String()}_${file.path.split('/').last}',
        );
        files = [multipartFile];
      } else {
        files = [];
      }
      await pb.collection('card').create(body: json, files: files);
    } catch (e) {
      print('addCard error: $e');
    }
  }

  Future<void> updateCard(Map<String, dynamic> json, {File? file}) async {
    final id=json['id'];
    try {
      if (file != null) {
        final multipartFile = http.MultipartFile.fromBytes(
          'image',
          await file.readAsBytes(),
          filename: file.path.split('/').last,
        );
        await pb.collection('card').update(id,body: json, files: [multipartFile]);
      }else{
      await pb.collection('card').update(id,body: json);
      } 
    } catch (e) {
      print('updateCard error: $e');
    }
  }

  Future<void> deleteCard(String id)async{
    try{
      await pb.collection('card').delete(id);
    } catch (e){
      print('deleteCard error: $e');
    }
  }
}
