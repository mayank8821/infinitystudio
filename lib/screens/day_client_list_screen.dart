import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:infinity_studio_client/models/data_model.dart';
import 'package:infinity_studio_client/screens/add_client_screen.dart';
import 'package:infinity_studio_client/screens/client_details_view_screen.dart';
import 'package:infinity_studio_client/services/auth_service.dart';
import 'package:infinity_studio_client/theme/app_theme.dart';
import 'package:infinity_studio_client/widgets/glass_container.dart';
import 'package:infinity_studio_client/services/excel_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class DayClientListScreen extends StatefulWidget {
  final int year;
  final int month;
  final int day;

  const DayClientListScreen({
    super.key,
    required this.year,
    required this.month,
    required this.day,
  });

  @override
  State<DayClientListScreen> createState() => _DayClientListScreenState();
}

class _DayClientListScreenState extends State<DayClientListScreen> {
  late List<Client> _clients = [];
  String _activeFilter = "All"; 

  @override
  void initState() {
    super.initState();
    _refreshClients();
  }

  // Filtering is now handled in the build method using ListenableBuilder
  void _refreshClients() {
      setState(() {});
  }

  void _openDetails(Client client) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ClientDetailsViewScreen(client: client)),
    );
    // Refresh list if update happened
    if (result == true) {
      _refreshClients();
    }
  }
  
  Future<void> _launchCaller(String mobile) async {
    final Uri url = Uri(scheme: 'tel', path: mobile);
    if (!await launchUrl(url)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not launch dialer")));
    }
  }

  Future<void> _launchSMS(String mobile) async {
    final Uri url = Uri(scheme: 'sms', path: mobile);
    if (!await launchUrl(url)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not launch SMS")));
    }
  }

  Future<void> _generateAndSharePdf() async {
    final pdf = pw.Document();
    String dateStr = "${_getMonthName(widget.month)} ${widget.day}, ${widget.year}";

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
             level: 0, 
             child: pw.Row(
                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                 children: [
                     pw.Text("Infinity Studios", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                     pw.Text(dateStr, style: const pw.TextStyle(fontSize: 18)),
                 ]
             )
          ),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: ['No.', 'Name', 'Mobile', 'Service', 'Paid', 'Due', 'Comments'],
            data: List<List<dynamic>>.generate(
              _clients.length,
              (index) {
                  final client = _clients[index];
                  return [
                      (index + 1).toString(),
                      client.name,
                      client.mobile,
                      client.serviceType,
                      client.amountPaid.toString(),
                      client.amountRemaining.toString(),
                      client.comments
                  ];
              }
            ),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
          ),
        ],
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'clients_$dateStr.pdf');
  }

  Future<void> _exportToExcel(List<Client> clients) async {
    String dateStr = "${_getMonthName(widget.month)} ${widget.day}, ${widget.year}";
    await ExcelService.generateAndShareExcel(clients, dateStr);
  }

  @override
  Widget build(BuildContext context) {
    String dateStr = "${_getMonthName(widget.month)} ${widget.day}, ${widget.year}";
    return ListenableBuilder(
      listenable: DataService(),
      builder: (context, child) {
        final allClients = DataService().getClientsForDate(DateTime(widget.year, widget.month, widget.day));
        final filteredClients = _activeFilter == "All" 
            ? allClients 
            : allClients.where((c) => c.status == _activeFilter).toList();

        return Scaffold(
          backgroundColor: AppTheme.labsBlack,
          floatingActionButton: FloatingActionButton(
            backgroundColor: AppTheme.labsBlue,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddClientScreen(selectedDate: DateTime(widget.year, widget.month, widget.day)),
                ),
              );
            },
            child: const Icon(Icons.add, color: Colors.black),
          ),
      body: Stack(
        children: [
           Positioned(top: -100, right: -100, child: RepaintBoundary(child: _buildBlob(AppTheme.labsYellow))),
           Positioned(bottom: -100, left: -100, child: RepaintBoundary(child: _buildBlob(AppTheme.labsRed))),

          SafeArea(
            child: Column(
              children: [
                // Header
                 Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: GlassContainer(
                            padding: const EdgeInsets.all(12),
                            borderRadius: BorderRadius.circular(12),
                            child: const Icon(Icons.arrow_back, color: Colors.white)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Client List", style: GoogleFonts.inter(fontSize: 16, color: Colors.grey)),
                            Text(dateStr, style: GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _exportToExcel(filteredClients),
                         child: GlassContainer(
                            padding: const EdgeInsets.all(12),
                            borderRadius: BorderRadius.circular(12),
                            color: AppTheme.labsGreen.withOpacity(0.2),
                            child: const Icon(Icons.table_view, color: AppTheme.labsGreen)),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _generateAndSharePdf,
                         child: GlassContainer(
                            padding: const EdgeInsets.all(12),
                            borderRadius: BorderRadius.circular(12),
                            color: AppTheme.labsRed.withOpacity(0.2), // Use opacity for glass effect
                            child: const Icon(Icons.picture_as_pdf, color: AppTheme.labsRed)),
                      )
                    ],
                  ),
                ),
                
                 // INFINITY BRANDING & FILTERS
                 Padding(
                   padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
                   child: Column(
                     children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                               const Icon(Icons.all_inclusive, color: AppTheme.labsBlue, size: 20),
                               const SizedBox(width: 8),
                               Text("INFINITY STUDIOS", style: GoogleFonts.inter(fontSize: 10, letterSpacing: 2, color: AppTheme.labsGreen)),
                            ],
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Row(
                                children: ["All", "Paid", "Unpaid", "Pending", "Closed"].map((filter) {
                                    final isActive = _activeFilter == filter;
                                    Color color = _getStatusColor(filter);
                                    if(filter == "All") color = Colors.white;

                                    return GestureDetector(
                                        onTap: () {
                                            setState(() {
                                                _activeFilter = filter;
                                            });
                                        },
                                        child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 300),
                                            margin: const EdgeInsets.only(right: 8),
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                            decoration: BoxDecoration(
                                                color: isActive ? color.withOpacity(0.2) : AppTheme.labsCard,
                                                border: Border.all(color: isActive ? color : Colors.transparent),
                                                borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(filter, style: GoogleFonts.inter(color: isActive ? Colors.white : Colors.grey)),
                                        ),
                                    );
                                }).toList(),
                            ),
                        ),
                     ],
                   ),
                 ),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    physics: const BouncingScrollPhysics(), // Smooth physical scroll
                    itemCount: filteredClients.length,
                    itemBuilder: (context, index) {
                      final client = filteredClients[index];
                      return RepaintBoundary( // Optimization
                          child: GestureDetector(
                            onTap: () => _openDetails(client),
                            child: GlassContainer(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              borderRadius: BorderRadius.circular(16),
                              child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: _getStatusColor(client.status).withOpacity(0.2),
                                            child: Text(client.name[0].toUpperCase(), style: GoogleFonts.spaceGrotesk(color: _getStatusColor(client.status))),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(client.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                                                    const SizedBox(width: 8),
                                                    // Status Badge
                                                    Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                        decoration: BoxDecoration(
                                                            color: _getStatusColor(client.status).withOpacity(0.2),
                                                            borderRadius: BorderRadius.circular(4)
                                                        ),
                                                        child: Text(client.status, style: GoogleFonts.inter(fontSize: 8, color: _getStatusColor(client.status))),
                                                    ),
                                                  ],
                                                ),
                                                Text(client.serviceType, style: GoogleFonts.inter(color: Colors.grey[400], fontSize: 12)),
                                                if (client.amountRemaining > 0)
                                                   AuthService().isUnlocked 
                                                   ? Text("Due: ₹${client.amountRemaining}", style: GoogleFonts.inter(color: AppTheme.labsRed, fontSize: 12, fontWeight: FontWeight.bold))
                                                   : ImageFiltered(
                                                        imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                                                        child: Text("Due: ₹${client.amountRemaining}", style: GoogleFonts.inter(color: AppTheme.labsRed, fontSize: 12, fontWeight: FontWeight.bold)),
                                                    ),
                                              ],
                                            ),
                                          ), GestureDetector(onTap: () => _launchCaller(client.mobile), child: _buildIconButton(Icons.phone, AppTheme.labsGreen)),
                                          const SizedBox(width: 8),
                                          GestureDetector(onTap: () => _launchSMS(client.mobile), child: _buildIconButton(Icons.message, AppTheme.labsBlue)),
                                        ],
                                      ),
                                      if (client.comments.isNotEmpty) ...[
                                        Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                                          child: Divider(color: Colors.white.withOpacity(0.1), height: 1),
                                        ),
                                        Row(
                                          children: [
                                            Icon(Icons.notes, size: 16, color: Colors.grey[600]),
                                            const SizedBox(width: 8),
                                            Expanded(child: Text(client.comments, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400]))),
                                          ],
                                        ),
                                      ],
                                      Padding(
                                        padding: const EdgeInsets.only(top: 12.0),
                                        child: Row(
                                          children: [
                                            Icon(Icons.smartphone, size: 16, color: Colors.grey[600]),
                                            const SizedBox(width: 8),
                                            Text(client.mobile, style: GoogleFonts.spaceMono(color: Colors.white)),
                                            const Spacer(),
                                             if (client.amountRemaining > 0)
                                                 ImageFiltered(
                                                     imageFilter: ImageFilter.blur(sigmaX: AuthService().isUnlocked ? 0 : 5, sigmaY: AuthService().isUnlocked ? 0 : 5),
                                                     child: Text("Due: \$${client.amountRemaining.toStringAsFixed(0)}", style: GoogleFonts.spaceMono(color: AppTheme.labsRed, fontWeight: FontWeight.bold)),
                                                 ),
                                           ],
                                         ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
        );
      },
    );
  }

  Widget _buildIconButton(IconData icon, Color color) {
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }

   Widget _buildBlob(Color color) {
    return Container(
      width: 400,
      height: 400,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.12),
            color.withOpacity(0.0),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int i) {
    const months = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    if (i < 1 || i > 12) return "";
    return months[i];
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
}
