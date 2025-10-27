import 'package:flutter/material.dart';
import 'package:DPS/services/admin_dashboard_service.dart';

class AdminStudentsOnLeaveTodayScreen extends StatefulWidget {
  const AdminStudentsOnLeaveTodayScreen({super.key});

  @override
  State<AdminStudentsOnLeaveTodayScreen> createState() => _AdminStudentsOnLeaveTodayScreenState();
}

class _AdminStudentsOnLeaveTodayScreenState extends State<AdminStudentsOnLeaveTodayScreen> {
  bool _loading = true;
  StudentLeaveTodayResponse _data = const StudentLeaveTodayResponse(leavesToday: [], leaveCount: 0);

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final res = await AdminDashboardService.getStudentsOnLeaveToday();
    if (!mounted) return;
    setState(() {
      _data = res;
      _loading = false;
    });
  }

  String _fmt(String raw) {
    try {
      final d = DateTime.parse(raw);
      final String dd = d.day.toString().padLeft(2, '0');
      final String mm = d.month.toString().padLeft(2, '0');
      final String yyyy = d.year.toString();
      return '$dd/$mm/$yyyy';
    } catch (_) {
      return raw;
    }
  }

  String _range(StudentLeaveTodayItem item) {
    final String start = _fmt(item.fromDate);
    final String end = _fmt(item.toDate);
    return 'From $start to $end';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaves Today'),
      ),
      body: RefreshIndicator(
        onRefresh: _fetch,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _data.leavesToday.isEmpty
                ? const _Empty()
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: _data.leavesToday.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = _data.leavesToday[index];
                      final int days = item.durationDays;
                      final Color badgeBg = days <= 1
                          ? const Color(0xFFE9F9F4) // green tint
                          : (days <= 3
                              ? const Color(0xFFFFF9E8) // yellow tint
                              : const Color(0xFFFFEFED)); // red tint
                      final Color badgeText = days <= 1
                          ? const Color(0xFF10B981)
                          : (days <= 3
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFFEF4444));

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFF1F5F9), width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha:0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C5CE7).withValues(alpha:0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.event_busy_rounded, color: Color(0xFF6C5CE7), size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.studentName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color: Color(0xFF1E293B),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: badgeBg,
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          days == 1 ? '1 day' : '$days days',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: badgeText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.calendar_month_outlined, size: 14, color: Color(0xFF94A3B8)),
                                      const SizedBox(width: 6),
                                      Text(
                                        _range(item),
                                        style: const TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_available_outlined,
                size: 40,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'No students on leave today',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


