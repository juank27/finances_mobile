import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense_model.freezed.dart';
part 'expense_model.g.dart';

@freezed
class ExpenseModel with _$ExpenseModel {
  const factory ExpenseModel({
    required String id,
    required String spaceId,
    required double amount,
    @Default('COP') String currency,
    required double convertedAmount,
    required String description,
    required String categoryId,
    String? subcategoryId,
    required DateTime date,
    @Default('cash') String paymentMethod,
    @Default('personal') String type,
    required String paidBy,
    @Default('equal') String splitMethod,
    Map<String, SplitModel>? splits,
    String? receiptURL,
    List<String>? tags,
    @Default(false) bool isRecurring,
    String? recurrenceRule,
    required String createdBy,
    DateTime? createdAt,
  }) = _ExpenseModel;

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => _$ExpenseModelFromJson(json);
}

@freezed
class SplitModel with _$SplitModel {
  const factory SplitModel({
    required double amount,
    double? percentage,
    @Default(false) bool settled,
  }) = _SplitModel;

  factory SplitModel.fromJson(Map<String, dynamic> json) => _$SplitModelFromJson(json);
}
