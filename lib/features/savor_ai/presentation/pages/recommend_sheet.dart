import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_scaling.dart';
import '../../../../core/widgets/ai_badge.dart';
import '../../../../core/widgets/au_chip.dart';
import '../../../../core/widgets/match_pill.dart';
import '../../data/models/dish_match.dart';

/// A6 · Savor-AI Recommend Sheet (Implementation §3.6).
///
/// Modal page rendered as a top-cropped sheet over the AI chat: drag
/// handle, AIBadge title, taste-fingerprint chip wrap, sort row, and
/// a ranked dish list with #1 badges and a coral "✦ Why" line per row.
class RecommendSheet extends StatelessWidget {
  const RecommendSheet({
    super.key,
    required this.title,
    required this.fingerprint,
    required this.dishes,
  });

  final String title;
  final List<String> fingerprint;
  final List<DishMatch> dishes;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    final topInset = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.3),
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.only(top: topInset + scale.s(80)),
          child: GestureDetector(
            onTap: () {},
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(scale.s(18)),
                ),
                border: const Border(
                  top: BorderSide(color: AppColors.hairline),
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: scale.s(8)),
                  Container(
                    width: scale.s(38),
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF666666),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  _Header(scale: scale, title: title),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
                    child: _TasteFingerprintCard(
                      fingerprint: fingerprint,
                      scale: scale,
                    ),
                  ),
                  SizedBox(height: scale.s(10)),
                  _SortRow(scale: scale),
                  Expanded(
                    child: ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        scale.s(16),
                        scale.s(8),
                        scale.s(16),
                        scale.s(20),
                      ),
                      itemCount: dishes.length + 1,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: scale.s(10)),
                      itemBuilder: (_, i) {
                        if (i == dishes.length) {
                          return _RefineCard(scale: scale);
                        }
                        return _DishRow(
                          rank: i + 1,
                          dish: dishes[i],
                          scale: scale,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.scale, required this.title});
  final Scaling scale;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        scale.s(16),
        scale.s(14),
        scale.s(8),
        scale.s(12),
      ),
      child: Row(
        children: [
          AIBadge(size: scale.s(28)),
          SizedBox(width: scale.s(10)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: scale.fs(17),
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  'Ranked by your taste profile',
                  style: TextStyle(
                    fontSize: scale.fs(11),
                    color: AppColors.text3,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Padding(
              padding: EdgeInsets.all(scale.s(8)),
              child: Icon(Icons.close, size: scale.s(22), color: AppColors.text2),
            ),
          ),
        ],
      ),
    );
  }
}

class _TasteFingerprintCard extends StatelessWidget {
  const _TasteFingerprintCard({
    required this.fingerprint,
    required this.scale,
  });
  final List<String> fingerprint;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(scale.s(12)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(scale.s(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR CRAVING',
            style: TextStyle(
              fontSize: scale.fs(11),
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: AppColors.text4,
            ),
          ),
          SizedBox(height: scale.s(8)),
          Wrap(
            spacing: scale.s(6),
            runSpacing: scale.s(6),
            children: [
              for (final f in fingerprint) _SoftChip(label: f, scale: scale),
              _SoftChip(label: '+ Refine', scale: scale, outlined: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _SoftChip extends StatelessWidget {
  const _SoftChip({
    required this.label,
    required this.scale,
    this.outlined = false,
  });
  final String label;
  final Scaling scale;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: scale.s(28),
      padding: EdgeInsets.symmetric(horizontal: scale.s(10)),
      decoration: BoxDecoration(
        color: outlined ? AppColors.surface2 : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontSize: scale.fs(11),
          fontWeight: FontWeight.w700,
          color: outlined ? AppColors.text2 : AppColors.primary,
        ),
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  const _SortRow({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      child: Row(
        children: [
          Text(
            'Sort by',
            style: TextStyle(
              fontSize: scale.fs(11),
              color: AppColors.text3,
            ),
          ),
          SizedBox(width: scale.s(10)),
          AuChip(label: 'Match', selected: true),
          SizedBox(width: scale.s(8)),
          AuChip(label: 'Price'),
          SizedBox(width: scale.s(8)),
          AuChip(label: 'Distance'),
        ],
      ),
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.rank,
    required this.dish,
    required this.scale,
  });
  final int rank;
  final DishMatch dish;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.savorAiDish(dish.id)),
      child: Container(
        padding: EdgeInsets.all(scale.s(12)),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(scale.s(14)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: scale.s(84),
                  height: scale.s(84),
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(scale.s(10)),
                  ),
                  alignment: Alignment.center,
                  child: Text(dish.emoji, style: TextStyle(fontSize: scale.fs(42))),
                ),
                Positioned(
                  left: 4,
                  top: 4,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: scale.s(7),
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: Text(
                      '#$rank',
                      style: TextStyle(
                        fontSize: scale.fs(10),
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: scale.s(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          dish.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: scale.fs(15),
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      SizedBox(width: scale.s(8)),
                      MatchPill(pct: dish.matchPct),
                    ],
                  ),
                  SizedBox(height: scale.s(2)),
                  Text(
                    '${dish.restaurantName} · \$${dish.priceDollars.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: scale.fs(11),
                      color: AppColors.text3,
                    ),
                  ),
                  SizedBox(height: scale.s(6)),
                  if (dish.description.isNotEmpty)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.auto_awesome,
                            size: scale.s(12), color: AppColors.primary),
                        SizedBox(width: scale.s(6)),
                        Expanded(
                          child: Text(
                            dish.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: scale.fs(12),
                              color: AppColors.text2,
                              height: 1.3,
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
    );
  }
}

class _RefineCard extends StatelessWidget {
  const _RefineCard({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: scale.s(14),
          vertical: scale.s(14),
        ),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(scale.s(14)),
          border: Border.all(
            color: AppColors.primary,
            width: 1.2,
            style: BorderStyle.solid,
          ),
        ),
        child: Center(
          child: Text(
            'Not quite right? Tell the AI to refine →',
            style: TextStyle(
              fontSize: scale.fs(13),
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
