import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/transaction_controller.dart';
import 'add_transaction_sheet.dart';

class TransactionsPage extends GetView<TransactionController> {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Column(
      children: [
        // Search & Filter Chips
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            onChanged: (val) => controller.searchQuery.value = val,
            decoration: InputDecoration(
              hintText: 'Search by note or amount...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.filter_list_off),
                tooltip: 'Reset Filters',
                onPressed: controller.clearFilters,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // Quick Combinable Filter Row
        Obx(
          () => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Expenses'),
                  selected:
                      controller.selectedType.value == TransactionType.expense,
                  onSelected: (sel) {
                    controller.selectedType.value = sel
                        ? TransactionType.expense
                        : null;
                    controller.refreshList();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Income'),
                  selected:
                      controller.selectedType.value == TransactionType.income,
                  onSelected: (sel) {
                    controller.selectedType.value = sel
                        ? TransactionType.income
                        : null;
                    controller.refreshList();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Food'),
                  selected: controller.selectedCategoryId.value == 'food',
                  onSelected: (sel) {
                    controller.selectedCategoryId.value = sel ? 'food' : null;
                    controller.refreshList();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('This Month'),
                  selected: controller.startDate.value != null,
                  onSelected: (sel) {
                    final now = DateTime.now();
                    controller.startDate.value = sel
                        ? DateTime(now.year, now.month, 1)
                        : null;
                    controller.refreshList();
                  },
                ),
              ],
            ),
          ),
        ),

        // Virtualized / Paginated ListView
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.transactions.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.transactions.isEmpty) {
              return const Center(
                child: Text('No matching transactions found.'),
              );
            }

            return NotificationListener<ScrollNotification>(
              onNotification: (scroll) {
                if (scroll.metrics.pixels >=
                    scroll.metrics.maxScrollExtent - 250) {
                  controller.loadNextPage();
                }
                return false;
              },
              child: ListView.builder(
                itemCount:
                    controller.transactions.length +
                    (controller.hasMore.value ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= controller.transactions.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final tx = controller.transactions[index];
                  final isIncome = tx.type == TransactionType.income;

                  return Dismissible(
                    key: ValueKey(tx.sync.id),
                    background: Container(
                      color: Colors.blue,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 20),
                      child: const Icon(Icons.edit, color: Colors.white),
                    ),
                    secondaryBackground: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (direction) async {
                      if (direction == DismissDirection.startToEnd) {
                        // Swipe Right -> Edit
                        Get.bottomSheet(
                          AddTransactionSheet(existingTransaction: tx),
                          isScrollControlled: true,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surface,
                        );
                        return false;
                      }
                      // Swipe Left -> Soft Delete with Undo
                      await controller.deleteWithUndo(tx);
                      return true;
                    },
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isIncome ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(
                        tx.note.isEmpty
                            ? tx.categoryId.capitalizeFirst!
                            : tx.note,
                      ),
                      subtitle: Text(
                        '${tx.categoryId.capitalizeFirst} • ${tx.accountId.replaceAll('_', ' ')} • ${DateFormat.yMMMd().format(tx.date)}',
                      ),
                      trailing: Text(
                        '${isIncome ? '+' : '-'}${currency.format(tx.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isIncome ? Colors.green : Colors.red,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}
