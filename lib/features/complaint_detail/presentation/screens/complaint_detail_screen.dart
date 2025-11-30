import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:governmentcomplaint/features/complaint_detail/data/repository/complaint_repository.dart';
import '../../../../components/dashboard_layout.dart';
import '../../data/models/complaint.dart';
import '../../logic/complaint_detail_cubit.dart';
import '../../logic/complaint_detail_states.dart';
import '../components/action_buttons.dart';
import '../components/attachments_card.dart';
import '../components/citizen_info_card.dart';
import '../components/complaint_info_card.dart';
import '../components/header_section.dart';
import '../components/notes_section.dart';
import '../components/timeline_widget.dart';

class ComplaintDetailScreen extends StatefulWidget {
  final Complaint complaint;

  const ComplaintDetailScreen({super.key, required this.complaint});

  @override
  State<ComplaintDetailScreen> createState() => _ComplaintDetailScreenState();
}

class _ComplaintDetailScreenState extends State<ComplaintDetailScreen> {
  late ComplaintDetailCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = ComplaintDetailCubit(const ComplaintRepository())
      ..loadComplaintDetails(widget.complaint.id,
          existingComplaint: widget.complaint);
  }

  @override
  void dispose() {
    // إلغاء قفل الشكوى عند إغلاق الشاشة
    _cubit.unlockComplaint(widget.complaint.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (didPop) {
        if (didPop) {
          // إلغاء قفل الشكوى عند الرجوع
          _cubit.unlockComplaint(widget.complaint.id);
        }
      },
      child: BlocProvider.value(
        value: _cubit,
        child: BlocBuilder<ComplaintDetailCubit, ComplaintDetailState>(
        builder: (context, state) {
          if (state is ComplaintDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ComplaintDetailError) {
            return Center(child: Text(state.message));
          }

          if (state is ComplaintDetailLoaded) {
            return DashboardLayout(
              selectedMenu: 'complaints',
              onMenuSelect: (key) {
                // إلغاء القفل قبل الإغلاق
                _cubit.unlockComplaint(widget.complaint.id);
                Navigator.pop(context);
              },
              content: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeaderSection(complaint: state.complaint),
                    const SizedBox(height: 16),
                    CitizenInfoCard(complaint: state.complaint),
                    const SizedBox(height: 16),
                    ComplaintInfoCard(complaint: state.complaint),
                    const SizedBox(height: 16),
                    AttachmentsCard(complaint: state.complaint),
                    const SizedBox(height: 16),
                    ActionButtons(
                      complaint: state.complaint,
                      cubit: context.read<ComplaintDetailCubit>(),
                    ),
                    const SizedBox(height: 16),
                    TimelineWidget(timeline: state.timeline),
                    const SizedBox(height: 16),
                    NotesSection(
                      cubit: context.read<ComplaintDetailCubit>(),
                    ),
                  ],
                ),
              ),
            );
          }

          return const SizedBox(); // Default
        },
      ),
      ),
    );
  }
}
