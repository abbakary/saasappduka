import 'package:flutter/material.dart';
import '../models/advertisement.dart';
import '../services/ad_service.dart';

class AdProvider with ChangeNotifier {
  final AdService _adService = AdService();
  List<Advertisement> _ads = [];
  bool _isLoading = false;

  List<Advertisement> get ads => _ads;
  bool get isLoading => _isLoading;

  Future<void> fetchAds() async {
    _isLoading = true;
    notifyListeners();

    try {
      _ads = await _adService.getAdvertisements();
    } catch (e) {
      print('Error in AdProvider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Advertisement> getAdsByPlacement(String placement) {
    return _ads.where((ad) => 
      ad.isActive && 
      ad.placements.contains(placement) &&
      ad.startDate.isBefore(DateTime.now()) &&
      ad.endDate.isAfter(DateTime.now())
    ).toList();
  }
}
