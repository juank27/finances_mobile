import 'package:freezed_annotation/freezed_annotation.dart';

part 'budget_model.freezed.dart';
part 'budget_model.g.dart';

@freezed
class BudgetModel with _$BudgetModel {
  const factory BudgetModel({
    required String id,
    required String spaceId,
    @Default('monthly') String period,
    required double totalAmount,
    required DateTime startDate,
    required DateTime endDate,
    @Default({}) Map<String, CategoryBudgetModel> categoryBudgets,
    @Default({}) Map<String, MemberBudgetModel> memberBudgets,
    @Default([70, 90, 100]) List<int> alertThresholds,
    @Default([]) List<int> alertsSent,
    DateTime? createdAt,
    double? spent,
    double? percentage,
  }) = _BudgetModel;

  factory BudgetModel.fromJson(Map<String, dynamic> json) => _$BudgetModelFromJson(json);
}

@freezed
class CategoryBudgetModel with _$CategoryBudgetModel {
  const factory CategoryBudgetModel({
    required double amount,
    @Default(0) double spent,
  }) = _CategoryBudgetModel;

  factory CategoryBudgetModel.fromJson(Map<String, dynamic> json) => _$CategoryBudgetModelFromJson(json);
}

@freezed
class MemberBudgetModel with _$MemberBudgetModel {
  const factory MemberBudgetModel({
    required double amount,
    @Default(0) double spent,
  }) = _MemberBudgetModel;

  factory MemberBudgetModel.fromJson(Map<String, dynamic> json) => _$MemberBudgetModelFromJson(json);
}
