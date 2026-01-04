import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:infinity_studio_client/models/data_model.dart';
import 'package:infinity_studio_client/screens/day_client_list_screen.dart';
import 'package:infinity_studio_client/screens/monthly_recordings_list_screen.dart';
import 'package:infinity_studio_client/screens/monthly_pending_list_screen.dart';
import 'package:infinity_studio_client/services/auth_service.dart';
import 'package:infinity_studio_client/theme/app_theme.dart';
import 'package:infinity_studio_client/widgets/glass_container.dart';

class MonthViewScreen extends StatefulWidget {
  final int monthIndex;
  final String monthName;

  const MonthViewScreen({super.key, required this.monthIndex, required this.monthName});

  @override
  State<MonthViewScreen> createState() => _MonthViewScreenState();
}

class _MonthViewScreenState extends State<MonthViewScreen> {

  void _showPasswordDialog() {
    String currentPassword = "";
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Center(child: Text("Unlock Data", style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Password Display
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[800]!),
                ),
                child: Center(
                  child: Text(
                    currentPassword.isEmpty ? "ENTER PIN" : "• " * currentPassword.length,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 24, 
                      letterSpacing: 4, 
                      color: currentPassword.isEmpty ? Colors.grey[600] : AppTheme.labsGreen,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Numeric Keypad
              SizedBox(
                width: 240,
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    for (var i = 1; i <= 9; i++) _buildKey(i.toString(), (val) => setDialogState(() => currentPassword += val)),
                    _buildKey("C", (_) => setDialogState(() => currentPassword = ""), color: AppTheme.labsRed),
                    _buildKey("0", (val) => setDialogState(() => currentPassword += val)),
                    _buildKey("OK", (_) {
                      if (AuthService().unlock(currentPassword)) {
                        Navigator.pop(context);
                        setState(() {});
                      } else {
                        setDialogState(() => currentPassword = "");
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Incorrect PIN"), backgroundColor: AppTheme.labsRed));
                      }
                    }, color: AppTheme.labsGreen),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKey(String label, Function(String) onTap, {Color color = Colors.white}) {
    return GestureDetector(
      onTap: () => onTap(label),
      child: Container(
        decoration: BoxDecoration(
          color: color == Colors.white ? Colors.white.withOpacity(0.05) : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color == Colors.white ? Colors.grey[900]! : color.withOpacity(0.3)),
        ),
        child: Center(
          child: Text(
            label, 
            style: GoogleFonts.spaceGrotesk(
              fontSize: label == "OK" ? 14 : 20, 
              fontWeight: FontWeight.bold, 
              color: color
            )
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int daysInMonth = DateUtils.getDaysInMonth(2026, widget.monthIndex);
    return ListenableBuilder(
      listenable: DataService(),
      builder: (context, child) {
        bool isUnlocked = AuthService().isUnlocked;
        double totalRevenue = DataService().getTotalRevenueForMonth(2026, widget.monthIndex);
        int totalClients = DataService().getCountForMonth(2026, widget.monthIndex);
        double totalDues = DataService().getTotalDuesForMonth(2026, widget.monthIndex);
        int totalRecordings = DataService().getRecordingsForMonth(2026, widget.monthIndex).length;

        return Scaffold(
          backgroundColor: AppTheme.labsBlack,
      body: Stack(
        children: [
          Positioned(top: -100, left: -100, child: RepaintBoundary(child: _buildBlob(AppTheme.labsGreen))),
          Positioned(bottom: -100, right: -100, child: RepaintBoundary(child: _buildBlob(AppTheme.labsBlue))),

          SafeArea(
            child: Column(
              children: [
                // Branding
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
                      Text("${_getMonthName(widget.monthIndex)} 2026", style: GoogleFonts.spaceGrotesk(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                      const Spacer(),
                      GestureDetector(
                        onTap: isUnlocked ? () => setState(() => AuthService().lock()) : _showPasswordDialog,
                        child: GlassContainer(
                          padding: const EdgeInsets.all(12),
                          borderRadius: BorderRadius.circular(12),
                          child: Icon(isUnlocked ? Icons.lock_open : Icons.lock, color: isUnlocked ? AppTheme.labsGreen : Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                // Stats Grid
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                        children: [
                            Row(
                                children: [
                                    Expanded(
                                        child: _buildStatCard(
                                            "Month Clients",
                                            totalClients.toString(),
                                            Icons.people_outline,
                                            AppTheme.labsBlue
                                        )
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: _buildStatCard(
                                            "Recordings",
                                            totalRecordings.toString(),
                                            Icons.videocam_outlined,
                                            AppTheme.labsYellow,
                                            onTap: () {
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) => MonthlyRecordingsListScreen(
                                                            year: 2026,
                                                            month: widget.monthIndex,
                                                            monthName: _getMonthName(widget.monthIndex)
                                                        )
                                                    )
                                                );
                                            }
                                        )
                                    ),
                                ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                                children: [
                                    Expanded(
                                        child: isUnlocked 
                                        ? _buildStatCard(
                                            "Revenue",
                                            "₹${totalRevenue.toInt()}",
                                            Icons.account_balance_wallet_outlined,
                                            AppTheme.labsGreen
                                        )
                                        : ImageFiltered(
                                            imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                            child: _buildStatCard(
                                                "Revenue",
                                                "₹${totalRevenue.toInt()}",
                                                Icons.account_balance_wallet_outlined,
                                                AppTheme.labsGreen
                                            ),
                                        )
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: isUnlocked
                                        ? _buildStatCard(
                                            "Month Dues",
                                            "₹${totalDues.toInt()}",
                                            Icons.money_off_csred_outlined,
                                            AppTheme.labsRed,
                                            onTap: () {
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) => MonthlyPendingListScreen(
                                                            year: 2026,
                                                            month: widget.monthIndex,
                                                            monthName: _getMonthName(widget.monthIndex)
                                                        )
                                                    )
                                                );
                                            }
                                        )
                                        : ImageFiltered(
                                            imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                            child: _buildStatCard(
                                                "Month Dues",
                                                "₹${totalDues.toInt()}",
                                                Icons.money_off_csred_outlined,
                                                AppTheme.labsRed,
                                            ),
                                        )
                                    ),
                                ],
                            ),
                        ],
                    ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3, 
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: daysInMonth,
                    itemBuilder: (context, index) {
                      int day = index + 1;
                      int clientCount = DataService().getCountForDay(2026, widget.monthIndex, day);
                      
                      // Calculate Day Name
                      DateTime date = DateTime(2026, widget.monthIndex, day);
                      String dayName = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][date.weekday - 1];

                      return GestureDetector(
                        onTap: () async {
                           await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => DayClientListScreen(year: 2026, month: widget.monthIndex, day: day)),
                          );
                          setState(() {});
                        },
                        child: GlassContainer(
                          opacity: clientCount > 0 ? 0.2 : 0.1,
                          border: clientCount > 0 
                            ? Border.all(color: AppTheme.labsBlue.withOpacity(0.5)) 
                            : null,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(dayName.toUpperCase(), style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[500])),
                              const SizedBox(height: 4),
                              Text("$day", style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                              if (clientCount > 0) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.labsBlue.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text("$clientCount", style: const TextStyle(fontSize: 12, color: AppTheme.labsBlue, fontWeight: FontWeight.bold)),
                                )
                              ]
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

  Widget _buildBlob(Color color) {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.15)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
        child: Container(color: Colors.transparent),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value, style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    return ["January", "February", "March", "April", "May", "June", 
            "July", "August", "September", "October", "November", "December"][month - 1];
  }
}
