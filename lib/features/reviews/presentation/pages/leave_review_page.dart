import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/au_chip.dart';
import '../../../auth/presentation/widgets/error_pill.dart';
import '../bloc/reviews_bloc.dart';

/// Savorar "Rate your order" — design 18.
class LeaveReviewPage extends StatefulWidget {
  const LeaveReviewPage({super.key, required this.orderId});
  final String orderId;

  @override
  State<LeaveReviewPage> createState() => _LeaveReviewPageState();
}

class _LeaveReviewPageState extends State<LeaveReviewPage> {
  int _rating = 4;
  final _comment = TextEditingController();
  final Set<String> _traits = {};
  bool? _courierThumb;
  String? _tip;

  static const _traitOpts = ['Tasty', 'Fresh', 'Hot', 'Big portion', 'Worth it'];
  static const _tipOpts = ['\$2', '\$3', '\$5', '\$7', 'Other'];

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    if (_rating < 1) return;
    context.read<ReviewsBloc>().add(
          ReviewSubmitted(
            orderId: widget.orderId,
            rating: _rating,
            comment: _comment.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocConsumer<ReviewsBloc, ReviewsState>(
          listenWhen: (a, b) =>
              a.status != ReviewsStatus.submitted &&
              b.status == ReviewsStatus.submitted,
          listener: (context, state) {
            final notifier = getIt<ValueNotifier<Set<String>>>(
                instanceName: 'reviewedOrders');
            notifier.value = {...notifier.value, widget.orderId};
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Thanks for the review!')),
            );
            if (Navigator.canPop(context)) context.pop();
          },
          builder: (context, state) {
            return Column(
              children: [
                _Header(
                  onSkip: () => context.pop(),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    children: [
                      ErrorPill(
                        message: state.status == ReviewsStatus.error
                            ? state.errorMessage
                            : null,
                      ),
                      _RestaurantCard(
                        rating: _rating,
                        traits: _traits,
                        traitOpts: _traitOpts,
                        comment: _comment,
                        onRating: (v) => setState(() => _rating = v),
                        onTrait: (t) => setState(() {
                          if (_traits.contains(t)) {
                            _traits.remove(t);
                          } else {
                            _traits.add(t);
                          }
                        }),
                      ),
                      const SizedBox(height: 12),
                      _CourierCard(
                        thumb: _courierThumb,
                        tip: _tip,
                        tipOpts: _tipOpts,
                        onThumb: (v) => setState(() => _courierThumb = v),
                        onTip: (t) => setState(() => _tip = t),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: state.status == ReviewsStatus.submitting
                          ? null
                          : _submit,
                      child: state.status == ReviewsStatus.submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Submit',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onSkip});
  final VoidCallback onSkip;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        children: [
          const Expanded(
            child: Text('Rate your order',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                )),
          ),
          GestureDetector(
            onTap: onSkip,
            child: const Text('Skip',
                style: TextStyle(fontSize: 13, color: AppColors.text3)),
          ),
        ],
      ),
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({
    required this.rating,
    required this.traits,
    required this.traitOpts,
    required this.comment,
    required this.onRating,
    required this.onTrait,
  });

  final int rating;
  final Set<String> traits;
  final List<String> traitOpts;
  final TextEditingController comment;
  final ValueChanged<int> onRating;
  final ValueChanged<String> onTrait;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const RadialGradient(
                    colors: [Color(0xFFC64A2A), Color(0xFF2A1810)],
                    stops: [0.0, 0.7],
                  ),
                ),
                alignment: Alignment.center,
                child: const Text('🍛',
                    style: TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('HOW WAS',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.text3,
                        letterSpacing: 1,
                      )),
                  Text('your order?',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                GestureDetector(
                  onTap: () => onRating(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      Icons.star_rounded,
                      size: 40,
                      color:
                          i <= rating ? AppColors.primary : AppColors.surface2,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final t in traitOpts)
                AuChip(
                  label: t,
                  selected: traits.contains(t),
                  onTap: () => onTrait(t),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.hairline),
            ),
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: comment,
              minLines: 2,
              maxLines: 4,
              cursorColor: AppColors.primary,
              style:
                  const TextStyle(fontSize: 13, color: AppColors.text),
              decoration: const InputDecoration(
                hintText: 'Add a comment (optional)',
                hintStyle:
                    TextStyle(fontSize: 13, color: AppColors.text3),
                border: InputBorder.none,
                isCollapsed: true,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CourierCard extends StatelessWidget {
  const _CourierCard({
    required this.thumb,
    required this.tip,
    required this.tipOpts,
    required this.onThumb,
    required this.onTip,
  });
  final bool? thumb;
  final String? tip;
  final List<String> tipOpts;
  final ValueChanged<bool> onThumb;
  final ValueChanged<String> onTip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                child: const Text('🧑',
                    style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('YOUR COURIER',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.text3,
                        letterSpacing: 1,
                      )),
                  Text('Marcus',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ThumbBtn(
                emoji: '👍',
                selected: thumb == true,
                onTap: () => onThumb(true),
              ),
              const SizedBox(width: 14),
              _ThumbBtn(
                emoji: '👎',
                selected: thumb == false,
                onTap: () => onThumb(false),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Add a tip',
              style: TextStyle(fontSize: 13, color: AppColors.text2)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < tipOpts.length; i++) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => onTip(tipOpts[i]),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: tip == tipOpts[i]
                            ? AppColors.primary
                            : AppColors.surface2,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        tipOpts[i],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                if (i < tipOpts.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ThumbBtn extends StatelessWidget {
  const _ThumbBtn(
      {required this.emoji,
      required this.selected,
      required this.onTap});
  final String emoji;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AppColors.primarySoft : Colors.transparent,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.surface2,
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: Text(emoji, style: const TextStyle(fontSize: 36)),
      ),
    );
  }
}
