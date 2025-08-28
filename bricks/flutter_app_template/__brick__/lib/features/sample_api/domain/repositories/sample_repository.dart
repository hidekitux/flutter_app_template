import 'package:fpdart/fpdart.dart';
import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/features/sample_api/domain/entities/post.dart';
import 'package:{{package_name}}/features/sample_api/domain/entities/user.dart';

abstract class SampleRepository {
  Future<Either<Failure, List<Post>>> getPosts({int? page, int? limit});
  Future<Either<Failure, Post>> getPost(int id);
  Future<Either<Failure, List<Post>>> getUserPosts(int userId);
  Future<Either<Failure, Post>> createPost(Post post);
  Future<Either<Failure, Post>> updatePost(Post post);
  Future<Either<Failure, void>> deletePost(int id);
  Future<Either<Failure, List<User>>> getUsers();
  Future<Either<Failure, User>> getUser(int id);
}