import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:shop_module/domain/entities/order.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../../core/enums.dart';
import 'order_detail_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  final String initialTab;
  const OrderHistoryScreen({super.key, this.initialTab = 'All'});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String _activeCategory = 'Scheduled'; // 'Scheduled' or 'Order'
  OrderStatus? _selectedStatus;
  String? _selectedStore;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    if (widget.initialTab == 'Order') {
      _activeCategory = 'Order';
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final shopId = context.read<AuthProvider>().repository.getUserId();
      context.read<OrderProvider>().fetchOrders(shopId: shopId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final allOrders = orderProvider.orders;

    // Filter Logic
    final filteredOrders = allOrders.where((order) {
      // Category filter (Simplified for demo)
      if (_activeCategory == 'Scheduled' && order.status != OrderStatus.pending) return false;
      if (_activeCategory == 'Order' && order.status == OrderStatus.pending) return false;

      // Status filter
      if (_selectedStatus != null && order.status != _selectedStatus) return false;

      // Store filter
      if (_selectedStore != null && _selectedStore != 'All' && order.shopName != _selectedStore) return false;

      // Date Range filter
      if (_startDate != null) {
        final orderDate = DateTime(order.createdDate.year, order.createdDate.month, order.createdDate.day);
        final start = DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
        
        if (_endDate != null) {
          final end = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);
          if (orderDate.isBefore(start) || orderDate.isAfter(end)) return false;
        } else {
          if (!orderDate.isAtSameMomentAs(start)) return false;
        }
      }

      return true;
    }).toList();

    final scheduledCount = allOrders.where((o) => o.status == OrderStatus.pending).length;
    final orderCount = allOrders.where((o) => o.status != OrderStatus.pending).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Orders',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildCategorySwitcher(scheduledCount, orderCount),
          _buildFilterRow(),
          _buildStatusPills(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                final shopId = context.read<AuthProvider>().repository.getUserId();
                await orderProvider.fetchOrders(shopId: shopId);
              },
              child: filteredOrders.isEmpty
                  ? _buildEmptyState(orderProvider.isLoading)
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        return _DetailedOrderCard(
                          index: index + 1,
                          order: filteredOrders[index],
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySwitcher(int scheduled, int orders) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2926),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildCategoryTab('Scheduled $scheduled', _activeCategory == 'Scheduled'),
          _buildCategoryTab('Order $orders', _activeCategory == 'Order'),
        ],
      ),
    );
  }

  Widget _buildCategoryTab(String label, bool isActive) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeCategory = label.contains('Scheduled') ? 'Scheduled' : 'Order'),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF423E3B) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isActive ? Border.all(color: Colors.grey.withOpacity(0.5)) : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _buildFilterButton(
              icon: Icons.filter_list,
              label: _selectedStore ?? 'Filter by Store',
              onTap: _showStoreFilter,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildFilterButton(
              icon: Icons.calendar_today_outlined,
              label: _startDate == null 
                  ? 'Filter by Date' 
                  : _endDate == null 
                      ? DateFormat('dd MMM').format(_startDate!)
                      : '${DateFormat('dd MMM').format(_startDate!)} - ${DateFormat('dd MMM').format(_endDate!)}',
              onTap: _showDateFilter,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.black54),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.black54),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPills() {
    final statuses = ['All', 'Pending', 'Approved', 'Rejected', 'Completed', 'Cancelled'];
    return Container(
      height: 60,
      margin: const EdgeInsets.only(top: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: statuses.length,
        itemBuilder: (context, index) {
          final label = statuses[index];
          final status = _getStatusFromLabel(label);
          final isSelected = _selectedStatus == status && (label != 'All' || _selectedStatus == null);
          if (label == 'All' && _selectedStatus == null) {
            // Special case for 'All'
          }

          return GestureDetector(
            onTap: () => setState(() => _selectedStatus = status),
            child: Container(
              margin: const EdgeInsets.only(right: 12, top: 10, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: (label == 'All' && _selectedStatus == null) || isSelected ? Colors.white : const Color(0xFFF2F2F2),
                borderRadius: BorderRadius.circular(25),
                border: (label == 'All' && _selectedStatus == null) || isSelected 
                    ? Border.all(color: Colors.black) 
                    : null,
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: (label == 'All' && _selectedStatus == null) || isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  OrderStatus? _getStatusFromLabel(String label) {
    if (label == 'All') return null;
    return OrderStatus.values.firstWhere(
      (e) => e.toString().split('.').last.toLowerCase() == label.toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }

  void _showStoreFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Store', style: TextStyle(fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              'All',
              'Veg Graam',
              'Green Haven',
              'Veggie Delight',
              'Harvest Basket',
              'Nature\'s Bounty',
              'Fresh Fields',
              'Garden Fresh Mart',
              'The Veggie Patch'
            ].map((store) => ListTile(
              title: Text(store),
              selected: _selectedStore == store || (store == 'All' && _selectedStore == null),
              selectedTileColor: Colors.blue.withOpacity(0.1),
              onTap: () {
                setState(() => _selectedStore = store == 'All' ? null : store);
                Navigator.pop(context);
              },
            )).toList(),
          ),
        ),
      ),
    );
  }

  void _showDateFilter() {
    PickerDateRange? tempRange = _startDate != null ? PickerDateRange(_startDate, _endDate) : null;
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Date', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 320,
                child: SfDateRangePicker(
                  backgroundColor: Colors.white,
                  onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
                    if (args.value is PickerDateRange) {
                      tempRange = args.value;
                    }
                  },
                  selectionMode: DateRangePickerSelectionMode.range,
                  initialSelectedRange: tempRange,
                  headerStyle: const DateRangePickerHeaderStyle(
                    backgroundColor: Colors.white,
                    textAlign: TextAlign.center,
                    textStyle: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 16),
                  ),
                  monthViewSettings: const DateRangePickerMonthViewSettings(
                    firstDayOfWeek: 1,
                    viewHeaderStyle: DateRangePickerViewHeaderStyle(
                      backgroundColor: Colors.white,
                      textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey),
                    ),
                  ),
                  monthCellStyle: const DateRangePickerMonthCellStyle(
                    todayTextStyle: TextStyle(color: Color(0xFF4C73FF), fontWeight: FontWeight.bold),
                  ),
                  selectionColor: const Color(0xFF4C73FF),
                  startRangeSelectionColor: const Color(0xFF4C73FF),
                  endRangeSelectionColor: const Color(0xFF4C73FF),
                  rangeSelectionColor: const Color(0xFF4C73FF).withOpacity(0.15),
                  todayHighlightColor: const Color(0xFF4C73FF),
                  rangeTextStyle: const TextStyle(color: Colors.black),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                        });
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Clear', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (tempRange != null) {
                          setState(() {
                            _startDate = tempRange!.startDate;
                            _endDate = tempRange!.endDate;
                          });
                        }
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4C73FF),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Apply', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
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

  Widget _buildEmptyState(bool isLoading) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No orders found matching your filters',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
          TextButton(
            onPressed: () => setState(() {
              _selectedStatus = null;
              _selectedStore = null;
              _startDate = null;
              _endDate = null;
            }),
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}

