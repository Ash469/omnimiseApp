import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/organization_model.dart';
import '../../models/verification_request_model.dart';
import '../../providers/organization_provider.dart';
import '../../providers/verification_provider.dart';
import '../../utils/colors.dart';
import '../../utils/input_formatters.dart';
import '../../utils/text_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/common/custom_bottom_nav_bar.dart';
import '../portfolio/my_portfolio_screen.dart';
import '../network/search_screen.dart';
import '../verification/verification_screen.dart';
import '../verification/verification_detail_screen.dart';
import 'public_org_profile_screen.dart';
import '../../services/organization_service.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/organization/add_member_dialog.dart';
import '../../widgets/posts/add_post_dialog.dart';
import '../../models/post_model.dart';
import '../../providers/posts_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/post_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrganizationProfileScreen extends ConsumerStatefulWidget {
  final String? orgId;
  const OrganizationProfileScreen({this.orgId});

  @override
  ConsumerState<OrganizationProfileScreen> createState() =>
      _OrganizationProfileScreenState();
}

class _OrganizationProfileScreenState
    extends ConsumerState<OrganizationProfileScreen> {
  final int _currentIndex = 4;

  @override
  Widget build(BuildContext context) {
    if (widget.orgId != null) {
      final orgAsync = ref.watch(organizationByIdProvider(widget.orgId!));
      return orgAsync.when(
        data: (org) => _buildProfile(org),
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (err, stack) =>
            Scaffold(body: Center(child: Text('Error: $err'))),
      );
    }

    return const Scaffold(body: Center(child: Text('Organization not found')));
  }

  Widget _buildProfile(OrganizationModel org) {
    final role = ref.watch(userRoleInOrgProvider(org.id));
    final isAdmin = role == 'admin' || role == 'super_admin';
    final tabCount = isAdmin ? 4 : 3;

    return DefaultTabController(
      key: ValueKey('org_tabs_${org.id}_$tabCount'),
      length: tabCount,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppBar(
          title: org.name,
          showBackButton: true,
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildDashboardHeader(org, role),
              Container(
                color: AppColors.darkBackground,
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                  labelColor: AppColors.textPrimary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.accent,
                  indicatorWeight: 3,
                  labelStyle: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: [
                    const Tab(text: 'POSTS'),
                    const Tab(text: 'MEMBERS'),
                    const Tab(text: 'VERIFICATIONS'),
                    if (isAdmin) const Tab(text: 'SETTINGS'),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildPostsTab(org),
                    _buildMembersTab(org.id),
                    _buildVerificationsTab(org.id),
                    if (isAdmin) _buildSettingsTab(org),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == _currentIndex) return;
            switch (index) {
              case 0:
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const MyPortfolioScreen()));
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
                Navigator.popUntil(context, (route) => route.isFirst);
                break;
              case 4:
                break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildDashboardHeader(OrganizationModel org, String? role) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      color: AppColors.background,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.divider.withOpacity(0.5)),
            ),
            child: org.logo != null && org.logo!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: org.logo!,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => const Icon(
                        Icons.business,
                        color: AppColors.textPrimary,
                        size: 28,
                      ),
                      placeholder: (context, url) =>
                          Container(color: Colors.white10),
                    ),
                  )
                : const Icon(Icons.business,
                    color: AppColors.textPrimary, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  org.name,
                  style: AppTextStyles.h2.copyWith(fontSize: 22),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '@${org.slug}',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    (role ?? 'MEMBER').replaceAll('_', ' ').toUpperCase(),
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PublicOrgProfileScreen(orgId: org.id),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkBackground,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              side: const BorderSide(color: AppColors.divider),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Row(
              children: [
                Text('Public View',
                    style: TextStyle(color: AppColors.textPrimary)),
                SizedBox(width: 4),
                Icon(Icons.open_in_new, size: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsTab(OrganizationModel org) {
    final role = ref.watch(userRoleInOrgProvider(org.id));
    final isAdmin = role == 'admin' || role == 'super_admin';
    final postsAsync = ref.watch(orgPostsProvider(org.slug));

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(orgPostsProvider(org.slug));
            ref.invalidate(organizationByIdProvider(org.id));
            ref.invalidate(organizationMembersProvider(org.id));
            await ref.read(orgPostsProvider(org.slug).future);
          },
          child: postsAsync.when(
            data: (posts) {
              if (posts.isEmpty) {
                return ListView(
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                    Center(
                      child: Column(
                        children: [
                          Icon(Icons.post_add,
                              size: 64,
                              color: AppColors.iconGray.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text('No posts yet', style: AppTextStyles.h3),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(0, 12, 0, 80),
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return _PostCard(org: org, post: post, isAdmin: isAdmin);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          ),
        ),
        if (isAdmin)
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              onPressed: () async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) => AddPostDialog(orgId: org.id),
                );
                if (result == true) {
                  ref.invalidate(orgPostsProvider(org.id));
                }
              },
              backgroundColor: AppColors.accent,
              child: const Icon(Icons.add, color: Colors.black),
            ),
          ),
      ],
    );
  }

  Widget _buildMembersTab(String orgId) {
    final membersAsync = ref.watch(organizationMembersProvider(orgId));
    final currentUserRole = ref.watch(userRoleInOrgProvider(orgId));
    final currentUser = ref.watch(currentUserProvider);

    return membersAsync.when(
      data: (members) {
        final superAdmins =
            members.where((m) => m.role == 'super_admin').toList();
        final admins = members.where((m) => m.role == 'admin').toList();
        final verifiers = members.where((m) => m.role == 'verifier').toList();

        final allAdmins = [...superAdmins, ...admins];

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (allAdmins.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Administrators', style: AppTextStyles.h3),
                  if (currentUserRole == 'super_admin' ||
                      currentUserRole == 'admin')
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        'Manage',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: allAdmins.length,
                  itemBuilder: (context, index) {
                    final member = allAdmins[index];
                    final user = member.user;
                    if (user == null) return const SizedBox.shrink();

                    return Stack(
                      children: [
                        Container(
                          width: 90,
                          margin: const EdgeInsets.only(right: 12),
                          child: Column(
                            children: [
                              _CircularAvatar(
                                imageUrl: user.avatarUrl,
                                borderColor: member.role == 'super_admin'
                                    ? AppColors.textPrimary
                                    : Colors.transparent,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                user.name,
                                style: AppTextStyles.caption
                                    .copyWith(fontWeight: FontWeight.w600),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                member.role == 'super_admin'
                                    ? 'Super Admin'
                                    : 'Admin',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 9,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (currentUserRole == 'super_admin' &&
                            (member.role == 'admin' ||
                                member.role == 'super_admin') &&
                            member.userId != currentUser?.id)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () => _showRemoveAdminDialog(
                                context,
                                member.id,
                                orgId,
                                user.name,
                                () => ref.invalidate(
                                    organizationMembersProvider(orgId)),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.8),
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(2),
                                child: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Verifiers', style: AppTextStyles.h3),
                if (currentUserRole == 'super_admin' ||
                    currentUserRole == 'admin')
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline,
                        color: AppColors.textPrimary),
                    onPressed: () async {
                      final result = await showDialog<bool>(
                        context: context,
                        builder: (context) => AddMemberDialog(orgId: orgId),
                      );
                      if (result == true) {
                        ref.invalidate(organizationMembersProvider(orgId));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Member added successfully')),
                        );
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (verifiers.isEmpty)
              const _EmptyStatePlaceholder(
                icon: Icons.verified_user_outlined,
                text: 'No verifiers added yet',
              )
            else
              ...verifiers.map((member) {
                final user = member.user;
                if (user == null) return const SizedBox.shrink();
                return _VerifierTile(
                  user: user,
                  role: member.role,
                  memberId: member.id,
                  orgId: orgId,
                  currentUserRole: currentUserRole,
                  onRemoved: () =>
                      ref.invalidate(organizationMembersProvider(orgId)),
                );
              }),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Future<void> _showRemoveAdminDialog(
    BuildContext context,
    String memberId,
    String orgId,
    String userName,
    VoidCallback onRemoved,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Admin'),
        content: Text('Are you sure you want to remove $userName from admins?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await OrganizationService().removeMember(orgId, memberId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Admin removed successfully')),
          );
          onRemoved();
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error removing admin: $e')),
          );
        }
      }
    }
  }

  Widget _buildVerificationsTab(String orgId) {
    final requestsAsync = ref.watch(orgVerificationRequestsProvider(orgId));

    return requestsAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(
            child: _EmptyStatePlaceholder(
              icon: Icons.fact_check_outlined,
              text: 'No verification requests pending',
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            return _OrgVerificationCard(
              request: request,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VerificationDetailScreen(
                      request: request,
                      isOrgView: true,
                    ),
                  ),
                );
                ref.invalidate(orgVerificationRequestsProvider(orgId));
              },
              onApprove: () async {
                await ref
                    .read(verificationProvider.notifier)
                    .approveRequest(request.id);
                ref.invalidate(orgVerificationRequestsProvider(orgId));
              },
              onDeny: () async {
                await ref
                    .read(verificationProvider.notifier)
                    .denyRequest(request.id);
                ref.invalidate(orgVerificationRequestsProvider(orgId));
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildSettingsTab(OrganizationModel org) {
    return _SettingsTabContent(org: org);
  }
}

class _SettingsTabContent extends ConsumerStatefulWidget {
  final OrganizationModel org;
  const _SettingsTabContent({required this.org});

  @override
  ConsumerState<_SettingsTabContent> createState() =>
      _SettingsTabContentState();
}

class _SettingsTabContentState extends ConsumerState<_SettingsTabContent> {
  late TextEditingController _nameController;
  late TextEditingController _slugController;
  late TextEditingController _websiteController;
  late TextEditingController _taglineController;
  late TextEditingController _descriptionController;
  late TextEditingController _locationController;

  File? _pickedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  String? _nameError;
  String? _slugError;
  String? _websiteError;
  String? _taglineError;
  String? _descriptionError;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.org.name);
    _slugController = TextEditingController(text: widget.org.slug);
    _websiteController = TextEditingController(text: widget.org.website);
    _taglineController = TextEditingController(text: widget.org.tagline);
    _descriptionController =
        TextEditingController(text: widget.org.description);
    _locationController = TextEditingController(text: widget.org.location);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _websiteController.dispose();
    _taglineController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    setState(() {
      _nameError = Validators.validateName(_nameController.text);
      _slugError = Validators.validateSlug(_slugController.text);
      _websiteError = Validators.validateWebsite(_websiteController.text);
      _taglineError = Validators.validateTagline(_taglineController.text);
      _descriptionError =
          Validators.validateDescription(_descriptionController.text);
      _locationError = Validators.validateLocation(_locationController.text);
    });

    return _nameError == null &&
        _slugError == null &&
        _websiteError == null &&
        _taglineError == null &&
        _descriptionError == null &&
        _locationError == null;
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _pickedImage = File(image.path);
      });
    }
  }

  Future<void> _saveChanges() async {
    if (!_validateForm()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the errors before saving'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      String website = _websiteController.text.trim();
      if (website.isNotEmpty &&
          !website.startsWith('http://') &&
          !website.startsWith('https://')) {
        website = 'https://$website';
        _websiteController.text = website;
      }

      String? logoUrl;
      if (_pickedImage != null) {
        logoUrl = await OrganizationService().uploadLogo(_pickedImage!);
      }

      await OrganizationService().updateOrganization(
        widget.org.id,
        {
          'name': _nameController.text.trim(),
          'slug': _slugController.text.trim().toLowerCase(),
          'website': website,
          'tagline': _taglineController.text.trim(),
          'description': _descriptionController.text.trim(),
          'location': _locationController.text.trim(),
          if (logoUrl != null) 'logo': logoUrl,
        },
      );

      ref.invalidate(organizationByIdProvider(widget.org.id));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Organization updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildLogoSection(),
        const SizedBox(height: 20),
        _buildTextField(
          label: 'Organization Name',
          controller: _nameController,
          errorText: _nameError,
          inputFormatters: [CapitalizeWordsFormatter()],
          onChanged: (value) {
            setState(() => _nameError = null);
          },
        ),
        _buildTextField(
          label: 'Slug (@username)',
          controller: _slugController,
          errorText: _slugError,
          inputFormatters: [SlugFormatter()],
          onChanged: (value) {
            setState(() => _slugError = null);
          },
        ),
        _buildTextField(
          label: 'Website',
          controller: _websiteController,
          errorText: _websiteError,
          keyboardType: TextInputType.url,
          onChanged: (value) {
            setState(() => _websiteError = null);
          },
        ),
        _buildTextField(
          label: 'Tagline',
          controller: _taglineController,
          maxLines: 2,
          maxLength: 120,
          errorText: _taglineError,
          inputFormatters: [
            LengthLimitingTextInputFormatter(120),
            CapitalizeFirstLetterFormatter(),
          ],
          onChanged: (value) {
            setState(() => _taglineError = null);
          },
        ),
        _buildTextField(
          label: 'Description',
          controller: _descriptionController,
          maxLines: 5,
          errorText: _descriptionError,
          inputFormatters: [CapitalizeFirstLetterFormatter()],
          onChanged: (value) {
            setState(() => _descriptionError = null);
          },
        ),
        _buildTextField(
          label: 'Location',
          controller: _locationController,
          errorText: _locationError,
          inputFormatters: [CapitalizeWordsFormatter()],
          onChanged: (value) {
            setState(() => _locationError = null);
          },
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text('Save Changes', style: AppTextStyles.button),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoSection() {
    return Center(
      child: Stack(
        children: [
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.darkBackground,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.divider, width: 2),
                image: _pickedImage != null
                    ? DecorationImage(
                        image: FileImage(_pickedImage!),
                        fit: BoxFit.cover,
                      )
                    : (widget.org.logo != null && widget.org.logo!.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(widget.org.logo!),
                            fit: BoxFit.cover,
                          )
                        : null),
              ),
              child: (_pickedImage == null &&
                      (widget.org.logo == null || widget.org.logo!.isEmpty))
                  ? const Icon(Icons.business,
                      size: 40, color: AppColors.textSecondary)
                  : null,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.camera_alt, size: 16, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    int? maxLength,
    String? errorText,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    Function(String)? onChanged,
    bool isRequired = false,
    String? helperText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            if (isRequired) ...[
              const SizedBox(width: 4),
              const Text(
                '*',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          maxLength: maxLength,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.black,
            errorText: errorText,
            helperText: helperText,
            helperStyle: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: errorText != null ? AppColors.error : AppColors.divider,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color:
                    errorText != null ? AppColors.error : AppColors.textPrimary,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 2,
              ),
            ),
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// class _SettingsTabContent extends ConsumerStatefulWidget {
//   final OrganizationModel org;
//   const _SettingsTabContent({required this.org});
//
//   @override
//   ConsumerState<_SettingsTabContent> createState() =>
//       _SettingsTabContentState();
// }
//
// class _SettingsTabContentState extends ConsumerState<_SettingsTabContent> {
//   late TextEditingController _nameController;
//   late TextEditingController _slugController;
//   late TextEditingController _websiteController;
//   late TextEditingController _taglineController;
//   late TextEditingController _descriptionController;
//   late TextEditingController _locationController;
//   bool _isLoading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _nameController = TextEditingController(text: widget.org.name);
//     _slugController = TextEditingController(text: widget.org.slug);
//     _websiteController = TextEditingController(text: widget.org.website);
//     _taglineController = TextEditingController(text: widget.org.tagline);
//     _descriptionController =
//         TextEditingController(text: widget.org.description);
//     _locationController = TextEditingController(text: widget.org.location);
//   }
//
//   @override
//   void dispose() {
//     _nameController.dispose();
//     _slugController.dispose();
//     _websiteController.dispose();
//     _taglineController.dispose();
//     _descriptionController.dispose();
//     _locationController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _saveChanges() async {
//     setState(() => _isLoading = true);
//     try {
//       await OrganizationService().updateOrganization(
//         widget.org.id,
//         {
//           'name': _nameController.text,
//           'slug': _slugController.text,
//           'website': _websiteController.text,
//           'tagline': _taglineController.text,
//           'description': _descriptionController.text,
//           'location': _locationController.text,
//         },
//       );
//
//       // Refresh the organization data in the provider
//       ref.invalidate(organizationByIdProvider(widget.org.id));
//
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Organization updated successfully!')),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ListView(
//       padding: const EdgeInsets.all(20),
//       children: [
//         _buildTextField('Organization Name', _nameController),
//         _buildTextField('Slug (@username)', _slugController),
//         _buildTextField('Website', _websiteController),
//         _buildTextField('Tagline', _taglineController),
//         _buildTextField('Description', _descriptionController, maxLines: 5),
//         _buildTextField('Location', _locationController),
//         const SizedBox(height: 24),
//         SizedBox(
//           width: double.infinity,
//           height: 50,
//           child: ElevatedButton(
//             onPressed: _isLoading ? null : _saveChanges,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.darkBackground,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12)),
//             ),
//             child: _isLoading
//                 ? const SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(
//                         color: Colors.white, strokeWidth: 2))
//                 : Text('Save Changes', style: AppTextStyles.button),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildTextField(String label, TextEditingController controller,
//       {int maxLines = 1}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label,
//             style: AppTextStyles.bodySmall.copyWith(
//                 fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
//         const SizedBox(height: 8),
//         TextField(
//           controller: controller,
//           maxLines: maxLines,
//           style: AppTextStyles.bodyMedium,
//           decoration: InputDecoration(
//             filled: true,
//             fillColor: Colors.black,
//             contentPadding:
//                 const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: AppColors.divider),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: AppColors.divider),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: AppColors.textPrimary, width: 2),
//             ),
//           ),
//         ),
//         const SizedBox(height: 16),
//       ],
//     );
//   }
// }

class _CircularAvatar extends StatelessWidget {
  final String? imageUrl;
  final Color borderColor;

  const _CircularAvatar({
    this.imageUrl,
    this.borderColor = Colors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
        color: AppColors.background,
      ),
      child: ClipOval(
        child: (imageUrl != null && imageUrl!.startsWith('http'))
            ? Image.network(imageUrl!, fit: BoxFit.cover)
            : const Icon(Icons.person, color: AppColors.textPrimary),
      ),
    );
  }
}

class _VerifierTile extends StatelessWidget {
  final dynamic user;
  final String role;
  final String memberId;
  final String orgId;
  final String? currentUserRole;
  final VoidCallback onRemoved;

  const _VerifierTile({
    required this.user,
    required this.role,
    required this.memberId,
    required this.orgId,
    this.currentUserRole,
    required this.onRemoved,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage:
                (user.avatarUrl != null && user.avatarUrl!.startsWith('http'))
                    ? NetworkImage(user.avatarUrl!)
                    : null,
            child:
                (user.avatarUrl == null || !user.avatarUrl!.startsWith('http'))
                    ? const Icon(Icons.person)
                    : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: AppTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w600)),
                Text(user.email,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              role.toUpperCase(),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 8,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (currentUserRole == 'super_admin' || currentUserRole == 'admin')
            IconButton(
              icon: const Icon(Icons.close, size: 18, color: Colors.grey),
              onPressed: () => _removeMember(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }

  Future<void> _removeMember(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Member'),
        content: Text('Are you sure you want to remove ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await OrganizationService().removeMember(orgId, memberId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Member removed successfully')),
          );
          onRemoved(); // Refresh the members list
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error removing member: $e')),
          );
        }
      }
    }
  }
}

class _OrgVerificationCard extends StatelessWidget {
  final VerificationRequestModel request;
  final VoidCallback onTap;
  final VoidCallback onApprove;
  final VoidCallback onDeny;

  const _OrgVerificationCard({
    required this.request,
    required this.onTap,
    required this.onApprove,
    required this.onDeny,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: request.requesterAvatar != null
                      ? NetworkImage(request.requesterAvatar!)
                      : null,
                  child: request.requesterAvatar == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.requesterName ?? 'Unknown',
                        style: AppTextStyles.bodyMedium
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        request.getTimeAgo(),
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    request.itemType.toString().split('.').last.toUpperCase(),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      request.message,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      size: 16, color: AppColors.iconGray),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text('Approve', style: AppTextStyles.button),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDeny,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.divider),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text(
                      'Deny',
                      style: AppTextStyles.button
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStatePlaceholder extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EmptyStatePlaceholder({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.darkBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 48, color: AppColors.textPrimary.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(
            text,
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PostCard extends StatefulWidget {
  final OrganizationModel org;
  final PostModel post;
  final bool isAdmin;

  const _PostCard({
    required this.org,
    required this.post,
    required this.isAdmin,
  });

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  bool _isLiked = false;
  final PostService _postService = PostService();

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked;
  }

  Future<void> _handleLike() async {
    final previousLiked = _isLiked;
    setState(() {
      _isLiked = !_isLiked;
    });
    try {
      await _postService.likePost(widget.post.id);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLiked = previousLiked;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.textTertiary,
                  backgroundImage:
                      widget.org.logo != null && widget.org.logo!.isNotEmpty
                          ? NetworkImage(widget.org.logo!)
                          : null,
                  child: widget.org.logo == null || widget.org.logo!.isEmpty
                      ? const Icon(Icons.business,
                          size: 18, color: AppColors.textPrimary)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.org.name,
                          style: AppTextStyles.bodyMedium
                              .copyWith(fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          Text(
                            widget.post.createdAt.toString().split(' ')[0],
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.public,
                              size: 12, color: AppColors.iconGray),
                        ],
                      ),
                    ],
                  ),
                ),
                // if (widget.isAdmin)
                //   IconButton(
                //     icon:
                //         const Icon(Icons.more_horiz, color: AppColors.iconGray),
                //     onPressed: () {
                //       // Options like delete or edit
                //     },
                //   ),
              ],
            ),
          ),

          // Post Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(widget.post.content, style: AppTextStyles.bodyMedium),
          ),

          // Post Image
          if (widget.post.imageUrl != null && widget.post.imageUrl!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.post.imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),

          // Post Footer (Engagement)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                InkWell(
                  onTap: _handleLike,
                  child: _EngagementItem(
                    icon: _isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_outline_rounded,
                    color: _isLiked ? Colors.red : AppColors.iconGray,
                  ),
                ),
                // const SizedBox(width: 16),
                // const _EngagementItem(icon: Icons.chat_bubble_outline),
                // const Spacer(),
                // const Icon(Icons.share_outlined,
                //     size: 20, color: AppColors.iconGray),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.divider),
        ],
      ),
    );
  }
}

class _EngagementItem extends StatelessWidget {
  final IconData icon;
  final Color? color;

  const _EngagementItem({required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color ?? AppColors.iconGray),
      ],
    );
  }
}
