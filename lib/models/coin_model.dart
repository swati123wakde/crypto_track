class CoinModel {

  final String id;
  final String symbol;
  final String name;

  CoinModel({
    required this.id,
    required this.symbol,
    required this.name,
  });

  factory CoinModel.fromJson(Map<String, dynamic> json) {
    return CoinModel(
      id: json['id'] ?? '',
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'name': name,
    };
  }
}

class PortfolioAsset {
  final String coinId;
  final String coinName;
  final String coinSymbol;
  final double quantity;
  double currentPrice;

  PortfolioAsset({
    required this.coinId,
    required this.coinName,
    required this.coinSymbol,
    required this.quantity,
    this.currentPrice = 0.0,
  });

  double get totalValue => quantity * currentPrice;

  factory PortfolioAsset.fromJson(Map<String, dynamic> json) {
    return PortfolioAsset(
      coinId: json['coinId'] ?? '',
      coinName: json['coinName'] ?? '',
      coinSymbol: json['coinSymbol'] ?? '',
      quantity: (json['quantity'] ?? 0).toDouble(),
      currentPrice: (json['currentPrice'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coinId': coinId,
      'coinName': coinName,
      'coinSymbol': coinSymbol,
      'quantity': quantity,
      'currentPrice': currentPrice,
    };
  }

  PortfolioAsset copyWith({
    String? coinId,
    String? coinName,
    String? coinSymbol,
    double? quantity,
    double? currentPrice,
  }) {
    return PortfolioAsset(
      coinId: coinId ?? this.coinId,
      coinName: coinName ?? this.coinName,
      coinSymbol: coinSymbol ?? this.coinSymbol,
      quantity: quantity ?? this.quantity,
      currentPrice: currentPrice ?? this.currentPrice,
    );
  }
}