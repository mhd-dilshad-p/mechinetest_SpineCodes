import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import '../providers/vegetable_provider.dart';
import '../../domain/entities/vegetable.dart';
import '../../core/enums.dart';

class AddVegetableScreen extends StatefulWidget {
  final Vegetable? vegetable; // For editing

  const AddVegetableScreen({super.key, this.vegetable});

  @override
  State<AddVegetableScreen> createState() => _AddVegetableScreenState();
}

class _AddVegetableScreenState extends State<AddVegetableScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _sortOrderController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  
  VegetableUnit _selectedUnit = VegetableUnit.kg;
  List<VegetableUnit> _availableUnits = [VegetableUnit.kg];
  File? _image;
  bool _isLoading = false;
  String? _existingImageUrl;

  @override
  void initState() {
    super.initState();
    if (widget.vegetable != null) {
      _nameController.text = widget.vegetable!.name;
      _sortOrderController.text = widget.vegetable!.sortOrder.toString();
      _priceController.text = widget.vegetable!.price.toString();
      _stockController.text = widget.vegetable!.stockQuantity.toString();
      _selectedUnit = widget.vegetable!.unit;
      _availableUnits = List.from(widget.vegetable!.availableUnits);
      _existingImageUrl = widget.vegetable!.imageUrl;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage(String id) async {
    if (_image == null) return _existingImageUrl;
    
    // Using Base64 only as requested (no cloud storage)
    final bytes = await _image!.readAsBytes();
    return 'base64:${base64Encode(bytes)}';
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      debugPrint('DEBUG: Current User UID: ${user?.uid}');
      
      final id = widget.vegetable?.id ?? const Uuid().v4();
      debugPrint('DEBUG: Target Document ID: $id');

      final imageUrl = await _uploadImage(id);
      
      if (imageUrl == null && _image != null) {
        debugPrint('WARNING: Image upload failed, but proceeding with Firestore save.');
      }

      final vegetable = Vegetable(
        id: id,
        name: _nameController.text.trim(),
        sortOrder: int.tryParse(_sortOrderController.text.trim()) ?? 0,
        price: double.tryParse(_priceController.text.trim()) ?? 0.0,
        stockQuantity: int.tryParse(_stockController.text.trim()) ?? 0,
        unit: _selectedUnit,
        availableUnits: _availableUnits,
        status: widget.vegetable?.status ?? VegetableStatus.available,
        createdDate: widget.vegetable?.createdDate ?? DateTime.now(),
        imageUrl: imageUrl,
      );

      if (widget.vegetable == null) {
        await context.read<VegetableProvider>().addVegetable(vegetable);
      } else {
        await context.read<VegetableProvider>().updateVegetable(vegetable);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vegetable saved successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add New Vegetable',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Picker
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.grey,
                            style: BorderStyle.solid,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: _image != null
                              ? Image.file(_image!, fit: BoxFit.cover)
                              : _existingImageUrl != null
                                  ? Image.network(_existingImageUrl!, fit: BoxFit.cover)
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Icon(Icons.upload, size: 40, color: Colors.grey),
                                        SizedBox(height: 12),
                                        Text(
                                          'Click to upload image',
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                      ],
                                    ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Sort Number
                    _buildLabel('Sort Number *'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _sortOrderController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('Enter sort number'),
                    ),
                    const SizedBox(height: 20),
                    // Name
                    _buildLabel('Vegetable Name *'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      decoration: _inputDecoration('e.g., Tomato'),
                      validator: (v) => v!.isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 20),
                    // Price (Hidden in screenshot but needed for functional app)
                    _buildLabel('Price (₹) *'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('Price per unit'),
                    ),

                    const SizedBox(height: 20),
                    _buildLabel('Stock Count *'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('e.g., 100'),
                      validator: (v) => v!.isEmpty ? 'Stock is required' : null,
                    ),
                    const SizedBox(height: 20),
                    _buildLabel('Available Units'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: VegetableUnit.values.map((unit) {
                        final isSelected = _availableUnits.contains(unit);
                        return _UnitChip(
                          label: unit == VegetableUnit.kg ? 'Kg' : unit.name[0].toUpperCase() + unit.name.substring(1),
                          isSelected: isSelected,
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                if (_availableUnits.length > 1) {
                                  _availableUnits.remove(unit);
                                  if (_selectedUnit == unit) {
                                    _selectedUnit = _availableUnits.first;
                                  }
                                }
                              } else {
                                _availableUnits.add(unit);
                                // If it was empty or somehow invalid, reset to first
                                if (!_availableUnits.contains(_selectedUnit)) {
                                  _selectedUnit = _availableUnits.first;
                                }
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 40),
                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text('Cancel', style: TextStyle(color: Colors.black)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2D2926),
                              minimumSize: const Size(0, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text('Submit', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.withAlpha(100)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}

class _UnitChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _UnitChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2D2926) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF2D2926) : Colors.grey.withAlpha(100),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
