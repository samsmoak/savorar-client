import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/back_arrow.dart';

/// Savorar "Offers & Aura" — design 16. Mock data; backend will expose
/// `/api/me/offers` and `/api/me/aura`.
class PromosPage extends StatelessWidget {
  const PromosPage({super.key});

  static const _offers = [
    _Offer(title: '\$5 off your next order', sub: 'Min order \$20 · Expires Apr 30', tag: 'NEW', emoji: '🎟️'),
    _Offer(title: 'Free delivery week', sub: 'On orders \$15+ · 5 days left', tag: null, emoji: '🛵'),
    _Offer(title: '25% off Briyani Bar', sub: 'Tap to apply automatically', tag: '25%', emoji: '🍛'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _Header(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  _AuraHero(),
                  const SizedBox(height: 22),
                  const _Label('PROMO CODE'),
                  const SizedBox(height: 8),
                  _PromoEntry(),
                  const SizedBox(height: 22),
                  const _Label('AVAILABLE OFFERS'),
                  const SizedBox(height: 10),
                  for (final o in _offers) _OfferRow(offer: o),
                  const SizedBox(height: 14),
                  const _Label('REFER A FRIEND'),
                  const SizedBox(height: 10),
                  _ReferCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 14),
      child: Row(
        children: const [
          BackArrow(),
          SizedBox(width: 4),
          Text('Offers & Aura',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              )),
        ],
      ),
    );
  }
}

class _AuraHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFFC63E35)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Text('★',
                style: TextStyle(
                    fontSize: 160,
                    color: Colors.white.withValues(alpha: 0.12))),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('AURA · GOLD MEMBER',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1,
                  )),
              const SizedBox(height: 4),
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '1,240 ',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    TextSpan(
                      text: 'pts',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              const Text('260 to your next free delivery',
                  style: TextStyle(fontSize: 12, color: Colors.white70)),
              const SizedBox(height: 12),
              Container(
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.82,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.text4,
        letterSpacing: 1,
      ),
    );
  }
}

class _PromoEntry extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const TextField(
              cursorColor: AppColors.primary,
              style: TextStyle(fontSize: 13, color: AppColors.text),
              decoration: InputDecoration(
                hintText: 'Enter promo code',
                hintStyle:
                    TextStyle(fontSize: 13, color: AppColors.text3),
                border: InputBorder.none,
                isCollapsed: true,
                filled: false,
                contentPadding: EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(const SnackBar(
                  duration: Duration(seconds: 1),
                  content: Text('No code entered'),
                ));
            },
            child: const Text('Apply',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                )),
          ),
        ),
      ],
    );
  }
}

class _Offer {
  const _Offer(
      {required this.title,
      required this.sub,
      required this.tag,
      required this.emoji});
  final String title, sub, emoji;
  final String? tag;
}

class _OfferRow extends StatelessWidget {
  const _OfferRow({required this.offer});
  final _Offer offer;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(offer.emoji,
                style: const TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(offer.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    )),
                Text(offer.sub,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.text3)),
              ],
            ),
          ),
          if (offer.tag != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(offer.tag!,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  )),
            ),
        ],
      ),
    );
  }
}

class _ReferCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Get \$10 for each friend',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              )),
          const SizedBox(height: 4),
          const Text(
            'They get \$10 off their first order. You get \$10 when they place it.',
            style: TextStyle(
                fontSize: 12, color: AppColors.text2, height: 1.4),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                side: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
              onPressed: () {},
              child: const Text(
                'Share invite',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
