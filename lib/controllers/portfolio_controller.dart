import 'package:get/get.dart';
import '../models/coin_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class PortfolioController extends GetxController {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();
  final RxList<PortfolioAsset> portfolio = <PortfolioAsset>[].obs;
  // final RxList<CoinModel> allCoines = <CoinModel>[].obs;
  final RxList<CoinModel> allCoins = <CoinModel>[].obs;
  final RxMap<String, CoinModel> coinsMap = <String, CoinModel>{}.obs;
  final RxBool isLoadingCoins = false.obs;
  final RxBool isLoadingPrices = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;
  // final RxString errorMessagee = ''.obs;
  double get totalPortfolioValue {
    return portfolio.fold(0.0, (sum, asset) => sum + asset.totalValue);
  }

  @override
  void onInit() {
    super.onInit();
    initializeApp();
  }
  Future<void> initializeApp() async {
    await loadStoredPortfolio();
    await loadCoinsData();
    if (portfolio.isNotEmpty) {
      await fetchPortfolioPrices();
    }
  }
  Future<void> loadCoinsData() async {
    try {
      isLoadingCoins.value = true;
      errorMessage.value = '';

      final hasCached = await _storageService.hasCoinsList();

      if (!hasCached) {
        final coins = await _apiService.fetchCoinsList();
        allCoins.value = coins;

        coinsMap.value = {for (var coin in coins) coin.id: coin};

        await _storageService.saveCoinsList(coins);
      } else {
        final coins = await _storageService.loadCoinsList();
        allCoins.value = coins;
        coinsMap.value = {for (var coin in coins) coin.id: coin};
      }
    } catch (e) {
      errorMessage.value = 'Failed to load coins: $e';
    } finally {
      isLoadingCoins.value = false;
    }
  }

  List<CoinModel> searchCoins(String query) {
    if (query.isEmpty) return [];

    final lowerQuery = query.toLowerCase();
    return allCoins.where((coin) {
      return coin.name.toLowerCase().contains(lowerQuery) ||
          coin.symbol.toLowerCase().contains(lowerQuery) ||
          coin.id.toLowerCase().contains(lowerQuery);
    }).take(50).toList();
  }

  Future<void> loadStoredPortfolio() async {
    try {
      final storedPortfolio = await _storageService.loadPortfolio();
      portfolio.value = storedPortfolio;
    } catch (e) {
      errorMessage.value = 'Failed to load portfolio: $e';
    }
  }

  Future<void> fetchPortfolioPrices() async {
    if (portfolio.isEmpty) return;

    try {
      isLoadingPrices.value = true;
      errorMessage.value = '';

      final coinIds = portfolio.map((asset) => asset.coinId).toList();
      final prices = await _apiService.fetchPrices(coinIds);

      // Update prices
      for (var asset in portfolio) {
        if (prices.containsKey(asset.coinId)) {
          asset.currentPrice = prices[asset.coinId]!;
          print("price ${asset.currentPrice}");
        }
      }

      portfolio.refresh();
      await _storageService.savePortfolio(portfolio);
    } catch (e) {
      errorMessage.value = 'Failed to fetch prices: $e';
    } finally {
      isLoadingPrices.value = false;
    }
  }

  Future<void> refreshPortfolio() async {
    isRefreshing.value = true;
    await fetchPortfolioPrices();
    isRefreshing.value = false;
  }

  Future<bool> addAsset(String coinId, double quantity) async {
    try {
      final existingIndex = portfolio.indexWhere((a) => a.coinId == coinId);

      if (existingIndex != -1) {
        portfolio[existingIndex] = portfolio[existingIndex].copyWith(
          quantity: portfolio[existingIndex].quantity + quantity,
        );
      } else {
        final coin = coinsMap[coinId];
        if (coin == null) return false;

        final price = await _apiService.fetchSinglePrice(coinId) ?? 0.0;
         print("price $price");
        // Add new asset
        portfolio.add(PortfolioAsset(
          coinId: coin.id,
          coinName: coin.name,
          coinSymbol: coin.symbol.toUpperCase(),
          quantity: quantity,
          currentPrice: price,
        ));
      }

      await _storageService.savePortfolio(portfolio);
      return true;
    } catch (e) {
      errorMessage.value = 'Failed to add asset: $e';
      return false;
    }
  }
  Future<void> removeAsset(int index) async {
    try {
      portfolio.removeAt(index);
      await _storageService.savePortfolio(portfolio);
    } catch (e) {
      errorMessage.value = 'Failed to remove asset: $e';
    }
  }

  Future<void> updateAssetQuantity(int index, double newQuantity) async {
    try {
      if (newQuantity <= 0) {
        await removeAsset(index);
      } else {
        portfolio[index] = portfolio[index].copyWith(quantity: newQuantity);
        await _storageService.savePortfolio(portfolio);
      }
    } catch (e) {
      errorMessage.value = 'Failed to update quantity: $e';
    }
  }
}