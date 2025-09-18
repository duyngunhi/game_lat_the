class Player {
  String? name;
  int? time;

  Player({this.name, this.time=0});

  Player copyWith({String? name, int? time}) {
    return Player(name: name ?? this.name, time: time ?? this.time);
  }

  Map<String, dynamic> get toJson {
    return {'name': name, 'time': time};
  }

  static Player fromJson(Map<String, dynamic> json) {
    return Player(
      name: json['name'].toString(),
      time: (json['time'] as num).toInt(),
    );
  }
}
