import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/item_cubit.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final TextEditingController controller = TextEditingController();

  // ---- DELETE CONFIRMATION ----
  Future<bool> confirmDelete(BuildContext context) async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Delete Task"),
            content: const Text("Are you sure you want to delete this task?"),
            actions: [
              TextButton(
                child: const Text("Cancel"),
                onPressed: () => Navigator.of(context).pop(false),
              ),
              TextButton(
                child: const Text(
                  "Delete",
                  style: TextStyle(color: Colors.red),
                ),
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    // NEW COLOR PALETTE
    final primary = const Color(0xFF31694E); // AppBar, left border
    final backgroundColor = const Color(0xFFF0E491); // Background
    final buttonColor = const Color(0xFF0D5EA6); // Add button
    final cardColor = const Color(0xFFD97D55); // Task container
    final deleteColor = const Color(0xFFA72703); // Delete accent
    final textColor = const Color(0xFFA72703); // Text color
    final checkboxDoneColor = const Color(0xFF31694E); // Checkbox color

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primary,
        title: const Text(
          "My Tasks",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: BlocBuilder<ItemCubit, ItemState>(
        builder: (context, state) {
          final items = state.items;

          return Column(
            children: [
              // INPUT + ADD BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFFFF8D0),
                          labelText: "Enter new task",
                          labelStyle: TextStyle(color: textColor),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: primary.withOpacity(0.8),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 40,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          if (controller.text.isNotEmpty) {
                            context.read<ItemCubit>().addItem(controller.text);
                            controller.clear();
                          }
                        },
                        child: const Text(
                          "Add",
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // LIST OF ITEMS
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: deleteColor, width: 2),
                          ),
                          child: const Text(
                            "No items yet...",
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];

                          return Dismissible(
                            key: Key(item.id),
                            direction: DismissDirection.horizontal,

                            // SWIPE RIGHT → MARK AS DONE
                            background: Container(
                              color: Colors.green,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 20),
                              child: const Icon(
                                Icons.check_circle,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),

                            // SWIPE LEFT → DELETE
                            secondaryBackground: Container(
                              color: deleteColor,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),

                            // ---- DELETE CONFIRMATION ----
                            confirmDismiss: (direction) async {
                              if (direction == DismissDirection.startToEnd) {
                                // LEFT → RIGHT → done
                                context.read<ItemCubit>().toggleItem(item.id);
                                return false; // don't remove item
                              } else {
                                // RIGHT → LEFT → delete (but confirm)
                                return await confirmDelete(context);
                              }
                            },

                            onDismissed: (_) {
                              context.read<ItemCubit>().deleteItem(item.id);
                            },

                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 12,
                              ),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border(
                                  left: BorderSide(color: primary, width: 5),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: item.isDone,
                                    activeColor: checkboxDoneColor,
                                    onChanged: (_) {
                                      context.read<ItemCubit>().toggleItem(
                                        item.id,
                                      );
                                    },
                                  ),
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: textColor,
                                        decoration: item.isDone
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.delete,
                                      color: deleteColor,
                                    ),

                                    // ---- DELETE CONFIRMATION ----
                                    onPressed: () async {
                                      final shouldDelete = await confirmDelete(
                                        context,
                                      );
                                      if (shouldDelete) {
                                        context.read<ItemCubit>().deleteItem(
                                          item.id,
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
