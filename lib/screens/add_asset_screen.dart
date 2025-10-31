import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/portfolio_controller.dart';
// import '../controllers/portfoliocontroller.dart';
import '../models/coin_model.dart';

class AddAssetScreen extends StatefulWidget {
  const AddAssetScreen({Key? key}) : super(key: key);

  @override
  State<AddAssetScreen> createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends State<AddAssetScreen> {
  final controller = Get.find<PortfolioController>();
  final searchController = TextEditingController();
  final quantityController = TextEditingController();

  CoinModel? selectedCoin;
  List<CoinModel> searchResults = [];
  bool isSearching = false;

  @override
  void dispose() {
    searchController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        searchResults = [];
        isSearching = false;
      } else {
        isSearching = true;
        searchResults = controller.searchCoins(query);
      }
    });
  }

  void _selectCoin(CoinModel coin) {
    setState(() {
      selectedCoin = coin;
      searchController.text = '${coin.name} (${coin.symbol.toUpperCase()})';
      searchResults = [];
      isSearching = false;
    });
  }

  Future<void> _addAsset() async {
    if (selectedCoin == null) {
      Get.snackbar(
        'Error',
        'Please select a cryptocurrency',
        backgroundColor: const Color(0xFF2196F3),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final quantityText = quantityController.text.trim();
    if (quantityText.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a quantity',
        backgroundColor: const Color(0xFF2196F3),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final quantity = double.tryParse(quantityText);
    if (quantity == null || quantity <= 0) {
      Get.snackbar(
        'Error',
        'Please enter a valid positive number',
        backgroundColor: const Color(0xFF2196F3),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Show loading
    Get.dialog(
      const Center(
        child: CircularProgressIndicator(color: Color(0xFF2196F3)),
      ),
      barrierDismissible: false,
    );

    final success = await controller.addAsset(selectedCoin!.id, quantity);

    Get.back();

    if (success) {
      Get.back();
      Get.snackbar(
        'Success',
        '${selectedCoin!.name} added to portfolio',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Error',
        'Failed to add asset. Please try again.',
        backgroundColor: const Color(0xFF2196F3),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ADD CRYPTOCURRENCY'),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          setState(() {
            searchResults = [];
            isSearching = false;
          });
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Cryptocurrency',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2196F3),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: searchController,
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  hintText: 'Search by name or symbol',
                  prefixIcon: Icon(Icons.search, color: Color(0xFF2196F3)),
                  suffixIcon: Icon(Icons.arrow_drop_down, color: Color(0xFF2196F3)),
                ),
              ),
              if (isSearching && searchResults.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  constraints: const BoxConstraints(maxHeight: 250),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF2196F3)),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      final coin = searchResults[index];
                      return ListTile(
                        title: Text(
                          coin.name,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          coin.symbol.toUpperCase(),
                          style: const TextStyle(color: Color(0xFF2196F3)),
                        ),
                        onTap: () => _selectCoin(coin),
                      );
                    },
                  ),
                ),

              if (isSearching && searchResults.isEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF2196F3)),
                  ),
                  child: const Center(
                    child: Text(
                      'No results found',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),

              const SizedBox(height: 30),
              if (selectedCoin != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF2196F3), width: 2),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 30,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedCoin!.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              selectedCoin!.symbol.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF2196F3),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF2196F3)),
                        onPressed: () {
                          setState(() {
                            selectedCoin = null;
                            searchController.clear();
                          });
                        },
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 30),
              const Text(
                'Enter Quantity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2196F3),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: quantityController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                decoration: const InputDecoration(
                  hintText: 'e.g., 0.5',
                  prefixIcon: Icon(Icons.numbers, color: Color(0xFF2196F3)),
                ),
              ),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _addAsset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'ADD TO PORTFOLIO',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}