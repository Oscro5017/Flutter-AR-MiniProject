import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ar_furniture/core/providers/furniture_provider.dart';
import 'package:ar_furniture/core/utils/persist_file.dart';
import 'package:ar_furniture/data/dummy_furniture.dart';
import 'package:ar_furniture/models/furniture_model.dart';

const custom = Furniture(
  name: 'เก้าอี้ทดสอบ',
  subtitle: 'sub',
  categories: ['Chair', 'Outdoor'],
  price: 990,
  image: 'assets/images/furniture/Chair_1.png',
  modelPath: 'assets/furniture_models/Chair_1.glb',
  rating: 4.2,
  soldCount: 7,
  description: 'desc',
  dimensions: '1 x 2 x 3 cm',
  material: 'wood',
  weight: '4 kg',
);

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  // A second provider on the same storage stands for reopening the app.
  FurnitureProvider open() => FurnitureProvider(prefs);

  test('an added product is still there after reopening, with every field', () {
    open().addFurniture(custom);
    final item = open().items.first;
    expect(item.name, custom.name);
    expect(item.categories, custom.categories);
    expect(item.price, custom.price);
    expect(item.image, custom.image);
    expect(item.modelPath, custom.modelPath);
    expect(item.rating, custom.rating);
    expect(item.soldCount, custom.soldCount);
    expect(item.description, custom.description);
    expect(item.dimensions, custom.dimensions);
    expect(item.material, custom.material);
    expect(item.weight, custom.weight);
    expect(open().items.length, furnitureList.length + 1);
  });

  test('a new price on a built-in product reaches cart lookups', () {
    final original = furnitureList.first;
    open().updateFurniture(original.name, original.copyWith(price: 1));
    expect(open().items.first.price, 1);
    expect(findFurniture(original.name).price, 1);
  });

  test('a deleted product stays deleted', () {
    open().deleteFurniture(furnitureList.first.name);
    expect(open().findByName(furnitureList.first.name), isNull);
  });

  test('category changes stay', () {
    final first = open();
    first.addCategory('Outdoor');
    first.renameCategory('Bathroom', 'Washroom');
    first.deleteCategory('Office');
    final again = open();
    expect(again.editableCategories, containsAll(['Outdoor', 'Washroom']));
    expect(again.editableCategories, isNot(contains('Bathroom')));
    expect(again.editableCategories, isNot(contains('Office')));
  });

  test('damaged saved data falls back to the built-in catalog', () async {
    await prefs.setString('furniture_catalog', 'not json');
    expect(open().items.length, furnitureList.length);
  });

  test('a picked file is copied out of the temporary folder', () async {
    final temp = Directory.systemTemp.createTempSync('pick');
    final docs = Directory.systemTemp.createTempSync('docs');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
      docs.deleteSync(recursive: true);
    });
    final picked = File('${temp.path}/model.glb')..writeAsStringSync('glb');
    final saved = await persistPickedFile(picked.path, docs);
    temp.deleteSync(recursive: true);
    expect(saved, endsWith('model.glb'));
    expect(File(saved).readAsStringSync(), 'glb');
  });
}
