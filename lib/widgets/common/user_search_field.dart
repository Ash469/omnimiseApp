import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnimise/models/user_model.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../providers/auth_provider.dart';

class UserSearchField extends ConsumerStatefulWidget {
  final Function(UserModel) onUserSelected;

  const UserSearchField({super.key, required this.onUserSelected});

  @override
  ConsumerState<UserSearchField> createState() => _UserSearchFieldState();
}

class _UserSearchFieldState extends ConsumerState<UserSearchField> {
  List<UserModel> _options = [];
  bool _isLoading = false;

  Future<void> _search(String query) async {
    if (query.isEmpty) {
      if (mounted) setState(() => _options = []);
      return;
    }

    if (mounted) setState(() => _isLoading = true);
    try {
      // Use globalSearch to find both Users and Organizations
      final resultsMap = await ApiService().globalSearch(query);

      final List<UserModel> results =
          resultsMap.map((e) => UserModel.fromJson(e)).toList();

      // Filter out current user
      final currentUser = ref.read(currentUserProvider);
      if (currentUser != null) {
        if (mounted) {
          setState(() {
            _options = results.where((u) => u.id != currentUser.id).toList();
          });
        }
      } else {
        if (mounted) setState(() => _options = results);
      }
    } catch (e) {
      print('Search failed: $e');
      if (mounted) setState(() => _options = []);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SEARCH USER / ORGANIZATION', style: AppTextStyles.label),
        const SizedBox(height: 8),
        Autocomplete<UserModel>(
          displayStringForOption: (option) => option.name,
          optionsBuilder: (textEditingValue) async {
            if (textEditingValue.text.length < 2) {
              return const Iterable<UserModel>.empty();
            }
            await _search(textEditingValue.text);
            return _options;
          },
          onSelected: (UserModel selection) {
            widget.onUserSelected(selection);
          },
          fieldViewBuilder:
              (context, controller, focusNode, onEditingComplete) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              onEditingComplete: onEditingComplete,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Search by name, email, or organization',
                hintStyle: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textTertiary),
                filled: true,
                fillColor: AppColors.background,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.textPrimary),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.textPrimary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppColors.textPrimary, width: 1.5),
                ),
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.textTertiary),
                suffixIcon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: Padding(
                          padding: EdgeInsets.all(10.0),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ))
                    : null,
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                color: AppColors.background, // ✅ WHITE
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                      maxHeight: 200, maxWidth: 300), // Adjust width as needed
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final user = options.elementAt(index);
                      return ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.textTertiary.withOpacity(0.2),
                          ),
                          child: ClipOval(
                            child: user.avatarUrl != null &&
                                    user.avatarUrl!.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: user.avatarUrl!,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Center(
                                      child: Text(
                                        user.name.isNotEmpty
                                            ? user.name[0].toUpperCase()
                                            : '?',
                                        style: AppTextStyles.bodyMedium,
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Center(
                                      child: Text(
                                        user.name.isNotEmpty
                                            ? user.name[0].toUpperCase()
                                            : '?',
                                        style: AppTextStyles.bodyMedium,
                                      ),
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      user.name.isNotEmpty
                                          ? user.name[0].toUpperCase()
                                          : '?',
                                      style: AppTextStyles.bodyMedium,
                                    ),
                                  ),
                          ),
                        ),
                        title: Text(user.name, style: AppTextStyles.bodyMedium),
                        subtitle: user.type == 'organization'
                            ? Text('Organization',
                                style: AppTextStyles.bodySmall)
                            : null,
                        onTap: () => onSelected(user),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
