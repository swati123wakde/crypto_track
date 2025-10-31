import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/coin_model.dart';

class ApiService {
  static const String baseUrl = 'https://api.coingecko.com/api/v3';//given

  Future<List<CoinModel>> fetchCoinsList() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/coins/list'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((coin) => CoinModel.fromJson(coin)).toList();
      } else {
        throw Exception('Failed to load coins list: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching coins list: $e');
    }
  }

  Future<Map<String, double>> fetchPrices(List<String> coinIds) async {
    if (coinIds.isEmpty) return {};

    try {
      final idsString = coinIds.join(',');
      final response = await http.get(
        //ADD COIN ID ------
        Uri.parse('$baseUrl/simple/price?ids=$idsString&vs_currencies=usd'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final Map<String, double> prices = {};

        data.forEach((coinId, priceData) {
          if (priceData['usd'] != null) {
            prices[coinId] = (priceData['usd'] as num).toDouble();
          }
        });

        return prices;
      } else {
        throw Exception('Failed to load prices: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching prices: $e');
    }
  }

  Future<double?> fetchSinglePrice(String coinId) async {
    try {
      final prices = await fetchPrices([coinId]);
      return prices[coinId];
    } catch (e) {
      return null;
    }
  }
}
