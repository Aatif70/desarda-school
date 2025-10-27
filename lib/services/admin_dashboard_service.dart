import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:DPS/constants/api_constants.dart';

class AdminDashboardService {
  // Get dashboard counter stats
  static Future<DashboardCounterData?> getDashboardCounter() async {
    try {
      debugPrint('=== DASHBOARD COUNTER API CALL ===');
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('Uid') ?? '';
      debugPrint('UID: $uid');

      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.dashboardcounter}');
      final request = http.MultipartRequest('POST', url);
      request.fields['UId'] = uid;

      debugPrint('=== DASHBOARD COUNTER REQUEST FIELDS ===');
      debugPrint('Request Fields: ${request.fields}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('=== DASHBOARD COUNTER API RESPONSE ===');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true && jsonData['data'] != null) {
          return DashboardCounterData.fromJson(jsonData['data']);
        }
      }
      return null;
    } catch (e, stackTrace) {
      debugPrint('=== DASHBOARD COUNTER ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  // Get last 10 fees receipts
  static Future<List<FeesReceiptData>> getLast10FeesReceipt() async {
    try {
      debugPrint('=== LAST 10 FEES RECEIPT API CALL ===');
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('Uid') ?? '';
      debugPrint('UID: $uid');

      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.last10feesreceipt}');
      final request = http.MultipartRequest('POST', url);
      request.fields['UId'] = uid;

      debugPrint('=== LAST 10 FEES RECEIPT REQUEST FIELDS ===');
      debugPrint('Request Fields: ${request.fields}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('=== LAST 10 FEES RECEIPT API RESPONSE ===');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> data = jsonData['data'];
          return data.map((item) => FeesReceiptData.fromJson(item)).toList();
        }
      }
      return [];
    } catch (e, stackTrace) {
      debugPrint('=== LAST 10 FEES RECEIPT ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: $stackTrace');
      return [];
    }
  }

  // Get last 10 concession fees receipts
  static Future<List<FeesReceiptData>> getLast10ConcessionFeesReceipt() async {
    try {
      debugPrint('=== LAST 10 CONCESSION FEES RECEIPT API CALL ===');
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('Uid') ?? '';
      debugPrint('UID: $uid');

      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.last10concessionfeesreceipt}');
      final request = http.MultipartRequest('POST', url);
      request.fields['UId'] = uid;

      debugPrint('=== LAST 10 CONCESSION FEES RECEIPT REQUEST FIELDS ===');
      debugPrint('Request Fields: ${request.fields}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('=== LAST 10 CONCESSION FEES RECEIPT API RESPONSE ===');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> data = jsonData['data'];
          return data.map((item) => FeesReceiptData.fromJson(item)).toList();
        }
      }
      return [];
    } catch (e, stackTrace) {
      debugPrint('=== LAST 10 CONCESSION FEES RECEIPT ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: $stackTrace');
      return [];
    }
  }

  // Get last 10 payment vouchers
  static Future<List<PaymentVoucherData>> getLast10PaymentVouchers() async {
    try {
      debugPrint('=== LAST 10 PAYMENT VOUCHERS API CALL ===');
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('Uid') ?? '';
      debugPrint('UID: $uid');

      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.last10paymentvouchers}');
      final request = http.MultipartRequest('POST', url);
      request.fields['UId'] = uid;

      debugPrint('=== LAST 10 PAYMENT VOUCHERS REQUEST FIELDS ===');
      debugPrint('Request Fields: ${request.fields}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('=== LAST 10 PAYMENT VOUCHERS API RESPONSE ===');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> data = jsonData['data'];
          return data.map((item) => PaymentVoucherData.fromJson(item)).toList();
        }
      }
      return [];
    } catch (e, stackTrace) {
      debugPrint('=== LAST 10 PAYMENT VOUCHERS ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: $stackTrace');
      return [];
    }
  }

  // Get students on leave today (minimal GET as per API contract)
  static Future<StudentLeaveTodayResponse> getStudentsOnLeaveToday() async {
    try {
      debugPrint('=== STUDENTS ON LEAVE TODAY API CALL (GET) ===');
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.studentsOnLeaveToday}');
      final http.Response response = await http.get(url);

      debugPrint('Status Code: ${response.statusCode}');
      if (response.body.isNotEmpty) {
        final String preview = response.body.length > 400
            ? ('${response.body.substring(0, 400)}...')
            : response.body;
        debugPrint('Response Body Preview: $preview');
      }

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        if (jsonData['success'] == true && jsonData['data'] != null) {
          return StudentLeaveTodayResponse.fromJson(jsonData['data'] as Map<String, dynamic>);
        }
      }
      return const StudentLeaveTodayResponse(leavesToday: [], leaveCount: 0);
    } catch (e, st) {
      debugPrint('=== STUDENTS ON LEAVE TODAY ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: $st');
      return const StudentLeaveTodayResponse(leavesToday: [], leaveCount: 0);
    }
  }

  // Get employee attendance counts (present/absent/total)
  static Future<EmployeeAttendanceCount> getEmployeeAttendanceCount() async {
    try {
      debugPrint('=== EMPLOYEE ATTENDANCE COUNT API CALL (GET) ===');
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.employeeCount}');
      final http.Response response = await http.get(url);
      debugPrint('Status Code: ${response.statusCode}');
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        if (jsonData['success'] == true && jsonData['data'] != null) {
          return EmployeeAttendanceCount.fromJson(jsonData['data'] as Map<String, dynamic>);
        }
      }
      return const EmployeeAttendanceCount(empCount: 0, presentCount: 0, absentCount: 0);
    } catch (e, st) {
      debugPrint('=== EMPLOYEE ATTENDANCE COUNT ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: $st');
      return const EmployeeAttendanceCount(empCount: 0, presentCount: 0, absentCount: 0);
    }
  }
}

