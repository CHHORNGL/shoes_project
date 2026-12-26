import 'package:flutter/foundation.dart';

import '../data/shoe_data.dart';
import '../models/shoe.dart';
import '../services/shoe_api_service.dart';

class ShoeProvider extends ChangeNotifier {
  ShoeProvider({ShoeApiService? apiService})
    : _apiService = apiService ?? ShoeApiService(),
      _shoes = getSeedShoes();

  final ShoeApiService _apiService;
  final List<Shoe> _shoes;

  List<Shoe> get shoes => List.unmodifiable(_shoes);
  bool isLoading = false;
  bool hasLiveCatalog = false;
  String? errorMessage;

  Future<void> loadShoes() async {
    if (_apiService.baseUrl.isEmpty || isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final fetchedShoes = await _apiService.fetchShoes();
      _shoes
        ..clear()
        ..addAll(fetchedShoes);
      hasLiveCatalog = true;
      errorMessage = null;
    } catch (_) {
      errorMessage = 'Catalog refresh unavailable.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addNewShoe(Shoe shoe) async {
    try {
      final savedShoe = await _apiService.addShoe(shoe);
      _shoes.insert(0, savedShoe);
      errorMessage = null;
      notifyListeners();
      return true;
    } catch (_) {
      _shoes.insert(0, shoe);
      errorMessage = 'API not available. Shoe was added locally only.';
      notifyListeners();
      return false;
    }
  }
}
