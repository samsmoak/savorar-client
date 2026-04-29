import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../restaurant/data/repositories/restaurant_repository.dart';
import '../../data/models/order.dart';
import '../bloc/order_tracking_bloc.dart';

class OrderTrackingPage extends StatefulWidget {
  const OrderTrackingPage({
    super.key,
    required this.restaurantId,
    required this.orderNumber,
  });
  final String restaurantId;
  final String orderNumber;

  @override
  State<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrderTrackingBloc>().add(
          OrderTrackingStarted(
            restaurantId: widget.restaurantId,
            orderNumber: widget.orderNumber,
          ),
        );
  }

  Future<void> _showContactDialog(BuildContext context, Order order) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    String name = order.restaurantName;
    String phone = order.restaurantPhone;
    if (phone.isEmpty || name.isEmpty) {
      try {
        final r = await getIt<RestaurantRepository>().get(order.restaurantId);
        if (phone.isEmpty) phone = r.phone;
        if (name.isEmpty) name = r.name;
      } catch (_) {}
    }
    if (!context.mounted) return;
    if (name.isEmpty) name = 'the restaurant';
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Contact $name'),
        content: phone.isNotEmpty
            ? SelectableText(phone)
            : const Text('Contact details are not available.'),
        actions: [
          if (phone.isNotEmpty)
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: phone));
                navigator.pop();
                messenger.showSnackBar(
                    const SnackBar(content: Text('Copied')));
              },
              child: const Text('Copy'),
            ),
          TextButton(onPressed: navigator.pop, child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<OrderTrackingBloc, OrderTrackingState>(
        builder: (context, state) {
          if (state.status == OrderTrackingStatus.loading &&
              state.order == null) {
            return const SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(children: [
                  LoadingShimmer(height: 280),
                  SizedBox(height: 16),
                  LoadingShimmer(height: 100),
                ]),
              ),
            );
          }
          if (state.status == OrderTrackingStatus.error &&
              state.order == null) {
            return SafeArea(child: ErrorState(message: state.errorMessage));
          }
          final order = state.order!;
          return Column(
            children: [
              _MapHero(eta: order.estimatedReadyTime),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  children: [
                    _Eta(eta: order.estimatedReadyTime),
                    const SizedBox(height: 14),
                    _ProgressBar(status: order.status),
                    const SizedBox(height: 18),
                    _StepsCard(status: order.status),
                    const SizedBox(height: 14),
                    _CourierCard(
                      onContact: () => _showContactDialog(context, order),
                    ),
                    if (order.status == OrderStatus.completed ||
                        order.status == OrderStatus.delivered) ...[
                      const SizedBox(height: 14),
                      ValueListenableBuilder<Set<String>>(
                        valueListenable: getIt<ValueNotifier<Set<String>>>(
                          instanceName: 'reviewedOrders',
                        ),
                        builder: (context, reviewed, _) {
                          if (reviewed.contains(order.id)) {
                            return const SizedBox.shrink();
                          }
                          return SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              onPressed: () => context
                                  .push(AppRoutes.leaveReview(order.id)),
                              child: const Text(
                                'Rate this order',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 30),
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

class _MapHero extends StatelessWidget {
  const _MapHero({required this.eta});
  final DateTime? eta;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _MapPainter()),
          ),
          // courier marker
          const Positioned(
            left: null,
            top: 90,
            right: 130,
            child: _Marker(emoji: '🛵', size: 36, white: true),
          ),
          // destination
          const Positioned(
            left: 50,
            top: 140,
            child: _Marker(emoji: '🏠', size: 32, white: false),
          ),
          // back chip
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
              child: Row(children: const [BackChip()]),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF1A1A1A);
    canvas.drawRect(Offset.zero & size, bg);
    final grid = Paint()..color = const Color(0x0AFFFFFF)..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final road = Paint()..color = const Color(0xFF2A2A2A);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.55, size.width, 8),
      road,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.6, 0, 8, size.height),
      road,
    );
    final path = Path()
      ..moveTo(70, size.height * 0.55 + 4)
      ..quadraticBezierTo(
          size.width * 0.5, size.height * 0.55 + 4, size.width * 0.6 + 4, size.height * 0.55 + 4)
      ..lineTo(size.width * 0.6 + 4, 110);
    final dashed = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    _drawDashed(canvas, path, dashed, 5, 5);
  }

  void _drawDashed(
      Canvas canvas, Path path, Paint paint, double on, double off) {
    final metrics = path.computeMetrics();
    for (final m in metrics) {
      var d = 0.0;
      while (d < m.length) {
        final next = (d + on).clamp(0, m.length).toDouble();
        canvas.drawPath(m.extractPath(d, next), paint);
        d = next + off;
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _Marker extends StatelessWidget {
  const _Marker({required this.emoji, required this.size, required this.white});
  final String emoji;
  final double size;
  final bool white;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: white ? Colors.white : AppColors.primary,
        border: white ? null : Border.all(color: Colors.white, width: 3),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}

class _Eta extends StatelessWidget {
  const _Eta({required this.eta});
  final DateTime? eta;

  @override
  Widget build(BuildContext context) {
    final label = eta != null
        ? '${DateFormat.jm().format(eta!.subtract(const Duration(minutes: 10)))} – ${DateFormat.jm().format(eta!)}'
        : '20–30 min';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Arriving in',
            style: TextStyle(fontSize: 13, color: AppColors.text3)),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.status});
  final OrderStatus status;
  @override
  Widget build(BuildContext context) {
    final filled = switch (status) {
      OrderStatus.newOrder => 1,
      OrderStatus.preparing => 2,
      OrderStatus.ready => 3,
      OrderStatus.completed || OrderStatus.delivered => 4,
      OrderStatus.cancelled => 0,
    };
    return Row(
      children: [
        for (var i = 1; i <= 4; i++) ...[
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i <= filled ? AppColors.primary : AppColors.surface2,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          if (i < 4) const SizedBox(width: 4),
        ],
      ],
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.status});
  final OrderStatus status;
  @override
  Widget build(BuildContext context) {
    final steps = [
      _Step(label: 'Order confirmed', time: '6:42 PM', done: true),
      _Step(
        label: 'Restaurant is preparing',
        time: '6:48 PM',
        done: status.index >= OrderStatus.preparing.index,
        current: status == OrderStatus.preparing,
      ),
      _Step(
        label: 'Courier on the way',
        time: 'Est. 7:05 PM',
        done: status.index >= OrderStatus.ready.index,
        current: status == OrderStatus.ready,
      ),
      _Step(
        label: 'Delivered',
        time: 'Est. 7:15 PM',
        done: status == OrderStatus.completed ||
            status == OrderStatus.delivered,
      ),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            _StepRow(step: steps[i]),
            if (i < steps.length - 1)
              const Divider(height: 1, color: AppColors.hairline),
          ],
        ],
      ),
    );
  }
}

