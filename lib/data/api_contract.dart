import 'models.dart';

/// Repositories return typed domain data. Screens do not depend on HTTP or JSON.
/// LaravelApi uses the migrated Laravel API directly.
abstract class ForeverApi {
  Future<PayoutSummary> getPayouts({int? periodId});
  Future<BalanceSummary> getBalance();
  Future<TransactionPage> getTransactions({String? cursor, int limit = 10});
  Future<List<CatalogCategory>> getCategories();
  Future<List<Product>> getProducts(
      {String? categoryId, String? search, String? gender});
  Future<List<Program>> getPrograms();
  Future<List<ProgramVariant>> getProgramVariants(String programId);
}
