import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/info_card_detail/info_card_detail_cubit.dart';
import 'package:muhjaaa/repositories/content_repository.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class InfoCardDetailScreen extends StatelessWidget {
  final String cardId;

  const InfoCardDetailScreen({super.key, required this.cardId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          InfoCardDetailCubit(context.read<ContentRepository>())
            ..fetchCardDetails(cardId),
      child: Scaffold(
        appBar: AppBar(title: const Text('تفاصيل البطاقة')),
        body: BlocBuilder<InfoCardDetailCubit, InfoCardDetailState>(
          builder: (context, state) {
            if (state is InfoCardDetailLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is InfoCardDetailFailure) {
              return Center(child: Text(state.message));
            }
            if (state is InfoCardDetailSuccess) {
              final card = state.card;
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12.0),
                        // ✨ الإصلاح: استخدام الصورة الصحيحة للتفاصيل
                        child: Image.network(
                          card.detailImageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            height: 200,
                            color: AppColors.lightGrey20,
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              color: AppColors.lightGrey,
                              size: 50,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        card.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
