import 'package:flutter/material.dart';
import 'package:infinity_studio_client/models/data_model.dart';
import 'package:infinity_studio_client/services/auth_service.dart';
import 'package:infinity_studio_client/theme/app_theme.dart';
import 'package:infinity_studio_client/widgets/glass_container.dart';
import 'package:url_launcher/url_launcher.dart';

class ClientDetailsViewScreen extends StatefulWidget {
  final Client client;

  const ClientDetailsViewScreen({super.key, required this.client});

  @override
  State<ClientDetailsViewScreen> createState() => _ClientDetailsViewScreenState();
}

class _ClientDetailsViewScreenState extends State<ClientDetailsViewScreen> {
  late TextEditingController _nameController;
  late TextEditingController _mobileController;
  late TextEditingController _serviceController;
  late TextEditingController _commentsController;
  late TextEditingController _paidController;
  late TextEditingController _remainingController;
  
  late String _status;
  late DateTime _selectedDate;
  DateTime? _recordingDate;
  final List<String> _statusOptions = ["Pending", "Paid", "Unpaid", "Closed"];
  
  bool _isSaving = false;
  bool _isDeleting = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.client.name);
    _mobileController = TextEditingController(text: widget.client.mobile);
    _serviceController = TextEditingController(text: widget.client.serviceType);
    _commentsController = TextEditingController(text: widget.client.comments);
    _paidController = TextEditingController(text: widget.client.amountPaid.toStringAsFixed(2));
    _remainingController = TextEditingController(text: widget.client.amountRemaining.toStringAsFixed(2));
    _status = widget.client.status;
    _selectedDate = widget.client.date;
    _recordingDate = widget.client.recordingDate;
  }

  Future<void> _pickDate() async {
      final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (context, child) {
              return Theme(
                  data: ThemeData.dark().copyWith(
                      colorScheme: const ColorScheme.dark(
                          primary: AppTheme.labsBlue,
                          onPrimary: Colors.white,
                          surface: AppTheme.labsCard,
                          onSurface: Colors.white,
                      ),
                      dialogBackgroundColor: Colors.black,
                  ),
                  child: child!,
              );
          }
      );
      if (picked != null && picked != _selectedDate) {
          setState(() {
              _selectedDate = picked;
          });
      }
  }

  void _saveUpdates() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        final updatedClient = Client(
          id: widget.client.id,
          name: _nameController.text.trim(),
          mobile: _mobileController.text.trim(),
          serviceType: _serviceController.text.trim(),
          comments: _commentsController.text.trim(),
          date: _selectedDate,
          recordingDate: _recordingDate,
          amountPaid: double.tryParse(_paidController.text) ?? widget.client.amountPaid,
          amountRemaining: double.tryParse(_remainingController.text) ?? widget.client.amountRemaining,
          status: _status,
        );
        
        await DataService().updateClient(updatedClient);
        
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Details updated successfully!"),
                backgroundColor: AppTheme.labsGreen,
                duration: Duration(milliseconds: 800),
              ),
            );
            Navigator.pop(context, true);
        }
      } catch (e) {
         setState(() => _isSaving = false);
         if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text("Error: $e"), backgroundColor: AppTheme.labsRed),
           );
         }
      }
    }
  }

  void _deleteClient() async {
      final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              title: Text("Delete Client?", style: AppTheme.h2),
              content: Text("This action cannot be undone. Are you sure?", style: AppTheme.bodySmall),
              actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                  TextButton(
                      onPressed: () => Navigator.pop(context, true), 
                      child: const Text("Delete", style: TextStyle(color: AppTheme.labsRed, fontWeight: FontWeight.bold))
                  ),
              ],
          ),
      );

      if (confirmed == true) {
          setState(() => _isDeleting = true);
          try {
              DataService().deleteClient(widget.client.id);
              if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Client deleted!"), backgroundColor: AppTheme.labsRed, duration: Duration(milliseconds: 500))
                  );
                  Navigator.pop(context, true);
              }
          } catch (e) {
              setState(() => _isDeleting = false);
              if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Delete failed: $e"), backgroundColor: AppTheme.labsRed)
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

  Future<void> _launchCaller() async {
    final Uri url = Uri(scheme: 'tel', path: widget.client.mobile);
    if (!await launchUrl(url)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not launch dialer")));
    }
  }

  Future<void> _launchSMS() async {
    final Uri url = Uri(scheme: 'sms', path: widget.client.mobile);
    if (!await launchUrl(url)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not launch SMS")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.labsBlack,
      body: Stack(
        children: [
           Positioned(top: -100, right: -100, child: _buildBlob(AppTheme.labsYellow)),
           Positioned(bottom: -100, left: -100, child: _buildBlob(AppTheme.labsBlue)),

          SafeArea(
            child: Column(
              children: [
                 Padding(
                   padding: const EdgeInsets.only(top: 16),
                   child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                           const Icon(Icons.all_inclusive, color: Colors.white, size: 20),
                           const SizedBox(width: 8),
                           Text("INFINITY STUDIOS", style: AppTheme.labelBold.copyWith(letterSpacing: 2, color: Colors.white)),
                        ],
                   ),
                 ),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: GlassContainer(padding: const EdgeInsets.all(12), borderRadius: BorderRadius.circular(12), child: const Icon(Icons.arrow_back, color: Colors.white)),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Client Details", style: AppTheme.bodySmall),
                          Text(widget.client.name, style: AppTheme.h2),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      children: [
                      GlassContainer(
                        color: AppTheme.labsCard, opacity: 1, padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                    _buildTextField(_nameController, "Name", Icons.person),
                    const SizedBox(height: 16),
                    _buildTextField(_mobileController, "Mobile", Icons.phone, keyboardType: TextInputType.phone),
                    const SizedBox(height: 16),
                    _buildTextField(_serviceController, "Service", Icons.work),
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
                                        child: Text(value, style: AppTheme.bodyMedium.copyWith(color: _getStatusColor(value))),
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

                    GestureDetector(
                        onTap: _pickDate,
                        child: GlassContainer(
                            padding: const EdgeInsets.all(16),
                            borderRadius: BorderRadius.circular(16),
                            child: Row(
                                children: [
                                    const Icon(Icons.calendar_today, color: Colors.white),
                                    const SizedBox(width: 12),
                                    Text("${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}", style: AppTheme.bodyMedium),
                                    const Spacer(),
                                     Icon(Icons.edit, color: Colors.grey[400], size: 16),
                                ],
                            ),
                        ),
                    ),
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
                                            : "No Recording Scheduled", 
                                        style: AppTheme.bodyMedium.copyWith(color: _recordingDate != null ? Colors.white : Colors.grey)
                                    ),
                                    const Spacer(),
                                    Icon(Icons.edit, color: Colors.grey[400], size: 16),
                                ],
                            ),
                        ),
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
                          ],
                        )
                       ),
                      const SizedBox(height: 24),

                      Text("Updates", style: AppTheme.labelBold.copyWith(color: Colors.grey[400])).paddingOnly(bottom: 8, left: 4),

                      GlassContainer(
                        color: AppTheme.labsCard, opacity: 1, padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                             _buildTextField(_commentsController, "Comments", Icons.notes, maxLines: 3),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(child: _buildActionButton(Icons.call, "Call", AppTheme.labsGreen, _launchCaller)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildActionButton(Icons.message, "Message", AppTheme.labsBlue, _launchSMS)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      GlassContainer(
                          color: _isDeleting ? AppTheme.labsGreen.withOpacity(0.2) : AppTheme.labsRed.withOpacity(0.05),
                          padding: const EdgeInsets.all(16),
                          borderRadius: BorderRadius.circular(16),
                          border: _isDeleting ? Border.all(color: AppTheme.labsGreen) : null,
                          child: InkWell(
                              onTap: (_isSaving || _isDeleting) ? null : _deleteClient,
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                      Icon(Icons.delete_outline, color: _isDeleting ? AppTheme.labsGreen : AppTheme.labsRed),
                                      const SizedBox(width: 8),
                                      Text(_isDeleting ? "DELETED!" : "Delete Client Profile", style: AppTheme.labelBold.copyWith(color: _isDeleting ? AppTheme.labsGreen : AppTheme.labsRed)),
                                  ],
                              ),
                          ),
                      ),
                    ],
                  ),
                ),
              ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity, height: 56,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveUpdates,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: _isSaving ? AppTheme.labsGreen : AppTheme.labsBlue, 
                          disabledBackgroundColor: _isSaving ? AppTheme.labsGreen : Colors.grey.withOpacity(0.1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                      ),
                      child: Text("Save Updates", style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: Colors.black)),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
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
            if ((label == "Name" || label == "Mobile" || label == "Service") && (value == null || value.trim().isEmpty)) return "";
            return null;
        },
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 60,
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.3))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(label, style: AppTheme.labelBold.copyWith(color: color)),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
      switch (status) {
          case "Paid": return AppTheme.labsGreen;
          case "Unpaid": return AppTheme.labsRed;
          case "Closed": return AppTheme.labsBlue;
          case "Pending": return Colors.orange;
          default: return Colors.white;
      }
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

extension PaddingExtension on Widget {
  Widget paddingOnly({double left = 0, double right = 0, double top = 0, double bottom = 0}) {
    return Padding(padding: EdgeInsets.only(left: left, right: right, top: top, bottom: bottom), child: this);
  }
}
