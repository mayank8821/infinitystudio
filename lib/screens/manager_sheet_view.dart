import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:infinity_studio_client/models/data_model.dart';
import 'package:infinity_studio_client/theme/app_theme.dart';
import 'package:infinity_studio_client/widgets/glass_container.dart';
import 'package:infinity_studio_client/screens/client_details_view_screen.dart';

class ManagerSheetView extends StatelessWidget {
  const ManagerSheetView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.labsBlack,
      body: Consumer<DataService>(
        builder: (context, dataService, child) {
          final allClients = dataService.getAllClients();
          final sortedClients = [...allClients];
          sortedClients.sort((a, b) => b.date.compareTo(a.date));

          return Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: GlassContainer(
                              padding: const EdgeInsets.all(12),
                              borderRadius: BorderRadius.circular(12),
                              child: const Icon(Icons.arrow_back, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text("Manager Hub", style: AppTheme.h2),
                          const Spacer(),
                          const Icon(Icons.cloud_done, color: AppTheme.labsGreen, size: 20),
                        ],
                      ),
                    ),
                    
                    // Table Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.labsCard.withOpacity(0.5),
                        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.1))),
                      ),
                      child: Row(
                        children: [
                          _buildHeaderCell("Date", 60),
                          _buildHeaderCell("Name", 120),
                          _buildHeaderCell("Service", 100),
                          _buildHeaderCell("Paid", 60),
                          _buildHeaderCell("Due", 60),
                          _buildHeaderCell("Status", 80),
                        ],
                      ),
                    ),

                    Expanded(
                      child: sortedClients.isEmpty 
                        ? Center(child: Text("No clients recorded yet.", style: AppTheme.bodyMedium.copyWith(color: Colors.grey)))
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: sortedClients.length,
                            itemBuilder: (context, index) {
                              final client = sortedClients[index];
                              return RepaintBoundary(
                                child: InkWell(
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ClientDetailsViewScreen(client: client))),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
                                    ),
                                    child: Row(
                                      children: [
                                        _buildDataCell("${client.date.day}/${client.date.month}", 60, color: Colors.grey[400]),
                                        _buildDataCell(client.name, 120, fontWeight: FontWeight.w600),
                                        _buildDataCell(client.serviceType, 100, color: Colors.grey[500], fontSize: 13),
                                        _buildDataCell("₹${client.amountPaid.toInt()}", 60, color: AppTheme.labsGreen),
                                        _buildDataCell("₹${client.amountRemaining.toInt()}", 60, color: AppTheme.labsRed),
                                        SizedBox(
                                          width: 80,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(client.status).withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(color: _getStatusColor(client.status).withOpacity(0.3))
                                            ),
                                            child: Text(
                                              client.status, 
                                              style: AppTheme.labelBold.copyWith(fontSize: 9, color: _getStatusColor(client.status)),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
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
          );
        },
      ),
    );
  }

  Widget _buildHeaderCell(String text, double width) {
    return SizedBox(
      width: width,
      child: Text(text, style: AppTheme.labelBold.copyWith(color: Colors.white)),
    );
  }

  Widget _buildDataCell(String text, double width, {Color? color, double? fontSize, FontWeight? fontWeight}) {
    return SizedBox(
      width: width,
      child: Text(
        text, 
        style: AppTheme.bodySmall.copyWith(
          color: color ?? Colors.white, 
          fontSize: fontSize ?? 12,
          fontWeight: fontWeight ?? FontWeight.normal,
        ),
        overflow: TextOverflow.ellipsis,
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
}
