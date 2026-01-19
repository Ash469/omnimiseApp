import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/organization_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import 'create_page_options_screen.dart';
import 'organization_profile_screen.dart';
import 'my_portfolio_screen.dart';
import 'search_screen.dart';
import 'verification_screen.dart';
import 'profile_screen.dart';
import '../widgets/custom_app_bar.dart';

class OrganizationScreen extends ConsumerStatefulWidget {
  const OrganizationScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OrganizationScreen> createState() => _OrganizationScreenState();
}

class _OrganizationScreenState extends ConsumerState<OrganizationScreen> {
  final int _currentIndex = 4;

  @override
  Widget build(BuildContext context) {
    final myOrgsAsync = ref.watch(myOrganizationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar:
          const CustomAppBar(title: 'My Organizations', showBackButton: false),
      body: myOrgsAsync.when(
        data: (orgs) {
          if (orgs.isEmpty) {
            return _EmptyState();
          }
          return RefreshIndicator(
            onRefresh: () async => ref.refresh(myOrganizationsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orgs.length,
              itemBuilder: (context, index) {
                final org = orgs[index];
                return _OrgListTile(org: org);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreatePageOptionsScreen()),
          );
        },
        backgroundColor: AppColors.primary,
        label: const Text('Create'),
        icon: const Icon(Icons.add),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex) return;
          switch (index) {
            case 0:
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const MyPortfolioScreen()));
              break;
            case 1:
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()));
              break;
            case 2:
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const VerificationScreen()));
              break;
            case 3:
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()));
              break;
            case 4:
              break;
          }
        },
      ),
    );
  }
}

class _OrgListTile extends StatelessWidget {
  final dynamic org; // Expecting OrganizationModel
  const _OrgListTile({required this.org});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: org.logo != null && org.logo.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(org.logo, fit: BoxFit.cover),
                )
              : const Icon(Icons.business, color: AppColors.primary),
        ),
        title: Text(org.name, style: AppTextStyles.h3),
        subtitle: Text('@${org.slug}',
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.iconGray),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrganizationProfileScreen(orgId: org.id),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.layers_clear_outlined,
              size: 80, color: AppColors.iconGray.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text('No Organizations Yet', style: AppTextStyles.h2),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Create your first organization page to start managing your professional presence.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CreatePageOptionsScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Create a Page', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }
}
