import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/cart_controller.dart';
import '../../../core/data/models/cart_model.dart';
import '../../../core/utils/currency_helper.dart';

class CartItemCard extends StatelessWidget {
  final CartController controller;
  final Item item;

  const CartItemCard({
    key,
    required this.controller,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final foodMedia = item.food?.media;
    final foodImage = foodMedia != null && foodMedia.isNotEmpty
        ? foodMedia.first.url ?? ""
        : "";

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //-----------------------------------------
          // Food Image
          //-----------------------------------------

          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              foodImage,
              cacheWidth: (72 * MediaQuery.devicePixelRatioOf(context)).ceil(),
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 72,
                height: 72,
                color: Colors.grey.shade200,
                child: const Icon(Icons.fastfood),
              ),
            ),
          ),

          const SizedBox(width: 12),

          //-----------------------------------------
          // Details
          //-----------------------------------------

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.food?.name ?? "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        controller.removeCartItem(item.id!);
                      },
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "1 Plate",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    CurrencyAmount(
                      amount: (item.food?.price?.round() ?? 0).toString(),
                      iconSize: 15,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    _quantitySelector(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quantitySelector() {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xffFF6B00),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(
            Icons.remove,
            () {
              if (item.quantity! > 1) {
                controller.updateCartItem(
                  item.id!,
                  item.quantity! - 1,
                );
              } else {
                controller.removeCartItem(item.id!);
              }
            },
          ),
          Container(
            width: 40,
            alignment: Alignment.center,
            child: Text(
              "${item.quantity}",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _button(
            Icons.add,
            () {
              controller.updateCartItem(
                item.id!,
                item.quantity! + 1,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _button(
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 38,
        height: 38,
        child: Icon(
          icon,
          size: 18,
          color: const Color(0xffFF6B00),
        ),
      ),
    );
  }
}
