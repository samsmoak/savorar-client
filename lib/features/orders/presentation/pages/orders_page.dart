import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../../core/widgets/savorar_header.dart';
import '../../data/models/order.dart';
import '../bloc/orders_list_bloc.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<OrdersListBloc>().add(const OrdersListLoadRequested());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<OrdersListBloc, OrdersListState>(
        builder: (context, state) {
          return Column(
            children: [
              _Header(controller: _tabController),
                if (state.status == OrdersListStatus.loading &&
                    state.orders.isEmpty)
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          LoadingShimmer(height: 110),
                          SizedBox(height: 12),
                          LoadingShimmer(height: 110),
                        ],
                      ),
                    ),
                  )
                else if (state.status == OrdersListStatus.error &&
                    state.orders.isEmpty)
                  Expanded(
                    child: ErrorState(
                      message: state.errorMessage,
                      onRetry: () => context
                          .read<OrdersListBloc>()
                          .add(const OrdersListLoadRequested()),
                    ),
                  )
                else
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _OrdersTab(orders: state.active),
                        _OrdersTab(orders: state.history),
                      ],
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller});
  final TabController controller;
  @override
  Widget build(BuildContext context) {
    return SavorarHeader(
      bottomBorder: false,
      horizontalPadding: 16,
      verticalPadding: 6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Orders',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              )),
          const SizedBox(height: 14),
          Theme(
            data: Theme.of(context).copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            child: TabBar(
              controller: controller,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.primary,
              indicatorSize: TabBarIndicatorSize.label,
              indicatorWeight: 2,
              dividerColor: AppColors.hairline,
              labelColor: AppColors.text,
              unselectedLabelColor: AppColors.text3,
              labelStyle:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              unselectedLabelStyle:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              tabs: const [Tab(text: 'Active'), Tab(text: 'Past')],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({required this.orders});
  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return EmptyState(
        title: 'No orders here',
        message: 'Your past and active orders will appear here.',
        icon: Icons.receipt_long_outlined,
        actionLabel: 'Discover restaurants',
        onAction: () => context.go(AppRoutes.home),
      );
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        context.read<OrdersListBloc>().add(const OrdersListLoadRequested());
        await context
            .read<OrdersListBloc>()
            .stream
            .firstWhere((s) => s.status != OrdersListStatus.loading);
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _OrderCard(order: orders[i]),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Order order;

  bool get _live =>
      order.status == OrderStatus.newOrder ||
      order.status == OrderStatus.preparing ||
      order.status == OrderStatus.ready;

  String get _statusLabel {
    switch (order.status) {
      case OrderStatus.newOrder:
        return 'New';
      case OrderStatus.preparing:
        return 'In progress';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.completed:
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get _items =>
      order.items.map((l) => l.name).take(3).join(', ');

  String get _date {
    final now = DateTime.now();
    final created = order.createdAt;
    final diff = now.difference(created);
    if (diff.inHours < 24) return 'Today · ${DateFormat.jm().format(created)}';
    if (diff.inDays < 2) {
      return 'Yesterday · ${DateFormat.jm().format(created)}';
    }
    return '${DateFormat.MMMd().format(created)} · ${DateFormat.jm().format(created)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(_date,
                    style:
                        const TextStyle(fontSize: 11, color: AppColors.text3)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _live ? AppColors.primary : AppColors.surface2,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _statusLabel.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: _live ? Colors.white : AppColors.text2,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const RadialGradient(
                    colors: [Color(0xFFC64A2A), Color(0xFF2A1810)],
                    stops: [0.0, 0.7],
                  ),
                ),
                alignment: Alignment.center,
                child:
                    const Text('🍛', style: TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.restaurantName.isNotEmpty
                            ? order.restaurantName
                            : 'Restaurant',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        )),
                    const SizedBox(height: 2),
                    Text(
                      _items,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.text3),
                    ),
                    const SizedBox(height: 4),
                    Text('\$${order.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.hairline),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => context.push(AppRoutes.orderTracking(
                        order.restaurantId, order.orderNumber)),
                    child: Text(
                      _live ? 'Track' : 'Reorder',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.hairline),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _showReceipt(context, order),
                    child: const Text('Receipt',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        )),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showReceipt(BuildContext context, Order order) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Order #${order.orderNumber}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  )),
              const SizedBox(height: 12),
              for (final l in order.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('${l.quantity}× ${l.name}',
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.text2)),
                      ),
                      Text('\$${l.itemTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text)),
                    ],
                  ),
                ),
              const Divider(color: AppColors.hairline, height: 24),
              _row('Subtotal', order.subtotal),
              if (order.deliveryFee > 0)
                _row('Delivery', order.deliveryFee),
              const SizedBox(height: 4),
              _row('Total', order.total, bold: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, double v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: TextStyle(
                    fontSize: bold ? 15 : 13,
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
                    color: bold ? AppColors.text : AppColors.text2,
                  )),
            ),
            Text('\$${v.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: bold ? 15 : 13,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: bold ? AppColors.primary : AppColors.text,
                )),
          ],
        ),
      );
}