class _Step {
  const _Step({
    required this.label,
    required this.time,
    required this.done,
    this.current = false,
  });
  final String label;
  final String time;
  final bool done;
  final bool current;
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step});
  final _Step step;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: step.done ? AppColors.primary : Colors.transparent,
              border: Border.all(
                color: step.done ? AppColors.primary : AppColors.text3,
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: step.done
                ? const Icon(Icons.check, color: Colors.white, size: 12)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          step.current ? FontWeight.w700 : FontWeight.w500,
                      color: step.done ? AppColors.text : AppColors.text3,
                    )),
                Text(step.time,
                    style:
                        const TextStyle(fontSize: 11, color: AppColors.text3)),
              ],
            ),
          ),
          if (step.current)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primarySoft,
                    blurRadius: 0,
                    spreadRadius: 6,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CourierCard extends StatelessWidget {
  const _CourierCard({required this.onContact});
  final VoidCallback onContact;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF6B7A8F),
                  Color(0xFF8B6F5A),
                  Color(0xFFD4A684),
                ],
                stops: [0.0, 0.6, 1.0],
              ),
            ),
            alignment: Alignment.center,
            child: const Text('🧑', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Marcus is on the way',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    )),
                Text('★ 4.9 · Bicycle · #M-2024',
                    style: TextStyle(fontSize: 11, color: AppColors.text3)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onContact,
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface2,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.chat_bubble_outline,
                  color: AppColors.text, size: 16),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onContact,
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.phone, color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}
