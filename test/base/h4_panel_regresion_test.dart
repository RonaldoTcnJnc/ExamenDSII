import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_filter.dart';
import 'package:wallet_unsaac/features/dashboard/domain/services/dashboard_calculator.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

void main() {
  test('separa meses de años distintos y filtra enero de 2026', () {
    final movements = <Movement>[
      Movement(
        id: 'income-dec',
        title: 'Ingreso diciembre',
        category: 'Beca',
        amount: 100,
        type: MovementType.income,
        date: DateTime(2025, 12, 8),
      ),
      Movement(
        id: 'expense-dec',
        title: 'Gasto diciembre',
        category: 'Comida',
        amount: 30,
        type: MovementType.expense,
        date: DateTime(2025, 12, 19),
      ),
      Movement(
        id: 'expense-jan',
        title: 'Gasto enero',
        category: 'Transporte',
        amount: 20,
        type: MovementType.expense,
        date: DateTime(2026, 1, 5),
      ),
    ];

    final all = DashboardCalculator.calculate(movements);
    expect(all.balance, 50);
    expect(all.monthlyBalance, const <MonthlyBalance>[
      MonthlyBalance(year: 2025, month: 12, balance: 70),
      MonthlyBalance(year: 2026, month: 1, balance: -20),
    ]);

    final january = DashboardCalculator.calculate(
      movements,
      filter: DashboardFilter(
        from: DateTime(2026, 1),
        to: DateTime(2026, 1, 31),
      ),
    );
    expect(january.balance, -20);
    expect(january.monthlyBalance.single.year, 2026);
    expect(january.monthlyBalance.single.month, 1);
  });
}
