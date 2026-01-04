import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:infinity_studio_client/models/data_model.dart';
import 'package:infinity_studio_client/theme/app_theme.dart';
import 'package:infinity_studio_client/widgets/glass_container.dart';
import 'package:infinity_studio_client/screens/client_details_view_screen.dart';

class MonthlyRecordingsListScreen extends StatelessWidget {
  final int year;
  final int month;
  final String monthName;

  const MonthlyRecordingsListScreen({
    super.key,
    required this.year,
    required this.month,
    required this.monthName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.labsBlack,
      body: Consumer<DataService>(
        builder: (context, dataService, child) {
          final recordings = dataService.getRecordingsForMonth(year, month);
          recordings.sort((a, b) => a.recordingDate!.compareTo(b.recordingDate!));

          return Stack(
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
                              Text("Scheduled", style: AppTheme.bodySmall),
                              Text("Recordings - $monthName", style: AppTheme.h2),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: recordings.isEmpty
                          ? Center(child: Text("No recordings scheduled", style: AppTheme.bodyMedium.copyWith(color: Colors.grey)))
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.all(16),
                              itemCount: recordings.length,
                              itemBuilder: (context, index) {
                                final client = recordings[index];
                                return RepaintBoundary(
                                  child: GestureDetector(
                                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ClientDetailsViewScreen(client: client))),
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: GlassContainer(
                                        padding: const EdgeInsets.all(16),
                                        borderRadius: BorderRadius.circular(16),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 50,
                                              height: 50,
                                              decoration: BoxDecoration(color: AppTheme.labsYellow.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                              child: Center(
                                                  child: Text(
                                                      client.recordingDate!.day.toString(),
                                                      style: AppTheme.h2.copyWith(color: AppTheme.labsYellow)
                                                  )
                                              ),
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
