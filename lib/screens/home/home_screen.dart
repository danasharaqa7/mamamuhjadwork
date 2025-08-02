// lib/screens/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/cubits/children/children_cubit.dart';
import 'package:muhjaaa/cubits/content_library/content_library_cubit.dart';
import 'package:muhjaaa/cubits/content_library/content_library_state.dart';
// 1. ✅ IMPORT THE EXPERIENCE CUBIT AND THE SHEET WIDGET
import 'package:muhjaaa/cubits/experience/experience_cubit.dart';
import 'package:muhjaaa/screens/mothers_experiences/widgets/add_experience_sheet.dart';
// --- end of imports ---
import 'package:muhjaaa/cubits/home/home_cubit.dart';
import 'package:muhjaaa/cubits/home/home_state.dart';
import 'package:muhjaaa/cubits/main_screen/main_screen_cubit.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/models/user_model.dart';
import 'package:muhjaaa/repositories/home_repository.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/screens/content_library/widgets/article_list_item.dart';
import 'package:muhjaaa/screens/content_library/widgets/colored_card_grid_item.dart';
import 'package:muhjaaa/screens/content_library/widgets/video_list_item.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';
import 'package:muhjaaa/widgets/asset_display.dart';

class HomeScreenProvider extends StatefulWidget {
  const HomeScreenProvider({super.key});

  @override
  State<HomeScreenProvider> createState() => _HomeScreenProviderState();
}

class _HomeScreenProviderState extends State<HomeScreenProvider>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider(
      create: (context) => HomeCubit(
        homeRepository: context.read<HomeRepository>(),
        authCubit: context.read<AuthCubit>(),
        childrenCubit: context.read<ChildrenCubit>(),
      )..loadHomeData(),
      child: const _HomeScreenView(),
    );
  }
}

class _HomeScreenView extends StatelessWidget {
  const _HomeScreenView();

