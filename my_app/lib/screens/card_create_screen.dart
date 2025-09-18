import 'dart:io';
import 'package:ct484project/models/card_game.dart';
import 'package:ct484project/providers/card_manager.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class CardCreateScreen extends StatefulWidget {
  static const route = '/cardCreate';
  late final CardGame card;
  CardCreateScreen({super.key, CardGame? card}) {
    this.card = card ?? CardGame(id: null, url: null, file: null);
  }

  @override
  State<CardCreateScreen> createState() => _CardCreateScreenState();
}

class _CardCreateScreenState extends State<CardCreateScreen> {
  final _form = GlobalKey<FormState>();
  XFile? _file;
  bool _check = false;
  late CardGame _card;
  @override
  void initState() {
    super.initState();
    _card = widget.card;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() ||
        (_file == null && _card.url == null)) {
      setState(() {
        _check = true;
      });
      return;
    }
    _form.currentState!.save();
    if (_file != null) {
      _card = _card.copyWith(file: File(_file!.path));
    }
    final cardManager = Provider.of<CardManager>(context, listen: false);
    await cardManager.addCardGame(_card);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Thêm/Đổi Card Game'),
        actions: <Widget>[
          IconButton(icon: const Icon(Icons.save), onPressed: _save),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            ImagePickerPreview(_card.url, (file) {
              setState(() {
                _file = file;
              });
            }),
            (_file == null && _check && _card.url == null)
                ? Text(
                    'Ảnh không được trống',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red),
                  )
                : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

class ImagePickerPreview extends StatefulWidget {
  final void Function(XFile file) onPick;
  final String? url;

  const ImagePickerPreview(this.url, this.onPick, {super.key});

  @override
  State<ImagePickerPreview> createState() => _ImagePickerPreviewState();
}

class _ImagePickerPreviewState extends State<ImagePickerPreview> {
  XFile? _image;
  String? _url;
  @override
  void initState() {
    super.initState();
    _url = widget.url;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _image = image;
        _url = null;
      });
      widget.onPick(image);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 10),
        Text(
          'Chọn ảnh',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black),
                borderRadius: BorderRadius.circular(5),
                image: _image == null
                    ? DecorationImage(
                        image: _url == null
                            ? AssetImage('lib/assets/no_image.jpg')
                            : NetworkImage(_url!),
                        fit: BoxFit.cover,
                      )
                    : DecorationImage(
                        image: FileImage(File(_image!.path)),
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            Expanded(
              child: Center(
                child: ElevatedButton.icon(
                  iconAlignment: IconAlignment.end,
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text('Chọn ảnh'),
                  style: ElevatedButton.styleFrom(),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
      ],
    );
  }
}
