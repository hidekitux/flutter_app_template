import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:{{package_name}}/features/sample_api/domain/entities/post.dart';

part 'post_model.freezed.dart';
part 'post_model.g.dart';

@freezed
class PostModel with _$PostModel {
  const PostModel._();
  
  const factory PostModel({
    required int id,
    required int userId,
    required String title,
    required String body,
  }) = _PostModel;
  
  factory PostModel.fromJson(Map<String, dynamic> json) =>
      _$PostModelFromJson(json);
  
  Post toEntity() => Post(
    id: id,
    userId: userId,
    title: title,
    body: body,
  );
}