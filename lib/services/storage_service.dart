import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/coin_model.dart';

class StorageService {
  static const String _portfolioKey = 'portfolio';
  static const String _coinsListKey = 'coins_list';
  Future<void> savePortfolio(List<PortfolioAsset> portfolio) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = portfolio.map((asset) => asset.toJson()).toList();
    await prefs.setString(_portfolioKey, json.encode(jsonList));
  }

  Future<List<PortfolioAsset>> loadPortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_portfolioKey);

    if (jsonString == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => PortfolioAsset.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveCoinsList(List<CoinModel> coins) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = coins.map((coin) => coin.toJson()).toList();
    await prefs.setString(_coinsListKey, json.encode(jsonList));
  }

  Future<List<CoinModel>> loadCoinsList() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_coinsListKey);

    if (jsonString == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => CoinModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> hasCoinsList() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_coinsListKey);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}