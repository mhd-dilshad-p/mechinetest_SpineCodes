import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/vegetable_provider.dart';
import '../../domain/entities/vegetable.dart';
import '../../core/enums.dart';
import 'add_vegetable_screen.dart';

class VegetableManagementScreen extends StatefulWidget {
  const VegetableManagementScreen({super.key});

  @override
  State<VegetableManagementScreen> createState() => _VegetableManagementScreenState();
}

class _VegetableManagementScreenState extends State<VegetableManagementScreen> {
  VegetableStatus _selectedStatus = VegetableStatus.available;

  @override
  Widget build(BuildContext context) {
    final vegProvider = context.watch<VegetableProvider>();
    final allVegetables = vegProvider.vegetables;

    final availableCount = allVegetables.where((v) => v.status == VegetableStatus.available).length;
    final unavailableCount = allVegetables.where((v) => v.status == VegetableStatus.outOfStock).length;

    final displayList = allVegetables.where((v) => v.status == _selectedStatus).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Top Status Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2926),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatusTab(
                        label: 'Available $availableCount',
                        isSelected: _selectedStatus == VegetableStatus.available,
                        onTap: () => setState(() => _selectedStatus = VegetableStatus.available),
                      ),
                    ),
                    Expanded(
                      child: _StatusTab(
                        label: 'Unavailable $unavailableCount',
                        isSelected: _selectedStatus == VegetableStatus.outOfStock,
                        onTap: () => setState(() => _selectedStatus = VegetableStatus.outOfStock),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Vegetable List
            Expanded(
              child: vegProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: displayList.length,
                      itemBuilder: (context, index) {
                        final vegetable = displayList[index];
                        return _VegetableCard(
                          vegetable: vegetable,
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AddVegetableScreen(vegetable: vegetable)),
                          ),
                          onToggle: (val) {
                            final updatedVeg = Vegetable(
                              id: vegetable.id,
                              name: vegetable.name,
                              price: vegetable.price,
                              unit: vegetable.unit,
                              availableUnits: vegetable.availableUnits,
                              stockQuantity: vegetable.stockQuantity,
                              status: val ? VegetableStatus.available : VegetableStatus.outOfStock,
                              imageUrl: vegetable.imageUrl,
                              createdDate: vegetable.createdDate,
                            );
                            context.read<VegetableProvider>().updateVegetable(updatedVeg);
                          },
                        );
                      },
                    ),
            ),
            // Bottom Add Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddVegetableScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D2926),
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text(
                  '+ Add New Vegetable',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusTab({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5A5A5A) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: Colors.white.withOpacity(0.3), width: 1.5) : null,
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

class _VegetableCard extends StatelessWidget {
  final Vegetable vegetable;
  final VoidCallback onEdit;
  final Function(bool) onToggle;

  const _VegetableCard({
    required this.vegetable,
    required this.onEdit,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = vegetable.status == VegetableStatus.available;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              if (vegetable.imageUrl != null && vegetable.imageUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(vegetable.imageUrl!.contains(',') 
                        ? vegetable.imageUrl!.split(',').last 
                        : vegetable.imageUrl!.replaceFirst('base64:', '')),
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                  ),
                )
              else
                _buildPlaceholderImage(),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vegetable.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D2926)),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Fresh Vegetables',
                      style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${vegetable.price.toStringAsFixed(0)} / ${vegetable.unit.name}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stock: ${vegetable.stockQuantity}',
                      style: TextStyle(
                        fontSize: 13, 
                        color: vegetable.stockQuantity > 0 ? Colors.green[700] : Colors.red[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Edit Button
              SizedBox(
                width: 110,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16, color: Colors.black87),
                  label: const Text('Edit', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: BorderSide(color: Colors.grey[300]!),
                    backgroundColor: Colors.grey[50],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Available Switch Container
              Container(
                width: 160, // Increased more to ensure full text visibility
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isAvailable ? const Color(0xFFE8F5E9) : const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isAvailable ? const Color(0xFFA5D6A7) : const Color(0xFFE0E0E0),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        isAvailable ? 'Available' : 'Unavailable',
                        style: TextStyle(
                          color: isAvailable ? const Color(0xFF2E7D32) : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5, // Slightly smaller for perfect fit
                        ),
                        overflow: TextOverflow.visible, // Changed to visible
                      ),
                    ),
                    Transform.scale(
                      scale: 0.75,
                      child: Switch(
                        value: isAvailable,
                        onChanged: (newValue) {
                          _showStatusConfirmation(context, newValue, vegetable, onToggle);
                        },
                        activeColor: Colors.white,
                        activeTrackColor: const Color(0xFF4CAF50),
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        ]
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.eco, color: Color(0xFF4CAF50), size: 32),
    );
  }

  void _showStatusConfirmation(BuildContext context, bool newValue, Vegetable vegetable, Function(bool) onToggle) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                newValue ? 'Available' : 'Unavailable',
                style: TextStyle(
                  color: newValue ? Colors.green : Colors.red,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Are you sure the vegetable is ${newValue ? 'available' : 'unavailable'}?',
                style: TextStyle(color: Colors.grey[600], fontSize: 15),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F8F8),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text(
                            'Cancel',
                            style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        onToggle(newValue);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: newValue ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text(
                            'Yes',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
