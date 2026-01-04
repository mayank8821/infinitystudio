import 'package:flutter/material.dart';
import 'package:infinity_studio_client/models/data_model.dart';
import 'package:infinity_studio_client/services/auth_service.dart';
import 'package:infinity_studio_client/theme/app_theme.dart';
import 'package:infinity_studio_client/widgets/glass_container.dart';

class AddClientScreen extends StatefulWidget {
  final DateTime selectedDate;

  const AddClientScreen({super.key, required this.selectedDate});

  @override
  State<AddClientScreen> createState() => _AddClientScreenState();
}

class _AddClientScreenState extends State<AddClientScreen> {
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _serviceController = TextEditingController();
  final _commentsController = TextEditingController();
  final _paidController = TextEditingController();
  final _remainingController = TextEditingController();
  
  bool _isSaved = false;
  DateTime? _recordingDate;
  String _status = "Pending";
  final List<String> _statusOptions = ["Pending", "Paid", "Unpaid", "Closed"];

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _serviceController.dispose();
    _commentsController.dispose();
    _paidController.dispose();
    _remainingController.dispose();
    super.dispose();
  }

  void _saveClient() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaved = true);
      try {
        final newClient = Client(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text.trim(),
          mobile: _mobileController.text.trim(),
          serviceType: _serviceController.text.trim(),
          comments: _commentsController.text.trim(),
          date: widget.selectedDate,
          recordingDate: _recordingDate,
          amountPaid: double.tryParse(_paidController.text) ?? 0.0,
          amountRemaining: double.tryParse(_remainingController.text) ?? 0.0,
          status: _status,
        );
        
        await DataService().addClient(newClient);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Client saved successfully!"),
              backgroundColor: AppTheme.labsGreen,
              duration: Duration(milliseconds: 800),
            ),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
         setState(() => _isSaved = false);
         if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $e"), backgroundColor: AppTheme.labsRed),
          );
         }
      }
    }
  }

  Future<void> _pickRecordingDate() async {
      final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _recordingDate ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (context, child) => Theme(
              data: ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(primary: AppTheme.labsYellow, onPrimary: Colors.black, surface: AppTheme.labsCard, onSurface: Colors.white),
              ),
              child: child!,
          ),
      );
      if (picked != null) setState(() => _recordingDate = picked);
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType keyboardType = TextInputType.text, int maxLines = 1, bool enabled = true}) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderRadius: BorderRadius.circular(16),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        style: AppTheme.bodyMedium.copyWith(color: enabled ? Colors.white : Colors.grey),
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: label,
          hintStyle: AppTheme.bodyMedium.copyWith(color: Colors.grey[600]),
          icon: Icon(icon, color: Colors.grey[400]),
          errorStyle: const TextStyle(height: 0, color: AppTheme.labsRed),
        ),
        validator: (value) {
            if ((label == "Name" || label == "Mobile" || label == "Service Type") && (value == null || value.trim().isEmpty)) return "";
            return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.labsBlack,
      body: Stack(
        children: [
          Positioned(top: -100, right: -100, child: _buildBlob(AppTheme.labsBlue)),
          Positioned(bottom: -100, left: -100, child: _buildBlob(AppTheme.labsRed)),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.all_inclusive, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text("INFINITY STUDIOS", style: AppTheme.labelBold.copyWith(letterSpacing: 2, color: Colors.white)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: GlassContainer(
                              padding: const EdgeInsets.all(12),
                              borderRadius: BorderRadius.circular(12),
                              child: const Icon(Icons.arrow_back, color: Colors.white)),
                        ),
                        const SizedBox(width: 16),
                        Text("Add Client", style: AppTheme.h1),
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    Text("Client Info", style: AppTheme.labelBold.copyWith(color: AppTheme.labsGreen)),
                    const SizedBox(height: 16),
                    _buildTextField(_nameController, "Name", Icons.person),
                    const SizedBox(height: 16),
                    _buildTextField(_mobileController, "Mobile", Icons.phone, keyboardType: TextInputType.phone),
                    const SizedBox(height: 16),
                    _buildTextField(_serviceController, "Service Type", Icons.work),
                    
                    const SizedBox(height: 24),
                    Text("Recording Schedule", style: AppTheme.labelBold.copyWith(color: AppTheme.labsYellow)),
                    const SizedBox(height: 16),
                    GestureDetector(
                        onTap: _pickRecordingDate,
                        child: GlassContainer(
                            padding: const EdgeInsets.all(16),
                            borderRadius: BorderRadius.circular(16),
                            child: Row(
                                children: [
                                    const Icon(Icons.videocam, color: Colors.white),
                                    const SizedBox(width: 12),
                                    Text(
                                        _recordingDate != null 
                                            ? "${_recordingDate!.day}/${_recordingDate!.month}/${_recordingDate!.year}"
                                            : "Schedule Recording Date", 
                                        style: AppTheme.bodyMedium.copyWith(color: _recordingDate != null ? Colors.white : Colors.grey)
                                    ),
                                    const Spacer(),
                                    Icon(Icons.calendar_month, color: Colors.grey[400], size: 20),
                                ],
                            ),
                        ),
                    ),
                    
                    const SizedBox(height: 32),
                     Text("Status & Payment", style: AppTheme.labelBold.copyWith(color: AppTheme.labsBlue)),
                    const SizedBox(height: 16),
                    
                    GlassContainer(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        borderRadius: BorderRadius.circular(16),
                        child: DropdownButtonHideUnderline(
                            child: DropdownButtonFormField<String>(
                                value: _status,
                                dropdownColor: const Color(0xFF1E1E1E),
                                decoration: const InputDecoration(border: InputBorder.none),
                                items: _statusOptions.map((String value) {
                                    return DropdownMenuItem<String>(
                                        value: value,
                                        child: Text(value, style: AppTheme.bodyMedium.copyWith(color: Colors.white)),
                                    );
                                }).toList(),
                                onChanged: (newValue) {
                                    setState(() {
                                        _status = newValue!;
                                    });
                                },
                            )
                        )
                    ),

                    const SizedBox(height: 16),
                    AuthService().isUnlocked 
                    ? Row(
                        children: [
                            Expanded(child: _buildTextField(_paidController, "Paid", Icons.attach_money, keyboardType: TextInputType.number)),
                            const SizedBox(width: 12),
                            Expanded(child: _buildTextField(_remainingController, "Due", Icons.money_off, keyboardType: TextInputType.number)),
                        ],
                    )
                    : Opacity(
                        opacity: 0.5,
                        child: Row(
                            children: [
                                Expanded(child: _buildTextField(_paidController, "Paid (Locked)", Icons.lock, enabled: false)),
                                const SizedBox(width: 12),
                                Expanded(child: _buildTextField(_remainingController, "Due (Locked)", Icons.lock, enabled: false)),
                            ],
                        ),
                    ),

                    const SizedBox(height: 32),
                    Text("Notes", style: AppTheme.labelBold.copyWith(color: AppTheme.labsYellow)),
                    const SizedBox(height: 16),
                    _buildTextField(_commentsController, "Comments", Icons.comment, maxLines: 3),
                    const SizedBox(height: 48),
                    
                    GestureDetector(
                      onTap: _isSaved ? null : _saveClient,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: _isSaved ? AppTheme.labsGreen : null,
                          gradient: _isSaved ? null : const LinearGradient(colors: [AppTheme.labsBlue, AppTheme.labsRed]),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                            child: Text("Save Client", style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: Colors.white))
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlob(Color color) {
    return Container(
      width: 400, height: 400,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color.withOpacity(0.12), color.withOpacity(0)])
      ),
    );
  }
}