// Data Models
class DashboardCounterData {
  final String todayFees;
  final String lastSevenDays;
  final int totalStudent;
  final int activeStudent;

  DashboardCounterData({
    required this.todayFees,
    required this.lastSevenDays,
    required this.totalStudent,
    required this.activeStudent,
  });

  factory DashboardCounterData.fromJson(Map<String, dynamic> json) {
    return DashboardCounterData(
      todayFees: json['TodayFees'] ?? '0.00',
      lastSevenDays: json['LastSevendays'] ?? '0.00',
      totalStudent: json['TotalStudent'] ?? 0,
      activeStudent: json['ActiveStudent'] ?? 0,
    );
  }
}

class FeesReceiptData {
  final String studentName;
  final String receiptNo;
  final double amount;
  final String date;

  FeesReceiptData({
    required this.studentName,
    required this.receiptNo,
    required this.amount,
    required this.date,
  });

  factory FeesReceiptData.fromJson(Map<String, dynamic> json) {
    return FeesReceiptData(
      studentName: json['StudentName'] ?? '',
      receiptNo: json['ReceiptNo'] ?? '',
      amount: (json['Amount'] ?? 0.0).toDouble(),
      date: json['Date'] ?? '',
    );
  }

  String get formattedDate {
    try {
      final dateTime = DateTime.parse(date);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } catch (e) {
      return date;
    }
  }

  String get formattedAmount {
    return '₹${amount.toStringAsFixed(2)}';
  }
}

class PaymentVoucherData {
  final String paidTo;
  final String mHead;
  final double amount;
  final String paymentDate;

  PaymentVoucherData({
    required this.paidTo,
    required this.mHead,
    required this.amount,
    required this.paymentDate,
  });

  factory PaymentVoucherData.fromJson(Map<String, dynamic> json) {
    return PaymentVoucherData(
      paidTo: json['PaidTo'] ?? '',
      mHead: json['MHead'] ?? '',
      amount: (json['Amount'] ?? 0.0).toDouble(),
      paymentDate: json['PaymentDate'] ?? '',
    );
  }

  String get formattedDate {
    try {
      final dateTime = DateTime.parse(paymentDate);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } catch (e) {
      return paymentDate;
    }
  }

  String get formattedAmount {
    return '₹${amount.toStringAsFixed(2)}';
  }
}

class StudentLeaveTodayItem {
  final String studentName;
  final String fromDate;
  final String toDate;

  const StudentLeaveTodayItem({
    required this.studentName,
    required this.fromDate,
    required this.toDate,
  });

  factory StudentLeaveTodayItem.fromJson(Map<String, dynamic> json) {
    return StudentLeaveTodayItem(
      studentName: json['StudentName']?.toString() ?? '',
      fromDate: json['FromDate']?.toString() ?? '',
      toDate: json['ToDate']?.toString() ?? '',
    );
  }

  String get formattedRange {
    String fmt(String s) {
      try {
        final d = DateTime.parse(s);
        return '${d.day}/${d.month}/${d.year}';
      } catch (_) {
        return s;
      }
    }
    final start = fmt(fromDate);
    final end = fmt(toDate);
    return start == end ? start : '$start - $end';
  }

  int get durationDays {
    try {
      final start = DateTime.parse(fromDate);
      final end = DateTime.parse(toDate);
      final diff = end.difference(start).inDays;
      return (diff >= 0 ? diff : 0) + 1; // inclusive of both dates
    } catch (_) {
      return 1;
    }
  }
}

class StudentLeaveTodayResponse {
  final List<StudentLeaveTodayItem> leavesToday;
  final int leaveCount;

  const StudentLeaveTodayResponse({required this.leavesToday, required this.leaveCount});

  factory StudentLeaveTodayResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = (json['leavesToday'] as List?) ?? const [];
    return StudentLeaveTodayResponse(
      leavesToday: list.map((e) => StudentLeaveTodayItem.fromJson(e as Map<String, dynamic>)).toList(),
      leaveCount: (json['leaveCount'] ?? 0) as int,
    );
  }
}

class EmployeeAttendanceCount {
  final int empCount;
  final int presentCount;
  final int absentCount;

  const EmployeeAttendanceCount({required this.empCount, required this.presentCount, required this.absentCount});

  factory EmployeeAttendanceCount.fromJson(Map<String, dynamic> json) {
    return EmployeeAttendanceCount(
      empCount: (json['EmpCount'] ?? 0) as int,
      presentCount: (json['presentCount'] ?? 0) as int,
      absentCount: (json['absentCount'] ?? 0) as int,
    );
  }
}
