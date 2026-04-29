import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/back_arrow.dart';

/// Savorar "Group order" — design 14. Backend will replace mock state.
class GroupOrderPage extends StatelessWidget {
  const GroupOrderPage({super.key, required this.restaurantId});
  final String restaurantId;

  static const _participants = [
    _Participant(name: 'You', subtotal: '\$15.00', initial: 'S', host: true),
    _Participant(name: 'Aisha', subtotal: '\$11.00', initial: 'A'),
    _Participant(
        name: 'Daniel', subtotal: 'Browsing…', initial: 'D', browsing: true),
    _Participant(name: 'Priya', subtotal: '\$8.50', initial: 'P'),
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
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _ShareCard(),
                  const SizedBox(height: 22),
                  const Text(
                    'Participants (4)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final p in _participants) _ParticipantRow(p: p),
                  const SizedBox(height: 18),
                  _GroupTotal(),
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
                  onPressed: () {},
                  child: const Text(
                    'Lock & checkout',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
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
          Expanded(
            child: Text('Group order',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                )),
          ),
          Text('Share link',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              )),
        ],
      ),
    );
  }
}

class _ShareCard extends StatelessWidget {
  static const _link = 'savorar.app/g/3FQ2';
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        border: Border.all(color: AppColors.primary),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("You're hosting · Briyani Bar",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              )),
          const SizedBox(height: 6),
          const Text(
            "Share the link. Friends pick their items. You review and place the order when everyone's ready.",
            style: TextStyle(
                fontSize: 13, color: AppColors.text2, height: 1.4),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.primary,
                        style: BorderStyle.solid),
                  ),
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    _link,
                    style: TextStyle(fontSize: 12, color: AppColors.text2),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Clipboard.setData(const ClipboardData(text: _link));
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(const SnackBar(
                        duration: Duration(seconds: 1),
                        content: Text('Link copied'),
                      ));
                  },
                  child: const Text('Copy',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      )),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Participant {
  const _Participant({
    required this.name,
    required this.subtotal,
    required this.initial,
    this.host = false,
    this.browsing = false,
  });
  final String name;
  final String subtotal;
  final String initial;
  final bool host;
  final bool browsing;
}

class _ParticipantRow extends StatelessWidget {
  const _ParticipantRow({required this.p});
  final _Participant p;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
            alignment: Alignment.center,
            child: Text(p.initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                )),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(p.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        )),
                    if (p.host) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('HOST',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            )),
                      ),
                    ],
                  ],
                ),
                Text(
                  p.subtotal,
                  style: TextStyle(
                    fontSize: 11,
                    fontStyle:
                        p.browsing ? FontStyle.italic : FontStyle.normal,
                    color:
                        p.browsing ? AppColors.primary : AppColors.text3,
                  ),
                ),
              ],
            ),
          ),
          if (!p.browsing)
            const Text('View →',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.text3,
                  fontWeight: FontWeight.w600,
                )),
        ],
      ),
    );
  }
}

class _GroupTotal extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: const [
              Expanded(
                child: Text('Group total so far',
                    style: TextStyle(fontSize: 14, color: AppColors.text2)),
              ),
              Text('\$34.50',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: const [
              Expanded(
                child: Text('Min for free delivery: \$40',
                    style:
                        TextStyle(fontSize: 11, color: AppColors.text3)),
              ),
              Text('\$5.50 to go',
                  style: TextStyle(fontSize: 11, color: AppColors.text3)),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.86,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
