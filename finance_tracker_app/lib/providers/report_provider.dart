
import 'package:finance_tracker_app/models/report.dart';
import 'package:finance_tracker_app/providers/auth_provider.dart';
import 'package:finance_tracker_app/repositories/report_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reportRepositoryProvider = Provider((ref) =>
    ReportRepository(ref.read(dioClientProvider)));

// Aylık rapor
final monthlyReportProvider =
    FutureProvider.autoDispose.family<MonthlyReport, (int, int)>((ref, params) async {
  final repo = ref.read(reportRepositoryProvider);
  return repo.getMonthlyReport(params.$1, params.$2);
});

// Kategori raporu
final categoryReportProvider =
    FutureProvider.autoDispose.family<List<CategoryReport>, (String, String)>(
        (ref, params) async {
  final repo = ref.read(reportRepositoryProvider);
  return repo.getCategoryReport(params.$1, params.$2);
});

// Trend
final trendProvider =
    FutureProvider.autoDispose.family<List<TrendItem>, int>((ref, months) async {
  final repo = ref.read(reportRepositoryProvider);
  return repo.getTrend(months);
});