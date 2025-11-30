import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/complaint_detail_cubit.dart';
import '../../logic/complaint_detail_states.dart';

class NotesSection extends StatelessWidget {
  final ComplaintDetailCubit cubit;
  

  const NotesSection({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ComplaintDetailCubit, ComplaintDetailState>(
      builder: (context, state) {
        if (state is ComplaintDetailLoaded) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ملاحظات داخلية',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  if (state.internalNotes.isEmpty)
                    const Text('لا توجد ملاحظات بعد'),
                  
                  ...state.internalNotes.map((note) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(note),
                    );
                  }),
                ],
              ),
            ),
          );
        }
        return const SizedBox();
      },
    );
  }
}
