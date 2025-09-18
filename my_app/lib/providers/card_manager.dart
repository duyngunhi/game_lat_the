import 'dart:math';

import 'package:ct484project/models/card_game.dart';
import 'package:ct484project/services/card_service.dart';
import 'package:flutter/material.dart';

class CardManager with ChangeNotifier {
  final List<CardGame> _listCard = [];

  List<CardGame> pickRank(int rank) {
    _listCard.shuffle();
    final n = (rank * rank / 2).toInt();
    final list = _listCard.take(n).toList();
    final List<CardGame> duplicated = [];
    for (final card in list) {
      duplicated.add(
        CardGame().copyWith(id: card.id, url: card.url),
      );
    }
    list.addAll(duplicated);
    list.shuffle();
    return [...list];
  }

  List<CardGame> get getList {
    return [..._listCard];
  }

  int get cardCount {
    return _listCard.length;
  }

  int get maxRank{
    return sqrt(_listCard.length*2).toInt();
  }

  Future<void> getCardGame() async {
    _listCard.clear();
    try {
      final pb = await CardService.create();
      final jsons = await pb.getCard();
      for (final json in jsons) {
        _listCard.add(CardGame.fromJson(json));
      }
      notifyListeners();
    } catch (e) {
      print('getCardGame error: $e');
    }
  }

  Future<void> addCardGame(CardGame card) async {
    try {
      final pb = await CardService.create();
      if (card.id == null) {
        await pb.addCard(card.toJson, file: card.file);
      } else {
        await pb.updateCard(card.toJson, file: card.file);
      }
      await getCardGame();
    } catch (e) {
      print('addCardGame error: $e');
    }
  }

  Future<void> deleteCardGame(int index) async {
    try {
      final pb = await CardService.create();
      await pb.deleteCard(_listCard[index].id!);
      await getCardGame();
    } catch (e) {
      print('deleteCardGame error: $e');
    }
  }
}