class _DetailedOrderCard extends StatelessWidget {
  final int index;
  final OrderEntity order;

  const _DetailedOrderCard({required this.index, required this.order});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(
            order: order,
            orderNumber: index,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$index. ORD${order.id.substring(0, 8).toUpperCase()}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF2D2926),
                  ),
                ),
                _buildStatusBadge(order.status),
              ],
            ),
            const SizedBox(height: 16),
            ...order.items.take(3).toList().asMap().entries.map<Widget>((entry) {
              final idx = entry.key + 1;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text('$idx ${item.name}', style: const TextStyle(fontSize: 15, color: Colors.black87)),
                    const Spacer(),
                    Text('${item.quantity} ${item.unit.toString().split('.').last}', style: const TextStyle(fontSize: 15, color: Colors.black87)),
                  ],
                ),
              );
            }).toList(),
            if (order.items.length > 3)
              Text('+ ${order.items.length - 3} more items', style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(), // Spacer
                Text(
                  DateFormat('dd/MM/yyyy, hh:mma').format(order.createdDate).toLowerCase(),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black26),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
    Color color;
    String label = status.toString().split('.').last.toUpperCase();
    
    switch (status) {
      case OrderStatus.pending:
        color = const Color(0xFFFFE0B2);
        label = 'PENDING';
        break;
      case OrderStatus.approved:
        color = const Color(0xFFE8F5E9);
        label = 'APPROVED';
        break;
      case OrderStatus.completed:
        color = const Color(0xFFE3F2FD);
        label = 'COMPLETED';
        break;
      case OrderStatus.rejected:
        color = const Color(0xFFFFEBEE);
        label = 'REJECTED';
        break;
      default:
        color = Colors.grey.shade100;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _getTextColor(color),
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Color _getTextColor(Color bg) {
    if (bg == const Color(0xFFFFE0B2)) return Colors.orange.shade800;
    if (bg == const Color(0xFFE8F5E9)) return Colors.green.shade800;
    if (bg == const Color(0xFFE3F2FD)) return Colors.blue.shade800;
    if (bg == const Color(0xFFFFEBEE)) return Colors.red.shade800;
    return Colors.black54;
  }
}
