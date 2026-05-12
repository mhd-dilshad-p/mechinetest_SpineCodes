import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/vegetable.dart';
import '../providers/cart_provider.dart';
import '../../core/enums.dart';

class VegetableCard extends StatefulWidget {
  final Vegetable vegetable;
  final VoidCallback? onDelete;

  const VegetableCard({super.key, required this.vegetable, this.onDelete});

  @override
  State<VegetableCard> createState() => _VegetableCardState();
}

class _VegetableCardState extends State<VegetableCard> {
  String selectedUnit = 'kg';

  @override
  void initState() {
    super.initState();
    try {
      final unitName = widget.vegetable.unit.toString().split('.').last;
      if (unitName.isNotEmpty) {
        selectedUnit = widget.vegetable.unit == VegetableUnit.kg
            ? 'kg'
            : unitName[0].toUpperCase() + unitName.substring(1);
      } else {
        selectedUnit = 'kg';
      }
    } catch (e) {
      selectedUnit = 'kg';
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('[VegetableCard] Building card for: ${widget.vegetable.name}');
    final cartProvider = context.watch<CartProvider>();
    final isOutOfStock = widget.vegetable.stockQuantity <= 0;
    final units = widget.vegetable.availableUnits
        .map(
          (u) {
            final uName = u.toString().split('.').last;
            return u == VegetableUnit.kg
              ? 'kg'
              : uName[0].toUpperCase() + uName.substring(1);
          },
        )
        .toList();

    final quantity = cartProvider.getQuantity(
      widget.vegetable.id,
      selectedUnit,
    );
    final summary = cartProvider.getSummary(widget.vegetable.id);

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Image
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F6F9),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: _buildVegetableImage(widget.vegetable),
                ),
              ),
              const SizedBox(width: 15),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.vegetable.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D2926),
                      ),
                    ),
                    if (summary.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          summary,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        // Unit Chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: units.map((unit) {
                            final isSelected = selectedUnit == unit;
                            return InkWell(
                              onTap: () => setState(() => selectedUnit = unit),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : const Color(0xFFF5F6F9),
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF4C73FF) : Colors.transparent,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  unit,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? const Color(0xFF4C73FF) : Colors.grey[600],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        // Action Button or Quantity Selector
                        if (isOutOfStock)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey[600],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Out of Stock',
                              style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          )
                        else if (quantity > 0)
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F6F9),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildQtyBtn(Icons.remove, () => cartProvider.removeOneItem(widget.vegetable.id, selectedUnit)),
                                Container(
                                  width: 35,
                                  height: 35,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.symmetric(vertical: BorderSide(color: Colors.grey[300]!)),
                                  ),
                                  child: Text(
                                    quantity.toString().padLeft(2, '0'),
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                _buildQtyBtn(Icons.add, () => cartProvider.addItem(widget.vegetable, selectedUnit)),
                              ],
                            ),
                          )
                        else
                          InkWell(
                            onTap: () => cartProvider.addItem(widget.vegetable, selectedUnit),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: const Color(0xFFF0F2F5)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Add',
                                style: TextStyle(
                                  color: Color(0xFF4C73FF),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (widget.onDelete != null)
          Positioned(
            right: 10,
            top: 10,
            child: InkWell(
              onTap: widget.onDelete,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.red, size: 16),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 35,
        height: 35,
        child: Icon(icon, size: 18, color: Colors.grey[600]),
      ),
    );
  }

  Widget _buildVegetableImage(Vegetable vegetable) {
    if (vegetable.imageUrl != null &&
        vegetable.imageUrl!.startsWith('base64:')) {
      try {
        final base64String = vegetable.imageUrl!.replaceFirst('base64:', '');
        return Image.memory(
          base64Decode(base64String),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      } catch (e) {
        return _buildPlaceholder();
      }
    }

    return Image.asset(
      'assets/images/${vegetable.name.toLowerCase()}.png',
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return const Icon(Icons.eco, color: Colors.green, size: 30);
  }
}

