import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../components/stat_card.dart';
import '../components/complaint_card.dart';
import '../../../../services/api_service.dart';
import '../../../complaint_detail/data/models/complaint.dart';
import '../../../../components/dashboard_layout.dart';
import '../../../complaint_list/presentation/screens/complaints_list_screen.dart';
import '../../../complaint_list/logic/complaints_list_cubit.dart';
import '../../../complaint_detail/presentation/screens/complaint_detail_screen.dart';
import '../../../complaint_detail/data/repository/complaint_repository.dart';
import '../../../complaint_detail/logic/complaint_detail_cubit.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  late Future<List<Complaint>> _complaintsFuture;
  late Future<Map<String, int>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
   
    _complaintsFuture = ApiService.getAllComplaints();

    _statsFuture = _complaintsFuture.then((complaints) {
      return _calculateStats(complaints);
    });
  }


  Map<String, int> _calculateStats(List<Complaint> complaints) {
    int open = 0;
    int inProgress = 0;
    int resolved = 0;
    int totalDays = 0;
    int resolvedCount = 0;

    for (var complaint in complaints) {
      switch (complaint.status) {
        case 'new':
          open++;
          break;
        case 'in_progress':
          inProgress++;
          break;
        case 'resolved':
          resolved++;
         
          final days = DateTime.now().difference(complaint.createdAt).inDays;
          totalDays += days;
          resolvedCount++;
          break;
      }
    }


    final avgDays = resolvedCount > 0 ? (totalDays / resolvedCount).round() : 0;

    return {
      'open': open,
      'in_progress': inProgress,
      'resolved': resolved,
      'avg_days': avgDays,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return DashboardLayout(
      selectedMenu: 'overview',
      onMenuSelect: (key) {
        if (key == 'complaints') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (context) => ComplaintsListCubit(),
                child: const ComplaintsListScreen(),
              ),
            ),
          );
        } else if (key == 'overview') {
          
        }
        
      },
      content: Column(
        children: [
       
          FutureBuilder<Map<String, int>>(
            future: _statsFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SizedBox(
                  height: 96,
                  child: Center(child: CircularProgressIndicator.adaptive()),
                );
              }
              final stats = snapshot.data!;
              return GridView.count(
                crossAxisCount: isWide ? 4 : 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                shrinkWrap: true,
                childAspectRatio: 2.4,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  StatCard(
                      title: 'الشكاوى المفتوحة',
                      value: '${stats['open']}',
                      icon: Icons.report_problem),
                  StatCard(
                      title: 'قيد المعالجة',
                      value: '${stats['in_progress']}',
                      icon: Icons.work),
                  StatCard(
                      title: 'المنجزة',
                      value: '${stats['resolved']}',
                      icon: Icons.check_circle),
                  StatCard(
                      title: 'متوسط أيام الحل',
                      value: '${stats['avg_days']}',
                      icon: Icons.timelapse),
                ],
              );
            },
          ),

          const SizedBox(height: 18),

          // رأس قائمة الشكاوى
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('آخر الشكاوى',
                  style: Theme.of(context).textTheme.titleLarge),
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (context) => ComplaintsListCubit(),
                        child: const ComplaintsListScreen(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.list),
                label: const Text('عرض الكل'),
              )
            ],
          ),

          const SizedBox(height: 8),

          // قائمة الشكاوى
          Expanded(
            child: FutureBuilder<List<Complaint>>(
              future: _complaintsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator.adaptive());
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('خطأ عند جلب الشكاوى'));
                }
                final list = snapshot.data!;
                if (list.isEmpty) {
                  return const Center(child: Text('لا توجد شكاوى حالياً'));
                }
                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final c = list[i];
                    return ComplaintCard(
                      complaint: c,
                      onOpen: () {
                        // فتح شاشة التفاصيل الكاملة
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) => ComplaintDetailCubit(
                                const ComplaintRepository(),
                              )..loadComplaintDetails(c.id, existingComplaint: c),
                              child: ComplaintDetailScreen(complaint: c),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
