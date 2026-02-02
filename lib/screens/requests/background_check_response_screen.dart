import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/background_check_model.dart';
import '../../services/background_check_service.dart';

class BackgroundCheckResponseScreen extends StatefulWidget {
  final String requestId;

  const BackgroundCheckResponseScreen({super.key, required this.requestId});

  @override
  State<BackgroundCheckResponseScreen> createState() =>
      _BackgroundCheckResponseScreenState();
}

class _BackgroundCheckResponseScreenState
    extends State<BackgroundCheckResponseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hrNameController = TextEditingController();
  final _hrEmailController = TextEditingController();
  final _hrContactController = TextEditingController();
  final _roleController = TextEditingController();
  final _companyController = TextEditingController();

  bool _isLoading = false;
  BackgroundCheckRequestModel? _request;

  @override
  void initState() {
    super.initState();
    _loadRequest();
  }

  Future<void> _loadRequest() async {
    setState(() => _isLoading = true);
    try {
      final service = BackgroundCheckService();
      final request = await service.getRequestById(widget.requestId);
      setState(() {
        _request = request;
        _hrNameController.text = request.hrName ?? '';
        _hrEmailController.text = request.hrEmail ?? '';
        _hrContactController.text = request.hrContact ?? '';
        _roleController.text = request.previousRole ?? '';
        _companyController.text = request.company ?? '';
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load request: $e')),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final service = BackgroundCheckService();
      await service.submitResponse(widget.requestId, {
        'hrName': _hrNameController.text.trim(),
        'hrEmail': _hrEmailController.text.trim(),
        'hrContact': _hrContactController.text.trim(),
        'previousRole': _roleController.text.trim(),
        'company': _companyController.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Background check details submitted!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _request == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0F1C),
        body:
            Center(child: CircularProgressIndicator(color: Color(0xFFDFFF00))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Background Check',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reference Details',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_request?.requesterName ?? 'Someone'} is requesting professional verification. Please provide details of your HR or Reporting Manager.',
                style: GoogleFonts.inter(color: Colors.white54),
              ),
              const SizedBox(height: 32),
              _buildTextField(
                controller: _companyController,
                label: 'Company Name',
                hint: 'e.g. Google, TechCorp',
                icon: Icons.business_rounded,
                validator: (v) => v!.isEmpty ? 'Company is required' : null,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _roleController,
                label: 'Your Role',
                hint: 'e.g. Senior Developer',
                icon: Icons.badge_rounded,
                validator: (v) => v!.isEmpty ? 'Role is required' : null,
              ),
              const Divider(height: 48, color: Colors.white10),
              Text(
                'VERIFIER CONTACT',
                style: GoogleFonts.spaceMono(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFDFFF00).withOpacity(0.7),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _hrNameController,
                label: 'HR/Manager Name',
                hint: 'e.g. Jane Doe',
                icon: Icons.person_outline_rounded,
                validator: (v) => v!.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _hrEmailController,
                label: 'HR/Manager Email',
                hint: 'jane.doe@company.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.isEmpty ? 'Email is required' : null,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _hrContactController,
                label: 'HR/Manager Contact',
                hint: '+1 234 567 890 (optional)',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDFFF00),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.black),
                        )
                      : const Text(
                          'Submit Reference',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white24),
            prefixIcon: Icon(icon, color: Colors.white38, size: 20),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFDFFF00), width: 1),
            ),
          ),
        ),
      ],
    );
  }
}
