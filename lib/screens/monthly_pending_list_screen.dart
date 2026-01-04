import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:infinity_studio_client/models/data_model.dart';
import 'package:infinity_studio_client/theme/app_theme.dart';
import 'package:infinity_studio_client/widgets/glass_container.dart';
import 'package:infinity_studio_client/screens/client_details_view_screen.dart';

class MonthlyPendingListScreen extends StatelessWidget {
  final int year;
  final int month;
  final String monthName;

  const MonthlyPendingListScreen({
    super.key, 
    required this.year, 
    required this.month, 
    required this.monthName
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.labsBlack,
      body: Consumer<DataService>(
        builder: (context, dataService, child) {
          final pendingClients = dataService.getPendingClientsForMonth(year, month);
          
          return Stack(
            children: [
              Positioned(top: -100, right: -100, child: _buildBlob(Colors.orange)),
              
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
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Pending Clients", style: AppTheme.h2),
                              Text("$monthName $year", style: AppTheme.bodySmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    Expanded(
                      child: pendingClients.isEmpty
                        ? Center(child: Text("No pending clients for this month.", style: AppTheme.bodyMedium.copyWith(color: Colors.grey)))
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.all(16),
                            itemCount: pendingClients.length,
                            itemBuilder: (context, index) {
                              final client = pendingClients[index];
                              return RepaintBoundary(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: GestureDetector(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => ClientDetailsViewScreen(client: client)),
                                    ),
                                    child: GlassContainer(
                                      padding: const EdgeInsets.all(16),
                                      borderRadius: BorderRadius.circular(16),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: Colors.orange.withOpacity(0.1),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.pending_actions, color: Colors.orange, size: 20),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(client.name, style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                                                Text(client.serviceType, style: AppTheme.bodySmall),
                                              ],
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text("${client.date.day}/${client.date.month}", style: AppTheme.labelBold.copyWith(color: AppTheme.labsBlue)),
                                              Text("₹${client.amountRemaining.toInt()}", style: AppTheme.labelBold.copyWith(color: AppTheme.labsRed, fontSize: 11)),
                                            ],
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(Icons.chevron_right, color: Colors.grey),
                                        ],
                                      ),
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
