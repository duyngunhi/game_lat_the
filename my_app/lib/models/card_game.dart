import 'dart:io';

class CardGame {
  String? id;
  String? url;
  bool state;
  bool canFlip;
  File? file;

  CardGame({
    this.id,
    this.url,
    this.file,
    this.state = false,
    this.canFlip = true,
  });
  CardGame copyWith({String? id, String? url, File? file}) {
    return CardGame(
      id: id ?? this.id,
      url: url ?? this.url,
      file: file ?? this.file,
    );
  }

  Map<String, dynamic> get toJson {
    return {'id': id, 'url': url};
  }

  static CardGame fromJson(Map<String, dynamic> json) {
    return CardGame(
      id: json['id'].toString(),
      url: json['url'].toString(),
    );
  }
}
