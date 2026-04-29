import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart' as stripe;
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/data/models/customer_profile.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/widgets/error_pill.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../restaurant/presentation/bloc/cart_bloc.dart';
import '../bloc/checkout_bloc.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.restaurantId});
  final String restaurantId;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const ProfileLoadRequested());
    context.read<ProfileBloc>().add(const ProfileAddressesRequested());
  }

  Future<void> _placeOrder(CheckoutBloc checkoutBloc, CartState cart) async {
    final profile = context.read<ProfileBloc>().state.profile;
    final session = context.read<AuthBloc>().state.session;
    if (profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile not loaded')),
      );
      return;
    }
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cart is empty')),
      );
      return;
    }
    if (checkoutBloc.state.orderType == 'delivery' &&
        checkoutBloc.state.selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Pick a delivery address to continue')),
      );
      return;
    }

    checkoutBloc.add(CheckoutSubmitted(
      restaurantId: widget.restaurantId,
      lines: cart.lines,
      customerName: profile.fullName,
      customerPhone: profile.phone,
      customerEmail: session?.user.email ?? profile.email,
    ));
  }

  Future<bool> _confirmStripe(String clientSecret) async {
    if (!AppConfig.hasStripeKey) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stripe is not configured')),
      );
      return false;
    }
    setState(() => _processing = true);
    try {
      await stripe.Stripe.instance.initPaymentSheet(
        paymentSheetParameters: stripe.SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Savorar',
        ),
      );
      await stripe.Stripe.instance.presentPaymentSheet();
      return true;
    } on stripe.StripeException catch (e) {
      if (!mounted) return false;
      final reason = e.error.localizedMessage ?? e.error.code.name;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed: $reason')),
      );
      return false;
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: BlocConsumer<CheckoutBloc, CheckoutState>(
        listenWhen: (prev, curr) =>
            prev.status != CheckoutStatus.success &&
            curr.status == CheckoutStatus.success,
        listener: (listenerContext, state) async {
          final intent = state.intent;
          if (intent == null) return;
          final paid = await _confirmStripe(intent.clientSecret);
          if (!mounted || !paid) return;
          this.context.read<CartBloc>().add(const CartCleared());
          this.context.go(
                AppRoutes.orderTracking(
                    widget.restaurantId, intent.orderNumber),
              );
        },
        builder: (context, state) {
          return BlocBuilder<CartBloc, CartState>(
            builder: (context, cart) {
              if (cart.isEmpty) {
                return EmptyState(
                  title: 'Cart is empty',
                  icon: Icons.shopping_bag_outlined,
                  actionLabel: 'Browse menu',
                  onAction: () => context.pop(),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.xl2),
                children: [
                  ErrorPill(
                    message: state.status == CheckoutStatus.error
                        ? state.errorMessage
                        : null,
                  ),
                  Text('Order type', style: theme.textTheme.labelMedium),
                  const SizedBox(height: AppSpacing.sm),
                  _OrderTypeSelector(
                    value: state.orderType,
                    onChanged: (v) => context
                        .read<CheckoutBloc>()
                        .add(CheckoutOrderTypeChanged(v)),
                  ),
                  if (state.orderType == 'delivery') ...[
                    const SizedBox(height: AppSpacing.xl2),
                    Text('Delivery address',
                        style: theme.textTheme.labelMedium),
                    const SizedBox(height: AppSpacing.sm),
                    BlocBuilder<ProfileBloc, ProfileState>(
                      builder: (context, profileState) {
                        if (profileState.addresses.isEmpty) {
                          return _MissingAddress(
                            onAdd: () => context.push(AppRoutes.addresses),
                          );
                        }
                        return Column(
                          children: profileState.addresses
                              .map((address) => _AddressRadio(
                                    address: address,
                                    selected: state.selectedAddress?.id ==
                                        address.id,
                                    onTap: () => context
                                        .read<CheckoutBloc>()
                                        .add(CheckoutAddressSelected(address)),
                                  ))
                              .toList(),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl2),
                  Container(height: 1, color: AppColors.divider),
                  const SizedBox(height: AppSpacing.lg),
                  _TotalsRow(label: 'Subtotal', value: cart.subtotal),
                  Text(
                    'Delivery fee and taxes will be confirmed by your '
                    'restaurant.',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: AppColors.textHint),
                  ),
                  const SizedBox(height: AppSpacing.xl2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '\$${cart.subtotal.toStringAsFixed(2)}',
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Place order',
                          loading: state.status == CheckoutStatus.submitting ||
                              _processing,
                          onPressed: state.status ==
                                      CheckoutStatus.submitting ||
                                  _processing
                              ? null
                              : () => _placeOrder(
                                    context.read<CheckoutBloc>(),
                                    cart,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _OrderTypeSelector extends StatelessWidget {
  const _OrderTypeSelector({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget segment(String label, String key) {
      final selected = value == key;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(key),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.redVibrant
                  : AppColors.surfaceElevated,
              borderRadius: AppRadius.brPill,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected
                        ? AppColors.whitePure
                        : AppColors.textSecondary,
                  ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          segment('Pickup', 'pickup'),
          segment('Delivery', 'delivery'),
        ],
      ),
    );
  }
}

class _AddressRadio extends StatelessWidget {
  const _AddressRadio({
    required this.address,
    required this.selected,
    required this.onTap,
  });
  final SavedAddress address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: AppRadius.brLg,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: AppRadius.brLg,
          border: Border.all(
            color: selected ? AppColors.redVibrant : AppColors.outline,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected
                  ? AppColors.redVibrant
                  : AppColors.textHint,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(address.label, style: theme.textTheme.titleMedium),
                  Text(
                    address.oneLine,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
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

class _MissingAddress extends StatelessWidget {
  const _MissingAddress({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'No saved addresses yet.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(label: 'Add address', onPressed: onAdd),
        ],
      ),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text('\$${value.toStringAsFixed(2)}',
              style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
