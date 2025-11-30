import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../components/dashboard_layout.dart';
import '../../../complaint_detail/data/models/complaint.dart';
import '../../logic/complaints_list_cubit.dart';
import '../../logic/complaints_list_states.dart';
import '../components/complaints_filter.dart';
import '../components/complaints_table.dart';
import '../../../complaint_detail/presentation/screens/complaint_detail_screen.dart';
import '../../../overview/presentation/screens/overview_screen.dart';

class ComplaintsListScreen extends StatefulWidget {
  final String? employeeId; 

  const ComplaintsListScreen({super.key, this.employeeId});

  @override
  State<ComplaintsListScreen> createState() => _ComplaintsListScreenState();
}

class _ComplaintsListScreenState extends State<ComplaintsListScreen> {
  String searchQuery = '';
  String selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    // جلب الشكاوى عند تحميل الشاشة
    context.read<ComplaintsListCubit>().fetchComplaints(
          employeeId: widget.employeeId,
        );
  }

  @override
  Widget build(BuildContext context) {
    return DashboardLayout(
      selectedMenu: 'complaints',
      onMenuSelect: (key) {
        if (key == 'overview') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const OverviewScreen(),
            ),
          );
        }
      },
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilters(),
          const SizedBox(height: 12),
          Expanded(child: _buildComplaintsTable()),
        ],
      ),
    );
  }

  // هي تبع الفلترة والبحث
  _buildFilters() => ComplaintsFilter(
        selectedStatus: selectedStatus,
        onSearchChanged: (val) {
          setState(() => searchQuery = val);
        },
        onStatusChanged: (val) {
          setState(() => selectedStatus = val);
        },
      );

  
  // جدول الشكاوى
  Widget _buildComplaintsTable() {
    return BlocBuilder<ComplaintsListCubit, ComplaintsListState>(
      builder: (context, state) {
        if (state is ComplaintsListLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ComplaintsListError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[300],
                ),
                const SizedBox(height: 16),
                Text(
                  'حدث خطأ',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<ComplaintsListCubit>().fetchComplaints(
                          employeeId: widget.employeeId,
                        );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }

        if (state is ComplaintsListLoaded) {
          // تصفية حسب البحث والحالة
          List<Complaint> list = state.complaints.where((c) {
            final matchesSearch = searchQuery.isEmpty ||
                c.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
                c.citizenName.toLowerCase().contains(searchQuery.toLowerCase());

            final matchesStatus =
                selectedStatus == 'all' || c.status == selectedStatus;

            return matchesSearch && matchesStatus;
          }).toList();

          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد شكاوى',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ComplaintsListCubit>().fetchComplaints(
                    employeeId: widget.employeeId,
                  );
            },
            child: ComplaintsTable(
              complaints: list,
              onOpenDetails: (complaint) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ComplaintDetailScreen(complaint: complaint),
                  ),
                );
              },
            ),
          );
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
