import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_filter.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Cálculos del panel financiero.
///
/// Es una clase pura: no conoce Flutter, Firestore ni el bloc. Recibe la lista
/// de movimientos y un filtro, y devuelve un [DashboardData] listo para pintar.
/// Al ser pura se puede probar con casos límite sin levantar widgets.
abstract final class DashboardCalculator {
  /// Calcula los indicadores del panel.
  ///
  /// Aplica el filtro por tipo y por día calendario, luego agrupa datos.
  static DashboardData calculate(
    List<Movement> movements, {
    DashboardFilter filter = const DashboardFilter(),
  }) {
    if (filter.from != null &&
        filter.to != null &&
        _day(filter.from!).isAfter(_day(filter.to!))) {
      return const DashboardData.empty();
    }

    final filtered = movements.where((movement) {
      if (filter.type != null && movement.type != filter.type) return false;
      final day = _day(movement.date);
      if (filter.from != null && day.isBefore(_day(filter.from!))) return false;
      if (filter.to != null && day.isAfter(_day(filter.to!))) return false;
      return true;
    }).toList();
    if (filtered.isEmpty) return const DashboardData.empty();

    final income = filtered
        .where((movement) => movement.isIncome)
        .fold<double>(0, (total, movement) => total + movement.amount);
    final expenses = filtered
        .where((movement) => !movement.isIncome)
        .fold<double>(0, (total, movement) => total + movement.amount);

    final categoryTotals = <String, double>{};
    final monthlyTotals = <(int, int), double>{};
    for (final movement in filtered) {
      if (!movement.isIncome) {
        categoryTotals.update(
          movement.category,
          (total) => total + movement.amount,
          ifAbsent: () => movement.amount,
        );
      }
      final month = (movement.date.year, movement.date.month);
      monthlyTotals.update(
        month,
        (total) => total + movement.signedAmount,
        ifAbsent: () => movement.signedAmount,
      );
    }
    final categories =
        categoryTotals.entries
            .map(
              (entry) =>
                  CategoryTotal(category: entry.key, amount: entry.value),
            )
            .toList()
          ..sort((a, b) {
            final byAmount = b.amount.compareTo(a.amount);
            return byAmount != 0 ? byAmount : a.category.compareTo(b.category);
          });
    final months = monthlyTotals.entries.toList()
      ..sort((a, b) {
        final byYear = a.key.$1.compareTo(b.key.$1);
        return byYear != 0 ? byYear : a.key.$2.compareTo(b.key.$2);
      });

    return DashboardData(
      income: income,
      expenses: expenses,
      balance: income - expenses,
      count: filtered.length,
      expensesByCategory: categories,
      monthlyBalance: months
          .map(
            (entry) => MonthlyBalance(
              year: entry.key.$1,
              month: entry.key.$2,
              balance: entry.value,
            ),
          )
          .toList(),
    );
  }

  static DateTime _day(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
