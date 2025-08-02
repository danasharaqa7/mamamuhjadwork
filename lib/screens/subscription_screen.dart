import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:muhjaaa/cubits/subscription/subscription_cubit.dart';
import 'package:muhjaaa/repositories/subscription_repository.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/feature_list_item.dart';
import 'package:muhjaaa/widgets/plan_selection_card.dart';
import 'package:muhjaaa/widgets/terms_and_conditions_sheet.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ SOLUTION: Provide the SubscriptionCubit here, at the top of this screen's widget tree.
    return BlocProvider(
      create: (context) => SubscriptionCubit(
        // In a real app with dependency injection, you might get this from context.
        // For now, we create a new instance.
        subscriptionRepository: SubscriptionRepository(),
      )..fetchSubscriptionPlans(), // Fetch plans immediately after creation.
      child:
          const _SubscriptionView(), // The actual UI is now in a separate widget.
    );
  }
}

// Internal view that consumes the Cubit provided by SubscriptionScreen
class _SubscriptionView extends StatelessWidget {
  const _SubscriptionView();

  void _showTermsSheet(BuildContext context) {
    final cubit = context.read<SubscriptionCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return BlocProvider.value(
          value: cubit, // Pass the existing cubit instance to the sheet
          child: TermsAndConditionsSheet(
            onAgreed: () {
              const String mockPaymentToken = "mock_payment_token_12345";
              cubit.subscribeToSelectedPlan(mockPaymentToken);
            },
          ),
        );
      },
    );
  }

  void _handleMainSubscribeButtonPressed(
    BuildContext context,
    SubscriptionPlansLoaded state,
  ) {
    final cubit = context.read<SubscriptionCubit>();
    if (state.selectedPlanId == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              "الرجاء اختيار خطة اشتراك أولاً.",
              textAlign: TextAlign.right,
            ),
            backgroundColor: Colors.orange,
          ),
        );
      return;
    }
    if (!state.agreedToTerms) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              "الرجاء الموافقة على الشروط والأحكام.",
              textAlign: TextAlign.right,
            ),
            backgroundColor: Colors.orange,
          ),
        );
      return;
    }
    _showTermsSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: BlocConsumer<SubscriptionCubit, SubscriptionState>(
          listener: (context, state) {
            if (state is SubscriptionPlansLoaded &&
                state.error != null &&
                state.error!.isNotEmpty) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.error!, textAlign: TextAlign.right),
                    backgroundColor: AppColors.primaryRed,
                  ),
                );
            } else if (state is SubscriptionFailure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.message, textAlign: TextAlign.right),
                    backgroundColor: AppColors.primaryRed,
                  ),
                );
            } else if (state is SubscriptionSuccess) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text(
                      "تم الاشتراك بنجاح!",
                      textAlign: TextAlign.right,
                    ),
                    backgroundColor: AppColors.positiveGreen,
                  ),
                );
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            }
          },
          builder: (context, state) {
            if (state is SubscriptionInitial || state is SubscriptionLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryRed),
              );
            }

            if (state is SubscriptionFailure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primaryRed,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => context
                          .read<SubscriptionCubit>()
                          .fetchSubscriptionPlans(),
                      child: const Text("أعد المحاولة"),
                    ),
                  ],
                ),
              );
            }

            if (state is SubscriptionPlansLoaded) {
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 16.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              if (Navigator.canPop(context))
                                Navigator.pop(context);
                            },
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              color: AppColors.darkGreyText,
                              size: 22,
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                      SvgPicture.asset(
                        'assets/images/Muhja_logo.svg',
                        height: MediaQuery.of(context).size.height * 0.28,
                      ),
                      const SizedBox(width: 48), // Balance IconButton
                      const SizedBox(height: 25),
                      Text(
                        'خطة الإشتراك',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      // ... (Your FeatureListItem widgets)
                      const SizedBox(height: 32),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.plans.length,
                        itemBuilder: (context, index) {
                          final plan = state.plans[index];
                          return PlanSelectionCard(
                            title: plan.title,
                            pricePerPeriod: plan.pricePerPeriod,
                            totalPriceInfo: plan.totalPriceInfo,
                            discountInfo: plan.discountInfo,
                            isSelected: state.selectedPlanId == plan.id,
                            onTap: () => context
                                .read<SubscriptionCubit>()
                                .selectPlan(plan.id),
                          );
                        },
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 16),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: state.agreedToTerms,
                            onChanged: (bool? newValue) => context
                                .read<SubscriptionCubit>()
                                .toggleAgreeToTerms(newValue),
                            activeColor: AppColors.primaryRed,
                          ),
                          GestureDetector(
                            onTap: () => _showTermsSheet(context),
                            child: const Text(
                              'أوافق على الشروط والأحكام',
                              style: TextStyle(
                                color: AppColors.primaryRed,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.primaryRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: state.isSubscribing
                              ? null
                              : () => _handleMainSubscribeButtonPressed(
                                  context,
                                  state,
                                ),
                          child: state.isSubscribing
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : const Text('اشتركي مع ماما مهجة'),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            }
            return const Center(
              child: Text("حالة غير معروفة.", textAlign: TextAlign.right),
            );
          },
        ),
      ),
    );
  }
}
