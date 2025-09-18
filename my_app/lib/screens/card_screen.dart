import 'package:ct484project/providers/card_manager.dart';
import 'package:ct484project/screens/card_create_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CardScreen extends StatelessWidget {
  static const route = '/cardScreen';
  const CardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Danh sách Card'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed(CardCreateScreen.route);
            },
            icon: Icon(Icons.add),
          ),
        ],
      ),
      body: Consumer<CardManager>(
        builder: (context, cardManager, _) {
          return Column(
            children: [Expanded(child: ListCardScreen(cardManager))],
          );
        },
      ),
    );
  }
}

class ListCardScreen extends StatefulWidget {
  const ListCardScreen(this.cardManager, {super.key});
  final CardManager cardManager;

  @override
  State<ListCardScreen> createState() => _ListCardScreenState();
}

class _ListCardScreenState extends State<ListCardScreen> {
  @override
  void initState() {
    super.initState();
    _create();
  }

  Future<void> _create() async {
    await widget.cardManager.getCardGame();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Text(
            'Tổng card: ${widget.cardManager.cardCount}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
        ),
        Expanded(
          flex: 19,
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 1,
              mainAxisSpacing: 1,
            ),
            itemCount: widget.cardManager.cardCount,
            itemBuilder: (context, index) => Card(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      widget.cardManager.getList[index].url!,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: -10,
                    left: -10,
                    child: IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => CardCreateScreen(
                            card: widget.cardManager.getList[index],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -10,
                    right: -10,
                    child: IconButton(
                      icon: Icon(Icons.close_sharp, color: Colors.red),
                      onPressed: () async {
                        final isDelete = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            actionsAlignment: MainAxisAlignment.center,
                            title: Text(
                              'Xác nhận xóa',
                              textAlign: TextAlign.center,
                            ),
                            content: Text(
                              'Bạn có chắc chắn muốn xóa card này không?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: Text('Hủy'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                child: Text(
                                  'Xóa',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );

                        if (isDelete == true) {
                          await widget.cardManager.deleteCardGame(index);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
