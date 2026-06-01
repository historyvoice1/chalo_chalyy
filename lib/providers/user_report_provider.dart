import 'package:flutter/material.dart';
import 'package:chalo_chaly/models/user_report_model.dart';
import 'package:chalo_chaly/services/user_report_service.dart';

class UserReportProvider extends ChangeNotifier {
  final UserReportService _userReportService = UserReportService();

  List<UserReport> _userReports = [];
  List<UserReport> _reportsAgainstUser = [];
  List<UserReport> _pendingReports = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<UserReport> get userReports => _userReports;
  List<UserReport> get reportsAgainstUser => _reportsAgainstUser;
  List<UserReport> get pendingReports => _pendingReports;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Create a new report
  Future<Map<String, dynamic>> createReport({
    required String reporterId,
    required String reportedUserId,
    required String reason,
    String? details,
    required String reporterName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _userReportService.createReport(
        reporterId: reporterId,
        reportedUserId: reportedUserId,
        reason: reason,
        details: details,
        reporterName: reporterName,
      );

      if (result['success']) {
        // Refresh reports
        await loadUserReports(reporterId);
      } else {
        _errorMessage = result['message'];
      }

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _errorMessage = 'Failed to submit report: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Load reports made by a user
  Future<void> loadUserReports(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userReports = await _userReportService.getReportsByUser(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load reports: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load reports against a user
  Future<void> loadReportsAgainstUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _reportsAgainstUser = await _userReportService.getReportsAgainstUser(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load reports: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load pending reports (admin function)
  Future<void> loadPendingReports() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pendingReports = await _userReportService.getPendingReports();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load pending reports: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update report status (admin function)
  Future<Map<String, dynamic>> updateReportStatus({
    required String reportId,
    required String status,
    String? adminNotes,
    String? reviewedBy,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _userReportService.updateReportStatus(
        reportId: reportId,
        status: status,
        adminNotes: adminNotes,
        reviewedBy: reviewedBy,
      );

      if (result['success']) {
        // Refresh pending reports
        await loadPendingReports();
      } else {
        _errorMessage = result['message'];
      }

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _errorMessage = 'Failed to update report status: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': _errorMessage,
      };
    }
  }

  // Get report count for a user
  Future<int> getReportCount(String userId) async {
    try {
      return await _userReportService.getReportCount(userId);
    } catch (e) {
      return 0;
    }
  }

  // Check if user is frequently reported
  Future<bool> isFrequentlyReported(String userId) async {
    try {
      return await _userReportService.isFrequentlyReported(userId);
    } catch (e) {
      return false;
    }
  }

  // Clear data
  void clearData() {
    _userReports = [];
    _reportsAgainstUser = [];
    _pendingReports = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
