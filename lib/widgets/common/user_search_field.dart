import 'package:flutter/material.dart';
import 'package:omnimise/models/user_model.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class UserSearchField extends StatefulWidget {
  final Function(UserModel) onUserSelected;

  const UserSearchField({super.key, required this.onUserSelected});

  @override
  State<UserSearchField> createState() => _UserSearchFieldState();
}

class _UserSearchFieldState extends State<UserSearchField> {
  List<UserModel> _options = [];
  bool _isLoading = false;

  Future<void> _search(String query) async {
    if (query.isEmpty) {
      setState(() => _options = []);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final results = await ApiService().searchUsers(query);
      setState(() => _options = results);
    } catch (e) {
      print('Search failed: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SEARCH USER (TruePortMe)', style: AppTextStyles.label),
        const SizedBox(height: 8),
        Autocomplete<UserModel>(
          displayStringForOption: (option) => option.name,
          optionsBuilder: (textEditingValue) async {
            if (textEditingValue.text.isEmpty) {
              return const Iterable<UserModel>.empty();
            }
            // Debounce could be added here, but for now direct call
            await _search(textEditingValue.text);
            return _options;
          },
          onSelected: (UserModel selection) {
            widget.onUserSelected(selection);
            // Optionally clear or keep text
            // _controller.text = selection.name;
          },
          fieldViewBuilder:
              (context, controller, focusNode, onEditingComplete) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              onEditingComplete: onEditingComplete,
              style: const TextStyle(
                color: AppColors.textPrimary, // 👈 TEXT COLOR
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Search by name or email',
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
                  borderSide:
                      const BorderSide(color: AppColors.textPrimary, width: 1.5),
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
                        leading: CircleAvatar(
                          backgroundImage: user.avatarUrl != null &&
                                  user.avatarUrl!.isNotEmpty
                              ? NetworkImage(user.avatarUrl!)
                              : null,
                          child: (user.avatarUrl == null ||
                                  user.avatarUrl!.isEmpty)
                              ? Text(user.name.isNotEmpty
                                  ? user.name[0].toUpperCase()
                                  : '?')
                              : null,
                        ),
                        title: Text(user.name, style: AppTextStyles.bodyMedium),
                        subtitle:
                            Text(user.email, style: AppTextStyles.caption),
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
