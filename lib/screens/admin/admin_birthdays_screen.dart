import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:DPS/services/admin_birthdays_service.dart';

class AdminBirthdaysScreen extends StatefulWidget {
  const AdminBirthdaysScreen({super.key});

  @override
  State<AdminBirthdaysScreen> createState() => _AdminBirthdaysScreenState();
}

class _AdminBirthdaysScreenState extends State<AdminBirthdaysScreen> {
  List<StudentBirthday> _all = [];
  List<StudentBirthday> _filtered = [];
  bool _isLoading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final items = await AdminBirthdaysService.fetchUpcomingBirthdays();
    items.sort((a, b) => a.nextBirthdayDate().compareTo(b.nextBirthdayDate()));
    setState(() {
      _all = items;
      _applyFilter();
      _isLoading = false;
    });
  }

  void _applyFilter() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      _filtered = List.of(_all);
    } else {
      _filtered = _all.where((e) => e.name.toLowerCase().contains(q)).toList();
    }
  }

  Map<String, List<StudentBirthday>> _groupByDate(List<StudentBirthday> list) {
    final Map<String, List<StudentBirthday>> grouped = {};
    for (final item in list) {
      final d = item.nextBirthdayDate();
      final key = _formatHeaderDate(d);
      grouped.putIfAbsent(key, () => []).add(item);
    }
    return grouped;
  }

  String _formatHeaderDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(d.year, d.month, d.day);
    if (that == today) return 'Today';
    if (that == today.add(const Duration(days: 1))) return 'Tomorrow';
    return '${_weekday(d.weekday)}, ${d.day} ${_month(d.month)}';
  }

  String _weekday(int w) {
    const names = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return names[(w - 1).clamp(0, 6)];
  }

  String _month(int m) {
    const names = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return names[(m - 1).clamp(0, 11)];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Upcoming Birthdays', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D3748))),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF2D3748)),
        elevation: 0,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: const Color(0xFF6C5CE7),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    _buildHeroHeader(),
                    _buildSearchBar(),
                    const SizedBox(height: 10),

                    const SizedBox(height: 8),
                    Expanded(child: _buildList()),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader() {
    final now = DateTime.now();
    final end = now.add(const Duration(days: 7));
    String fmt(DateTime d) => '${d.day.toString().padLeft(2,'0')} ${_month(d.month)}';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFA7C3), Color(0xFFFFD580), Color(0xFFB9E6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha:0.08), blurRadius: 16, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha:0.9),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('🎈', style: TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Birthday Week', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1F2937), fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  '${fmt(now)} - ${fmt(end)}',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _pill('${_all.length} total', const Color(0xFF6C5CE7)),
                    const SizedBox(width: 8),
                    _pill('Have fun! 🎉', const Color(0xFFE17055)),
                  ],
                )
              ],
            ),
          ),
          const Text('🎂', style: TextStyle(fontSize: 26)),
        ],
      ),
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: const Color(0xFF6C5CE7).withValues(alpha:0.06), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Color(0xFF64748B)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search student by name',
                border: InputBorder.none,
              ),
              onChanged: (val) {
                setState(() {
                  _query = val;
                  _applyFilter();
                });
              },
            ),
          ),
          if (_query.isNotEmpty)
            IconButton(
              tooltip: 'Clear',
              onPressed: () {
                setState(() {
                  _query = '';
                  _applyFilter();
                });
              },
              icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8), size: 20),
            )
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.cake_outlined, size: 48, color: Color(0xFFCBD5E1)),
            SizedBox(height: 10),
            Text('No birthdays in the next 7 days', style: TextStyle(color: Color(0xFF64748B))),
          ],
        ),
      );
    }

    final grouped = _groupByDate(_filtered);
    final keys = grouped.keys.toList();
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: ListView.builder(
        key: ValueKey(_query)
        ,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: keys.length,
        itemBuilder: (context, index) {
          final header = keys[index];
          final items = grouped[header]!..sort((a, b) => a.name.compareTo(b.name));
          return _groupSection(header, items!);
        },
      ),
    );
  }

  Widget _groupSection(String header, List<StudentBirthday> items) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha:0.05), blurRadius: 16, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF3C4), Color(0xFFFFE3E3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                const Text('🎉', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text(
                  header,
                  style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF374151)),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C5CE7).withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${items.length} ${items.length == 1 ? 'student' : 'students'}',
                    style: const TextStyle(color: Color(0xFF6C5CE7), fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                )
              ],
            ),
          ),
          ...List.generate(items.length, (i) => _animatedBirthdayTile(items[i], i)),
        ],
      ),
    );
  }

  Widget _animatedBirthdayTile(StudentBirthday item, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 250 + (index * 40).clamp(0, 240)),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: child,
          ),
        );
      },
      child: _birthdayTile(item),
    );
  }

  Widget _birthdayTile(StudentBirthday item) {
    final nb = item.nextBirthdayDate();
    final dayMonth = '${nb.day.toString().padLeft(2,'0')} ${_month(nb.month)}';
    final initials = _initials(item.name);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFF1F5F9), width: 1),
        ),
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFC1D6), Color(0xFFB8E6FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Center(
                      child: Text(initials, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF374151))),
                    ),
                  ),
                ),
              ),
              const Positioned(
                right: -4,
                bottom: -2,
                child: Text('🎂', style: TextStyle(fontSize: 16)),
              )
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _miniChip(dayMonth, const Color(0xFF6C5CE7)),
                    const SizedBox(width: 6),
                    _miniChip('Turns ${item.turningAge}', const Color(0xFFE17055)),
                  ],
                )
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy birthday wish',
            onPressed: () => _copyWish(item),
            icon: const Text('🎁', style: TextStyle(fontSize: 20)),
          )
        ],
      ),
    );
  }



  Widget _miniChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11)),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final s = parts.first;
      return s.isEmpty ? '?' : s[0].toUpperCase();
    }
    return (parts[0].isNotEmpty ? parts[0][0].toUpperCase() : '') + (parts[1].isNotEmpty ? parts[1][0].toUpperCase() : '');
  }

  Future<void> _copyWish(StudentBirthday item) async {
    final nb = item.nextBirthdayDate();
    final message = 'Happy Birthday, ${item.name}! 🎉🎂 \nWishing you a day full of smiles ☺️';
    await Clipboard.setData(ClipboardData(text: message));
    HapticFeedback.lightImpact();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Birthday wish copied! 🎈')),
    );
  }
}


