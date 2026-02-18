import 'package:freezed_annotation/freezed_annotation.dart';

part 'space_model.freezed.dart';
part 'space_model.g.dart';

@freezed
class SpaceModel with _$SpaceModel {
  const factory SpaceModel({
    required String id,
    required String name,
    @Default('personal') String type,
    @Default('COP') String currency,
    required String createdBy,
    DateTime? createdAt,
    @Default([]) List<SpaceMemberModel> members,
  }) = _SpaceModel;

  factory SpaceModel.fromJson(Map<String, dynamic> json) => _$SpaceModelFromJson(json);
}

@freezed
class SpaceMemberModel with _$SpaceMemberModel {
  const factory SpaceMemberModel({
    required String id,
    required String spaceId,
    required String userId,
    @Default('editor') String role,
    required String displayName,
    DateTime? joinedAt,
  }) = _SpaceMemberModel;

  factory SpaceMemberModel.fromJson(Map<String, dynamic> json) => _$SpaceMemberModelFromJson(json);
}
