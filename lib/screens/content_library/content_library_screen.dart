// lib/screens/content_library/content_library_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/content_library/content_library_cubit.dart';
import 'package:muhjaaa/cubits/content_library/content_library_state.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/screens/content_library/widgets/article_list_item.dart';
import 'package:muhjaaa/screens/content_library/widgets/colored_card_grid_item.dart';
import 'package:muhjaaa/screens/content_library/widgets/video_list_item.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';
import 'package:muhjaaa/widgets/card_detail_sheet.dart';
import 'package:muhjaaa/widgets/search_field.dart';

class ContentLibraryScreen extends StatefulWidget {
  final ContentType initialContentType;

  const ContentLibraryScreen({
    super.key,
    this.initialContentType = ContentType.cards,
  });

  @override
  State<ContentLibraryScreen> createState() => _ContentLibraryScreenState();
}

class _ContentLibraryScreenState extends State<ContentLibraryScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Load initial content when the widget is first created
    context
        .read<ContentLibraryCubit>()
        .loadContent(type: widget.initialContentType);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocListener<ContentLibraryCubit, ContentLibraryState>(
      listener: (context, state) {
        if (state is ShowCardDetailSheet) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => CardDetailSheet(card: state.cardDetails),
          ).then((_) {
            context.read<ContentLibraryCubit>().loadContent(
                  type: state.selectedTab,
                );
          });
        }
      },
      child: Scaffold(
        drawer: const AppDrawer(),
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          title: const Text('مكتبة الأنشطة التفاعلية'),
          centerTitle: true,
          leading: Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu, color: AppColors.primaryRed),
                onPressed: () => Scaffold.of(context).openDrawer(),
              );
            },
          ),
        ),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: SearchField(),
            ),
            _buildFilterTabs(),
            const SizedBox(height: 24),
            Expanded(child: _buildContentBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: BlocBuilder<ContentLibraryCubit, ContentLibraryState>(
        builder: (context, state) {
          ContentType selectedTab = widget.initialContentType;
          if (state is ContentLibraryLoaded) {
            selectedTab = state.selectedTab;
          }

          return Row(
            children: [
              Expanded(
                child: _buildTab(
                  context,
                  'مقالات',
                  ContentType.articles,
                  selectedTab,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTab(
                  context,
                  'بطاقات',
                  ContentType.cards,
                  selectedTab,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTab(
                  context,
                  'فيديوهات',
                  ContentType.videos,
                  selectedTab,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTab(
    BuildContext context,
    String label,
    ContentType tabType,
    ContentType selectedTab,
  ) {
    final bool isSelected = tabType == selectedTab;
    return ElevatedButton(
      onPressed: () =>
          context.read<ContentLibraryCubit>().loadContent(type: tabType),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isSelected ? AppColors.primaryRed : AppColors.unselectedChipBg,
        foregroundColor: isSelected ? AppColors.white : AppColors.darkGreyText,
        shape: const StadiumBorder(),
        elevation: isSelected ? 2 : 0,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildContentBody() {
    return BlocBuilder<ContentLibraryCubit, ContentLibraryState>(
      builder: (context, state) {
        if (state is ContentLibraryLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ContentLibraryFailure) {
          return Center(child: Text(state.message));
        }
        if (state is ContentLibraryLoaded) {
          final bool showBanner = state.selectedTab == ContentType.articles ||
              state.selectedTab == ContentType.cards;

          return RefreshIndicator(
            onRefresh: () => context
                .read<ContentLibraryCubit>()
                .loadContent(type: state.selectedTab),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  if (showBanner)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/cover_image.png',
                          fit: BoxFit.contain,
                          errorBuilder: (c, e, s) => Container(
                            height: 150,
                            color: AppColors.lightPink,
                            child: const Center(
                              child: Text('Promotional Banner Area'),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (showBanner) const SizedBox(height: 24),
                  _buildTabContent(state),
                ],
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildTabContent(ContentLibraryLoaded state) {
    if (state.items.isEmpty) {
      return SizedBox(
          height: MediaQuery.of(context).size.height * 0.5,
          child:
              const Center(child: Text("لا يوجد محتوى في هذا القسم حالياً.")));
    }
    switch (state.selectedTab) {
      case ContentType.videos:
        final items = state.items.cast<VideoContent>();
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.75,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return VideoListItem(video: items[index]);
          },
        );

      case ContentType.cards:
        final items = state.items.cast<CardContent>();
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.75,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) =>
              ColoredCardGridItem(card: items[index]),
        );

      case ContentType.articles:
        final items = state.items.cast<ArticleContent>();
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          itemCount: items.length,
          itemBuilder: (context, index) =>
              ArticleListItem(article: items[index]),
        );
    }
  }
}