  // 2. ✅ CREATE A METHOD TO SHOW THE BOTTOM SHEET
  void _showAddExperienceSheet(BuildContext context) async {
    // This shows the sheet and waits for a result.
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        // We provide the existing ExperienceCubit instance to the sheet.
        value: context.read<ExperienceCubit>(),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: const AddExperienceSheet(),
        ),
      ),
    );

    // If the sheet returns 'true', it means a post was successfully submitted.
    if (result == true && context.mounted) {
      // We can then refresh the data to reflect the new post immediately.
      context.read<ExperienceCubit>().fetchApprovedPosts();
      context.read<ExperienceCubit>().fetchMyPosts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: AppColors.screenBackground,
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading || state is HomeInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRed),
            );
          }
          if (state is HomeFailure) {
            return Center(
              child: Text(state.message),
            );
          }
          if (state is HomeSuccess) {
            return RefreshIndicator(
              onRefresh: () async => context.read<HomeCubit>().loadHomeData(),
              child: ListView(
                padding: const EdgeInsets.only(top: 16.0, bottom: 32.0),
                children: [
                  // Pass the method to the header widget
                  _buildCustomHeader(context, state.user,
                      () => _showAddExperienceSheet(context)),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildWelcomeHeader(context, state),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildGrowthTrackerCard(context),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildTipOfTheDayCard(context, state.tipOfTheDay),
                  ),
                  const SizedBox(height: 32),
                  _buildContentSection(
                    context: context,
                    title: "فيديوهات",
                    items: state.homeVideos,
                    contentType: ContentType.videos,
                    itemHeight: 150,
                    itemWidth: 250,
                  ),
                  const SizedBox(height: 32),
                  _buildContentSection(
                    context: context,
                    title: "بطاقات",
                    items: state.homeCards,
                    contentType: ContentType.cards,
                    itemHeight: 220,
                    itemWidth: 160,
                  ),
                  const SizedBox(height: 32),
                  _buildArticleSection(
                    context: context,
                    title: "مقالات",
                    items: state.homeArticles,
                    contentType: ContentType.articles,
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildContentSection({
    required BuildContext context,
    required String title,
    required List<ContentItem> items,
    required ContentType contentType,
    required double itemHeight,
    required double itemWidth,
  }) {
    const int libraryTabIndex = 4;

    return Column(
      children: [
        _buildSectionHeader(
          title: title,
          onViewAll: () {
            context.read<ContentLibraryCubit>().loadContent(type: contentType);
            context.read<MainScreenCubit>().changeTab(libraryTabIndex);
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: itemHeight,
          child: items.isEmpty
              ? const Center(child: Text('لا يوجد محتوى حالياً'))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: items.length > 5 ? 5 : items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return SizedBox(
                      width: itemWidth,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12.0),
                        child: switch (item) {
                          VideoContent() => VideoListItem(video: item),
                          CardContent() => ColoredCardGridItem(card: item),
                          _ => const SizedBox(),
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildArticleSection({
    required BuildContext context,
    required String title,
    required List<ArticleContent> items,
    required ContentType contentType,
  }) {
    const int libraryTabIndex = 4;
    return Column(
      children: [
        _buildSectionHeader(
          title: title,
          onViewAll: () {
            context.read<ContentLibraryCubit>().loadContent(type: contentType);
            context.read<MainScreenCubit>().changeTab(libraryTabIndex);
          },
        ),
        const SizedBox(height: 12),
        items.isEmpty
            ? const Center(child: Text('لا يوجد محتوى حالياً'))
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length > 2 ? 2 : items.length,
                  itemBuilder: (context, index) {
                    return ArticleListItem(article: items[index]);
                  },
                ),
              ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onViewAll,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          TextButton(
            onPressed: onViewAll,
            child: const Text(
              'عرض الكل',
              style: TextStyle(
                color: AppColors.primaryRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 3. ✅ UPDATE THE HEADER TO ACCEPT AND USE THE 'onShareExperience' CALLBACK
  Widget _buildCustomHeader(
      BuildContext context, UserModel user, VoidCallback onShareExperience) {
    String getInitials(UserModel user) {
      final String firstName = user.firstName ?? '';
      final String username = user.username;
      if (firstName.isNotEmpty) {
        return firstName[0].toUpperCase();
      } else if (username.isNotEmpty) {
        return username[0].toUpperCase();
      }
      return 'M';
    }

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 8.0, left: 16, right: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Scaffold.of(context).openDrawer(),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primaryRed.withOpacity(0.1),
                    child: Text(
                      getInitials(user),
                      style: const TextStyle(
                        color: AppColors.primaryRed,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.chatList),
                  icon: SvgPicture.asset(
                    'assets/icons/chat-home.svg',
                    height: 22,
                    width: 22,
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/notifications'),
                  icon: SvgPicture.asset(
                    'assets/icons/notifications.svg',
                    height: 22,
                    width: 22,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              // Use the passed callback here
              onPressed: onShareExperience,
              icon: const Icon(Icons.add, size: 20),
              label: const Text('مشاركة تجربة'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context, HomeSuccess state) {
    final name = state.user.firstName ?? 'ماما';
    String childAgeInfo = '';
    if (state.activeChild != null && state.activeChild!.birthDate != null) {
      final days =
          DateTime.now().difference(state.activeChild!.birthDate!).inDays;
      final weeks = (days / 7).floor();
      childAgeInfo = 'عمر طفلك صار $days يوم | $weeks أسبوع';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '$name , أهلا ماما',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
        ),
        if (childAgeInfo.isNotEmpty)
          Text(
            childAgeInfo,
            textAlign: TextAlign.right,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.darkGreyText),
          ),
      ],
    );
  }

  Widget _buildGrowthTrackerCard(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            decoration: const BoxDecoration(color: AppColors.primaryRed),
            child: Column(
              children: [
                const Text(
                  'ادوات تتبع نمو الطفل',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.primaryRed,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'ابدأي الآن',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 16.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(context, 'assets/icons/weight.svg', '50 غرام'),
                _buildStatItem(context, 'assets/icons/height.svg', '40 سم'),
                _buildStatItem(context, 'assets/icons/date.svg', '5 مايو'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String iconAsset, String value) {
    return Column(
      children: [
        AssetDisplay(
          assetPath: iconAsset,
          height: 32,
          colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primaryRed,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Widget _buildTipOfTheDayCard(BuildContext context, CardContent tip) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'نصيحة اليوم من ماما مهجة',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tip.description ?? '',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              flex: 2,
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(12)),
                child: AssetDisplay(
                  assetPath: 'assets/images/AddBaby.png',
                  height: 120,
                  fit: BoxFit.fitHeight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
