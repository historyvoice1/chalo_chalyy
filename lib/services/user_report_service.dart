import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/user_report_model.dart';
import 'package:chalo_chaly/services/notification_service.dart';
import 'package:uuid/uuid.dart';

class UserReportService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();
  static const uuid = Uuid();

  // Create a new user report
  Future<Map<String, dynamic>> createReport({
    required String reporterId,
    required String reportedUserId,
    required String reason,
    String? details,
    required String reporterName,
  }) async {
    try {
      // Validate that user is not reporting themselves
      if (reporterId == reportedUserId) {
        return {
          'success': false,
          'message': 'You cannot report yourself',
        };
      }

      // Check if user has already reported this user for the same reason
      final existingReports = await _databaseHelper.getReportsByReporter(reporterId);
      final duplicateReport = existingReports.where((report) =>
        report.reportedUserId == reportedUserId &&
        report.reason == reason &&
        report.isPending
      ).isNotEmpty;

      if (duplicateReport) {
        return {
          'success': false,
          'message': 'You have already reported this user for this reason',
        };
      }

      final report = UserReport(
        id: uuid.v4(),
        reporterId: reporterId,
        reportedUserId: reportedUserId,
        reason: reason,
        details: details,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await _databaseHelper.insertUserReport(report);

      // TODO: Send notification to admin when admin system is implemented
      // For now, we'll just log it
      print('New user report created: ${report.id}');

      return {
        'success': true,
        'message': 'Report submitted successfully. Our team will review it.',
        'report': report,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to submit report: ${e.toString()}',
      };
    }
  }

  // Get all reports for a specific user (reports against them)
  Future<List<UserReport>> getReportsAgainstUser(String userId) async {
    try {
      return await _databaseHelper.getReportsByReportedUser(userId);
    } catch (e) {
      return [];
    }
  }

  // Get all reports made by a user
  Future<List<UserReport>> getReportsByUser(String userId) async {
    try {
      return await _databaseHelper.getReportsByReporter(userId);
    } catch (e) {
      return [];
    }
  }

  // Get pending reports (admin function)
  Future<List<UserReport>> getPendingReports() async {
    try {
      return await _databaseHelper.getPendingReports();
    } catch (e) {
      return [];
    }
  }

  // Get all reports (admin function)
  Future<List<UserReport>> getAllReports() async {
    try {
      return await _databaseHelper.getAllReports();
    } catch (e) {
      return [];
    }
  }

  // Update report status (admin function)
  Future<Map<String, dynamic>> updateReportStatus({
    required String reportId,
    required String status,
    String? adminNotes,
    String? reviewedBy,
  }) async {
    try {
      final report = await _databaseHelper.getUserReportById(reportId);
      if (report == null) {
        return {
          'success': false,
          'message': 'Report not found',
        };
      }

      final updatedReport = report.copyWith(
        status: status,
        reviewedAt: DateTime.now(),
        reviewedBy: reviewedBy,
        adminNotes: adminNotes,
      );

      await _databaseHelper.updateUserReport(updatedReport);

      // Send notification to reporter about the status update
      await _notificationService.createNotification(
        userId: report.reporterId,
        title: 'Report Update',
        message: 'Your report has been $status by our team.',
        type: 'report_update',
        relatedId: reportId,
        metadata: {
          'report_id': reportId,
          'status': status,
        },
      );

      return {
        'success': true,
        'message': 'Report status updated successfully',
        'report': updatedReport,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update report status: ${e.toString()}',
      };
    }
  }

  // Delete a report (admin function)
  Future<Map<String, dynamic>> deleteReport(String reportId) async {
    try {
      await _databaseHelper.deleteUserReport(reportId);
      return {
        'success': true,
        'message': 'Report deleted successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to delete report: ${e.toString()}',
      };
    }
  }

  // Get report count for a user (to check if user has multiple reports)
  Future<int> getReportCount(String userId) async {
    try {
      final reports = await _databaseHelper.getReportsByReportedUser(userId);
      return reports.length;
    } catch (e) {
      return 0;
    }
  }

  // Check if user is frequently reported (admin function)
  Future<bool> isFrequentlyReported(String userId, {int threshold = 3}) async {
    try {
      final count = await getReportCount(userId);
      return count >= threshold;
    } catch (e) {
      return false;
    }
  }

  // Get report by ID
  Future<UserReport?> getReportById(String reportId) async {
    try {
      return await _databaseHelper.getUserReportById(reportId);
    } catch (e) {
      return null;
    }
  }
}
