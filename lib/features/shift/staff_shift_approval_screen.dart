import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../models/shift_model.dart';
import '../../repositories/shift_repository.dart';
import './batch_approval_screen.dart';

class StaffShiftApprovalScreen extends StatefulWidget {
  final User staffUser;

  const StaffShiftApprovalScreen({super.key, required this.staffUser});

  @override
  State<StaffShiftApprovalScreen> createState() =>
      _StaffShiftApprovalScreenState();
}

class _StaffShiftApprovalScreenState extends State<StaffShiftApprovalScreen> {
  final _shiftRepo = ShiftRepository();
  List<Shift> _actionableShifts = [];
  final Set<String> _selectedShiftIds = {};

  @override
  void initState() {
    super.initState();
    _loadShifts();
  }

  void _loadShifts() {
    setState(() {
      _actionableShifts = _shiftRepo.getActionableShiftsByUserId(
        widget.staffUser.id,
      );
      _selectedShiftIds.clear(); // Clear selection on reload
    });
  }

  void _toggleSelection(String shiftId) {
    setState(() {
      if (_selectedShiftIds.contains(shiftId)) {
        _selectedShiftIds.remove(shiftId);
      } else {
        _selectedShiftIds.add(shiftId);
      }
    });
  }

  void _approveSingle(Shift shift) {
    _shiftRepo.updateStatus(shift.id, ShiftStatus.approved);
    _loadShifts();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('承認しました')));
  }

  void _goToBatchApproval() async {
    final selectedShifts = _actionableShifts
        .where((s) => _selectedShiftIds.contains(s.id))
        .toList();
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            BatchApprovalScreen(selectedShifts: selectedShifts),
      ),
    );

    if (result == true) {
      _loadShifts();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('一括承認が完了しました')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.staffUser.name}のシフト確認')),
      body: Column(
        children: [
          if (_actionableShifts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${_selectedShiftIds.length}件選択中'),
                  ElevatedButton(
                    onPressed: _selectedShiftIds.isNotEmpty
                        ? _goToBatchApproval
                        : null,
                    child: const Text('選択したシフトを承認'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _actionableShifts.isEmpty
                ? const Center(child: Text('承認待ちのシフトはありません'))
                : ListView.builder(
                    itemCount: _actionableShifts.length,
                    itemBuilder: (context, index) {
                      final shift = _actionableShifts[index];
                      final isChangeRequest =
                          shift.status == ShiftStatus.changeRequested;
                      final isSelected = _selectedShiftIds.contains(shift.id);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        color: isSelected ? Colors.green[50] : null,
                        child: ListTile(
                          leading: Checkbox(
                            value: isSelected,
                            onChanged: (val) => _toggleSelection(shift.id),
                          ),
                          title: Row(
                            children: [
                              Text(
                                DateFormat(
                                  'MM/dd (E)',
                                  'ja',
                                ).format(shift.startTime),
                              ),
                              if (isChangeRequest)
                                Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.purple,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    '変更依頼',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Text(
                            '${DateFormat('HH:mm').format(shift.startTime)} - ${DateFormat('HH:mm').format(shift.endTime)}',
                          ),
                          trailing: TextButton(
                            onPressed: () => _approveSingle(shift),
                            child: const Text('承認'),
                          ),
                          onTap: () => _toggleSelection(shift.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
