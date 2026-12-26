import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/schedule_item.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';
import '../theme/navy_theme.dart';
import '../widgets/navy_widgets.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyState>();
    final uid = context.select<AuthState, String?>((a) => a.user?.uid);
    final selectedDay = study.selectedDay;
    final daySchedules = study.schedulesForDay(selectedDay);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Horizontal Navy Day Selector Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            color: NavyColors.midnightNavy,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ScheduleItem.validDays.map((day) {
                  final active = day == selectedDay;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: active,
                      selectedColor: NavyColors.amberGold,
                      backgroundColor: NavyColors.royalNavy,
                      side: BorderSide.none,
                      label: Text(
                        day,
                        style: TextStyle(
                          color: active
                              ? NavyColors.midnightNavy
                              : Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onSelected: (_) => study.setSelectedDay(day),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: daySchedules.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      EmptyStateCard(
                        icon: Icons.event_available_rounded,
                        title: 'Tidak Ada Kuliah Hari $selectedDay',
                        subtitle:
                            'Tambahkan jadwal mata kuliah agar tersimpan di SQLite dan tetap tampil saat offline.',
                        action: FilledButton.icon(
                          onPressed: () => _openScheduleForm(
                            context,
                            initialDay: selectedDay,
                            uid: uid,
                          ),
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Jadwal'),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    itemCount: daySchedules.length,
                    itemBuilder: (context, index) {
                      final item = daySchedules[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: IntrinsicHeight(
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                decoration: const BoxDecoration(
                                  color: NavyColors.deepNavy,
                                  borderRadius: BorderRadius.horizontal(
                                    left: Radius.circular(18),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: NavyColors.deepNavy
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              item.timeSlot,
                                              style: TextStyle(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          Icon(
                                            item.isSynced
                                                ? Icons.cloud_done_outlined
                                                : Icons.cloud_off_outlined,
                                            size: 16,
                                            color: item.isSynced
                                                ? NavyColors.emeraldDone
                                                : NavyColors.slateBlue,
                                          ),
                                          PopupMenuButton<String>(
                                            onSelected: (action) {
                                              if (action == 'edit') {
                                                _openScheduleForm(
                                                  context,
                                                  existing: item,
                                                  initialDay: item.day,
                                                  uid: uid,
                                                );
                                              } else if (action == 'delete') {
                                                context
                                                    .read<StudyState>()
                                                    .deleteSchedule(
                                                      item.id,
                                                      uid: uid,
                                                    );
                                              }
                                            },
                                            itemBuilder: (_) => const [
                                              PopupMenuItem(
                                                value: 'edit',
                                                child: Text('Ubah'),
                                              ),
                                              PopupMenuItem(
                                                value: 'delete',
                                                child: Text('Hapus'),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.course,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 12,
                                        runSpacing: 4,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.room_outlined,
                                                size: 15,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                item.room,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (item.lecturer.isNotEmpty)
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.person_outline_rounded,
                                                  size: 15,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  item.lecturer,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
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
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-schedule',
        onPressed: () =>
            _openScheduleForm(context, initialDay: selectedDay, uid: uid),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Jadwal'),
      ),
    );
  }

  Future<void> _openScheduleForm(
    BuildContext context, {
    ScheduleItem? existing,
    required String initialDay,
    String? uid,
  }) async {
    final formKey = GlobalKey<FormState>();
    final courseCtrl = TextEditingController(text: existing?.course ?? '');
    final timeCtrl = TextEditingController(
      text: existing?.timeSlot ?? '08:00 - 09:40',
    );
    final roomCtrl = TextEditingController(text: existing?.room ?? '');
    final lecturerCtrl = TextEditingController(text: existing?.lecturer ?? '');
    String selectedDay = existing?.day ?? initialDay;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        existing == null
                            ? 'Tambah Jadwal Kuliah'
                            : 'Ubah Jadwal Kuliah',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: courseCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Mata Kuliah',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Mata kuliah wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedDay,
                        decoration: const InputDecoration(labelText: 'Hari'),
                        items: ScheduleItem.validDays
                            .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedDay = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: timeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Jam (contoh: 08:00 - 09:40)',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Jam kuliah wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: roomCtrl,
                        decoration: const InputDecoration(labelText: 'Ruang'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Ruang wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: lecturerCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Dosen Pengampu (opsional)',
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final item = ScheduleItem(
                            id:
                                existing?.id ??
                                'sch-${DateTime.now().millisecondsSinceEpoch}',
                            course: courseCtrl.text.trim(),
                            day: selectedDay,
                            timeSlot: timeCtrl.text.trim(),
                            room: roomCtrl.text.trim(),
                            lecturer: lecturerCtrl.text.trim(),
                          );
                          await context.read<StudyState>().saveSchedule(
                            item,
                            uid: uid,
                          );
                          if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                        },
                        child: const Text('Simpan Jadwal'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
