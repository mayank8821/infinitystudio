import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:infinity_studio_client/models/data_model.dart';
import 'package:infinity_studio_client/screens/month_view_screen.dart';
import 'package:infinity_studio_client/screens/manager_sheet_view.dart';
import 'package:infinity_studio_client/screens/client_details_view_screen.dart';
import 'package:infinity_studio_client/theme/app_theme.dart';
import 'package:infinity_studio_client/widgets/glass_container.dart';
import 'package:infinity_studio_client/services/auth_service.dart';

class YearOverviewScreen extends StatefulWidget {
  const YearOverviewScreen({super.key});

  @override
  State<YearOverviewScreen> createState() => _YearOverviewScreenState();
}

class _YearOverviewScreenState extends State<YearOverviewScreen> {
  final List<String> _months = const [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataService(),
      builder: (context, child) {
        return Scaffold(
          backgroundColor: AppTheme.labsBlack,
      body: Stack(
        children: [
          // Background Elements
           Positioned(
            top: -100,
            right: -100,
            child: RepaintBoundary(child: _buildBlob(AppTheme.labsBlue)),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: RepaintBoundary(child: _buildBlob(AppTheme.labsRed)),
          ),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      // Branding at Top
                      Row(
                        children: [
                          const Icon(Icons.all_inclusive, color: Colors.white, size: 28),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "INFINITY STUDIOS", 
                              style: AppTheme.labelBold.copyWith(letterSpacing: 4, color: Colors.white), 
                              overflow: TextOverflow.ellipsis
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.labsGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.labsGreen.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.cloud_done, color: AppTheme.labsGreen, size: 14),
                                const SizedBox(width: 6),
                                Text("Live", style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.labsGreen)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            icon: const Icon(Icons.search, color: Colors.white, size: 22),
                            onPressed: _showSearchDialog,
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.table_chart, color: AppTheme.labsBlue, size: 22),
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManagerSheetView())),
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.logout, color: Colors.white54, size: 20),
                            onPressed: () => AuthService().signOut(),
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      GlassContainer(
                        color: AppTheme.labsCard,
                        opacity: 0.2, // Subtle transparency
                        padding: const EdgeInsets.all(24),
                        borderRadius: BorderRadius.circular(24),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.labsBlue.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.all_inclusive, color: AppTheme.labsBlue, size: 32),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Total Clients", style: GoogleFonts.inter(color: Colors.grey[400], fontSize: 13)),
                                      const SizedBox(height: 4),
                                      Text("${DataService().getTotalClients()}", style: GoogleFonts.spaceGrotesk(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                                    ],
                                  ),
                                ),
                                Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                        color: AppTheme.labsGreen.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(20)
                                    ),
                                    child: Text("2026", style: GoogleFonts.spaceMono(color: AppTheme.labsGreen, fontWeight: FontWeight.bold))
                                )
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Graph
                            SizedBox(
                                height: 60,
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: List.generate(12, (index) {
                                        int count = DataService().getCountForMonth(2026, index + 1);
                                        // Simple normalization (max assume 20 for VISUAL scale, cap at 1.0)
                                        double heightFactor = (count / 20).clamp(0.1, 1.0); 
                                        
                                        return Column(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                                Container(
                                                    width: 8,
                                                    height: 60 * heightFactor,
                                                    decoration: BoxDecoration(
                                                        color: count > 0 ? AppTheme.labsBlue : Colors.white.withOpacity(0.1),
                                                        borderRadius: BorderRadius.circular(4)
                                                    ),
                                                ),
                                            ],
                                        );
                                    }),
                                ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Text("Overview", style: GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.1,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: 12,
                    itemBuilder: (context, index) {
                      int monthIndex = index + 1;
                      int clientCount = DataService().getCountForMonth(2026, monthIndex);
                      
                      return GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => MonthViewScreen(monthIndex: monthIndex, monthName: _months[index])),
                          );
                          setState(() {}); // Refresh counts
                        },
                        child: GlassContainer(
                          borderRadius: BorderRadius.circular(24),
                          opacity: 0.15,
                          child: Stack(
                            children: [
                              Positioned(
                                right: -10, bottom: -10,
                                child: Text("${index+1}", style: GoogleFonts.spaceGrotesk(fontSize: 80, fontWeight: FontWeight.bold, color: Colors.white.withOpacity(0.05))),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(_months[index], style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                                    
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("$clientCount", style: GoogleFonts.spaceGrotesk(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.labsYellow)),
                                        Text("Clients", style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[400])),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ],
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

  void _showSearchDialog() {
    String query = "";
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final results = DataService().searchClients(query);
          return AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: TextField(
              autofocus: true,
              style: GoogleFonts.inter(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search name or mobile...",
                hintStyle: GoogleFonts.inter(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: AppTheme.labsBlue),
                border: InputBorder.none,
              ),
              onChanged: (val) => setDialogState(() => query = val),
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: results.isEmpty 
                ? Center(child: Text(query.isEmpty ? "Type to search" : "No results found", style: GoogleFonts.inter(color: Colors.grey)))
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final client = results[index];
                      return ListTile(
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(context, MaterialPageRoute(builder: (_) => ClientDetailsViewScreen(client: client)));
                        },
                        title: Text(client.name, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text(client.mobile, style: GoogleFonts.inter(color: Colors.grey)),
                        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                      );
                    },
                  ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBlob(Color color) {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.2)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}
