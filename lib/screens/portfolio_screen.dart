import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/portfolio_controller.dart';
import '../widgets/portfolio_card.dart';
import '../widgets/total_value_header.dart';
// import '../widget/value.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PortfolioController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('MY PORTFOLIO'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refreshPortfolio(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingCoins.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.red),
                SizedBox(height: 20),
                Text(
                  'Loading coins data...',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          );
        }
        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),
                  const SizedBox(height: 20),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => controller.initializeApp(),
                    child: const Text('RETRY'),
                  ),
                ],
              ),
            ),
          );
        }
        if (controller.portfolio.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 100,
                  color: const Color(0xFF2196F3).withOpacity(0.3),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Your portfolio is empty',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tap the + button to add your first crypto',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white38,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: const Color(0xFF2196F3),
          backgroundColor: Colors.black,
          onRefresh: () => controller.refreshPortfolio(),
          child: Column(
            children: [
              TotalValueHeader(
                totalValue: controller.totalPortfolioValue,
                isLoading: controller.isLoadingPrices.value,
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.portfolio.length,
                  itemBuilder: (context, index) {
                    final asset = controller.portfolio[index];
                    return Dismissible(
                      key: Key(asset.coinId),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF2196F3),
                              Color(0xFF1976D2),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        return await Get.dialog<bool>(
                          AlertDialog(
                            backgroundColor: const Color(0xFF1A1A1A),
                            title: const Text(
                              'Remove Asset',
                              style: TextStyle(color: Colors.white),
                            ),
                            content: Text(
                              'Remove ${asset.coinName} from your portfolio?',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(result: false),
                                child: const Text(
                                  'CANCEL',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),
                              TextButton(
                                onPressed: () => Get.back(result: true),
                                child: const Text(
                                  'REMOVE',
                                  style: TextStyle(color: Color(0xFF2196F3)),
                                ),
                              ),
                            ],
                          ),
                        ) ?? false;
                      },
                      onDismissed: (direction) {
                        controller.removeAsset(index);
                        Get.snackbar(
                          'Removed',
                          '${asset.coinName} removed from portfolio',
                          backgroundColor: const Color(0xFF2196F3),
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                          margin: const EdgeInsets.all(10),
                        );
                      },
                      child: PortfolioCard(
                        asset: asset,
                        isLoading: controller.isLoadingPrices.value,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/add-asset'),
        icon: const Icon(Icons.add),
        label: const Text('ADD CRYPTO'),
      ),
    );
  }
}