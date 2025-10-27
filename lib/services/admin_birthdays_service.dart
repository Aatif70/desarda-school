import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:DPS/constants/api_constants.dart';

class AdminBirthdaysService {
  static Future<List<StudentBirthday>> fetchUpcomingBirthdays() async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.studentBirthdays}');
      final response = await http.get(url, headers: {
        'Accept': 'application/json',
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        if (jsonData['success'] == true && jsonData['data'] is List) {
          final List<dynamic> data = jsonData['data'];
          return data
              .map((e) => StudentBirthday.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}

class StudentBirthday {
  final int studentId;
  final String name;
  final DateTime dob;

  const StudentBirthday({
    required this.studentId,
    required this.name,
    required this.dob,
  });

  factory StudentBirthday.fromJson(Map<String, dynamic> json) {
    return StudentBirthday(
      studentId: int.tryParse((json['StudentId'] ?? '0').toString()) ?? 0,
      name: (json['Name'] ?? '').toString().trim(),
      dob: DateTime.tryParse((json['DOB'] ?? '').toString()) ?? DateTime(1970, 1, 1),
    );
  }

  int get turningAge {
    final now = DateTime.now();
    int age = now.year - dob.year;
    final thisYearBirthday = DateTime(now.year, dob.month, dob.day);
    if (thisYearBirthday.isAfter(now)) {
      age = age;
    }
    return age;
  }

  DateTime nextBirthdayDate() {
    final now = DateTime.now();
    DateTime next = DateTime(now.year, dob.month, dob.day);
    if (next.isBefore(DateTime(now.year, now.month, now.day))) {
      next = DateTime(now.year + 1, dob.month, dob.day);
    }
    return next;
  }
}


