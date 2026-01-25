import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../models/user_model.dart';
import '../../services/organization_service.dart';
import '../../services/user_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class AddMemberDialog extends StatefulWidget {
  final String orgId;
  const AddMemberDialog({super.key, required this.orgId});

  @override
  State<AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<AddMemberDialog> {
  final _searchController = TextEditingController();
  List<UserModel> _searchResults = [];
  bool _isSearching = false;
  String _selectedRole = 'admin';
  UserModel? _selectedUser;

  final Map<String, String> _roles = {
    'admin': 'Admin (Can Edit Page)',
    'verifier': 'Verifier (Can Verify Req)',
  };

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _isSearching = true);
    try {
      final results = await UserService().searchUsers(query);
      setState(() => _searchResults = results);
    } catch (e) {
      print('Search error: $e');
    } finally {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _addMember() async {
    if (_selectedUser == null) return;

    try {
      await OrganizationService().addMember(
        widget.orgId,
        _selectedUser!.email,
        _selectedRole,
      );
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding member: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      backgroundColor: AppColors.background,
      child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: SingleChildScrollView(
              child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5FF),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: AppColors.textPrimary, width: 2),
                      ),
                      child: const Icon(Iconsax.user_add,
                          color: AppColors.textTertiary, size: 24),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Add Team Member',
                    style: AppTextStyles.h2
                        .copyWith(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Search for a user by name or username.',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 24),
                _buildSectionLabel('FIND USER'),
                const SizedBox(height: 8),
                _buildSearchBar(),
                if (_isSearching)
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                if (_searchResults.isNotEmpty && _selectedUser == null)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    constraints: const BoxConstraints(maxHeight: 200),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final user = _searchResults[index];
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundImage: user.avatarUrl != null
                                ? NetworkImage(user.avatarUrl!)
                                : null,
                            child: user.avatarUrl == null
                                ? const Icon(Icons.person, size: 20)
                                : null,
                          ),
                          title: Text(user.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('@${user.username}'),
                          onTap: () {
                            setState(() {
                              _selectedUser = user;
                              _searchController.text = user.name;
                              _searchResults = [];
                            });
                          },
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 24),
                _buildSectionLabel('ASSIGN ROLE'),
                const SizedBox(height: 8),
                _buildRoleDropdown(),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('Cancel',
                            style: AppTextStyles.button
                                .copyWith(color: AppColors.textPrimary)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _selectedUser == null ? null : _addMember,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: _selectedUser == null
                              ? const Color(0xFFF1F5F9)
                              : const Color(0xFF4F7DFF),
                          foregroundColor: _selectedUser == null
                              ? const Color(0xFF94A3B8)
                              : Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Add Member',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ))),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          letterSpacing: 0.5,
        ));
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by @username...',
          hintStyle: TextStyle(color: Colors.grey.shade400),
          prefixIcon: const Icon(Iconsax.search_normal,
              color: Colors.blueGrey, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onChanged: _performSearch,
      ),
    );
  }

  Widget _buildRoleDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedRole,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blueGrey),
          items: _roles.entries
              .map((e) => DropdownMenuItem(
                    value: e.key,
                    child: Row(
                      children: [
                        const Icon(Iconsax.shield_tick_copy,
                            color: Colors.blueGrey, size: 20),
                        const SizedBox(width: 12),
                        Text(e.value,
                            style: const TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: (v) => setState(() => _selectedRole = v!),
        ),
      ),
    );
  }
}
