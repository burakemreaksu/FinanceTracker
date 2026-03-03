

import 'package:finance_tracker_app/core/dio_client.dart';
import 'package:finance_tracker_app/models/report.dart';

class ReportRepository {
  final DioClient _dioClient;

  ReportRepository(this._dioClient);

  Future<MonthlyReport> getMonthlyReport(int year, int month) async {
    final response = await _dioClient.dio.get(
      '/reports/monthly',
      queryParameters: {'year': year, 'month': month},
    );
    return MonthlyReport.fromJson(response.data);
  }

  Future<List<CategoryReport>> getCategoryReport(
      String startDate, String endDate) async {
    final response = await _dioClient.dio.get(
      '/reports/category',
      queryParameters: {'startDate': startDate, 'endDate': endDate},
    );
    return (response.data as List)
        .map((e) => CategoryReport.fromJson(e))
        .toList();
  }

  Future<List<TrendItem>> getTrend(int months) async {
    final response = await _dioClient.dio.get(
      '/reports/trend',
      queryParameters: {'months': months},
    );
    return (response.data as List)
        .map((e) => TrendItem.fromJson(e))
        .toList();
  }
}