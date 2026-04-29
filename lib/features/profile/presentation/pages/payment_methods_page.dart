import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart' as stripe;

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../data/models/payment_method.dart';
import '../../data/repositories/payment_methods_repository.dart';
import '../bloc/payment_methods_bloc.dart';

class PaymentMethodsPage extends StatefulWidget {
  const PaymentMethodsPage({super.key});

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  bool _adding = false;
  bool _connectingPlatformPay = false;

  @override
  void initState() {
    super.initState();
    context.read<PaymentMethodsBloc>().add(const PaymentMethodsLoadRequested());
  }

  Future<void> _addCard() async {
    if (!AppConfig.hasStripeKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stripe is not configured')),
      );
      return;
    }
    setState(() => _adding = true);
    final repo = context.read<PaymentMethodsRepository>();
    try {
      final clientSecret = await repo.createSetupIntent();
      await stripe.Stripe.instance.initPaymentSheet(
        paymentSheetParameters: stripe.SetupPaymentSheetParameters(
          setupIntentClientSecret: clientSecret,
          merchantDisplayName: 'Savorar',
        ),
      );
      await stripe.Stripe.instance.presentPaymentSheet();
      if (!mounted) return;
      context.read<PaymentMethodsBloc>().add(const PaymentMethodsLoadRequested());
    } on stripe.StripeException catch (e) {
      if (!mounted) return;
      final reason = e.error.localizedMessage ?? e.error.code.name;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add card: $reason')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _connectPlatformPay() async {
    if (!AppConfig.hasStripeKey) return;
    setState(() => _connectingPlatformPay = true);
    final repo = context.read<PaymentMethodsRepository>();
    try {
      final clientSecret = await repo.createSetupIntent();
      final confirmParams = Platform.isIOS
          ? stripe.PlatformPayConfirmParams.applePay(
              applePay: stripe.ApplePayParams(
                merchantCountryCode: 'US',
                currencyCode: 'USD',
                cartItems: [
                  stripe.ApplePayCartSummaryItem.immediate(
                    label: 'Savorar',
                    amount: '0.00',
                  ),
                ],
              ),
            )
          : stripe.PlatformPayConfirmParams.googlePay(
              googlePay: stripe.GooglePayParams(
                testEnv: !kReleaseMode,
                merchantCountryCode: 'US',
                currencyCode: 'USD',
              ),
            );
      await stripe.Stripe.instance.confirmPlatformPaySetupIntent(
        clientSecret: clientSecret,
        confirmParams: confirmParams,
      );
      if (!mounted) return;
      context.read<PaymentMethodsBloc>().add(const PaymentMethodsLoadRequested());
    } on stripe.StripeException catch (e) {
      if (!mounted) return;
      final reason = e.error.localizedMessage ?? e.error.code.name;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not connect: $reason')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _connectingPlatformPay = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocBuilder<PaymentMethodsBloc, PaymentMethodsState>(
          builder: (context, state) {
            return Column(
              children: [
                _Header(),
                Expanded(
                  child: _body(context, state),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, PaymentMethodsState state) {
    if (state.status == PaymentMethodsStatus.loading && state.methods.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          LoadingShimmer(height: 64),
          SizedBox(height: 12),
          LoadingShimmer(height: 64),
        ]),
      );
    }
    if (state.status == PaymentMethodsStatus.error && state.methods.isEmpty) {
      return ErrorState(
        message: state.errorMessage,
        onRetry: () => context
            .read<PaymentMethodsBloc>()
            .add(const PaymentMethodsLoadRequested()),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const _SectionLabel('SAVED CARDS'),
        const SizedBox(height: 10),
        if (state.methods.isEmpty)
          const _EmptyHint()
        else
          for (var i = 0; i < state.methods.length; i++) ...[
            _CardTile(
              method: state.methods[i],
              isDefault: i == 0,
              onDelete: () => context.read<PaymentMethodsBloc>().add(
                    PaymentMethodsDetachRequested(state.methods[i].id),
                  ),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 8),
        const _SectionLabel('OTHER WAYS TO PAY'),
        const SizedBox(height: 10),
        if (Platform.isIOS)
          _OtherRow(
            label: 'Apple Pay',
            icon: '',
            connecting: _connectingPlatformPay,
            onConnect: _connectingPlatformPay ? null : _connectPlatformPay,
          )
        else if (Platform.isAndroid)
          _OtherRow(
            label: 'Google Pay',
            icon: 'G',
            connecting: _connectingPlatformPay,
            onConnect: _connectingPlatformPay ? null : _connectPlatformPay,
          ),
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              side: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
                style: BorderStyle.solid,
              ),
            ),
            onPressed: _adding ? null : _addCard,
            child: _adding
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  )
                : const Text(
                    '＋ Add new card',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
          ),
        ),
      ],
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
          Text('Payment methods',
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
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

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'No saved cards yet. Add one to skip card entry at checkout.',
        style: TextStyle(fontSize: 13, color: AppColors.text3),
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({
    required this.method,
    required this.isDefault,
    required this.onDelete,
  });
  final PaymentMethodInfo method;
  final bool isDefault;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final brand = method.brand.toLowerCase();
    final isVisa = brand.contains('visa');
    final isMc = brand.contains('master');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 34,
            decoration: BoxDecoration(
              color: isVisa
                  ? const Color(0xFF1A1F71)
                  : isMc
                      ? const Color(0xFFEB001B)
                      : AppColors.surface2,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              isVisa ? 'VISA' : (isMc ? 'MC' : '••'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•••• ${method.last4}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    )),
                Text('Expires ${method.expFormatted}',
                    style: const TextStyle(fontSize: 11, color: AppColors.text3)),
              ],
            ),
          ),
          if (isDefault)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('DEFAULT',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  )),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppColors.text3, size: 18),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _OtherRow extends StatelessWidget {
  const _OtherRow({
    required this.label,
    required this.icon,
    required this.connecting,
    this.onConnect,
  });
  final String label;
  final String icon;
  final bool connecting;
  final VoidCallback? onConnect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: icon.isEmpty
                ? const Icon(Icons.apple, color: Colors.white, size: 20)
                : Text(icon,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    )),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                )),
          ),
          if (connecting)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            GestureDetector(
              onTap: onConnect,
              child: Text(
                'Connect',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: onConnect != null
                      ? AppColors.primary
                      : AppColors.text3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
