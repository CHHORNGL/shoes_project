import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shoes_project/services/shoe_api_service.dart';
import 'package:shoes_project/state/app_store.dart';
import 'package:shoes_project/data/shoe_data.dart';

void main() {
  test('catalog GET and POST preserve the existing API contract', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final url = 'http://127.0.0.1:${server.port}';
    final api = ShoeApiService(baseUrl: '$url/');
    final shoe = {
      'shoe_name': 'API runner',
      'image_url': '/media/runner.webp',
      'shoe_price': '123.50',
      'shoe_sizes': '39,41',
      'category': 'Running',
    };
    Map<String, dynamic>? posted;
    server.listen((req) async {
      expect(req.uri.path, '/shoes');
      req.response.headers.contentType = ContentType.json;
      if (req.method == 'POST') {
        posted = jsonDecode(
          await utf8.decoder.bind(req).join(),
        ) as Map<String, dynamic>;
        req.response.statusCode = 201;
        req.response.write(jsonEncode(shoe));
      } else {
        req.response.write(
          jsonEncode({
            'data': [shoe],
          }),
        );
      }
      await req.response.close();
    });
    final item = (await api.fetchShoes()).single;
    expect(item.name, 'API runner');
    expect(item.sizes, [39, 41]);
    expect(item.image, '$url/media/runner.webp');
    expect(item.category, 'Running');
    expect((await api.addShoe(item)).price, 123.5);
    expect(posted?['sizes'], '39,41');
    expect(posted?['name'], 'API runner');
  });

  test('damaged local records leave other saved pairs available', () async {
    final store = AppStore.instance;
    await store.resetForTesting(
      mockValues: {
        'favourites': jsonEncode([
          {'name': 'invalid'},
          shoes.first.toJson(),
        ]),
        'cart_items': 'broken JSON',
      },
    );
    expect(store.cartItems, isEmpty);
    expect(store.favourites.single.name, shoes.first.name);
  });
}
