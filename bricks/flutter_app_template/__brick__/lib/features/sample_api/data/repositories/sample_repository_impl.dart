import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/features/sample_api/data/datasources/json_placeholder_api.dart';
import 'package:{{package_name}}/features/sample_api/data/models/post_model.dart';
import 'package:{{package_name}}/features/sample_api/domain/entities/post.dart';
import 'package:{{package_name}}/features/sample_api/domain/entities/user.dart';
import 'package:{{package_name}}/features/sample_api/domain/repositories/sample_repository.dart';

class SampleRepositoryImpl implements SampleRepository {
  final JsonPlaceholderApi _api;
  
  SampleRepositoryImpl(this._api);
  
  @override
  Future<Either<Failure, List<Post>>> getPosts({int? page, int? limit}) async {
    try {
      final models = await _api.getPosts(page: page, limit: limit);
      final posts = models.map((model) => model.toEntity()).toList();
      return Right(posts);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Failed to fetch posts'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Post>> getPost(int id) async {
    try {
      final model = await _api.getPost(id);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Failed to fetch post'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
  
  @override
  Future<Either<Failure, List<Post>>> getUserPosts(int userId) async {
    try {
      final models = await _api.getUserPosts(userId);
      final posts = models.map((model) => model.toEntity()).toList();
      return Right(posts);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Failed to fetch user posts'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Post>> createPost(Post post) async {
    try {
      final model = PostModel(
        id: post.id,
        userId: post.userId,
        title: post.title,
        body: post.body,
      );
      final result = await _api.createPost(model);
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Failed to create post'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
  
  @override
  Future<Either<Failure, Post>> updatePost(Post post) async {
    try {
      final model = PostModel(
        id: post.id,
        userId: post.userId,
        title: post.title,
        body: post.body,
      );
      final result = await _api.updatePost(post.id, model);
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Failed to update post'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
  
  @override
  Future<Either<Failure, void>> deletePost(int id) async {
    try {
      await _api.deletePost(id);
      return const Right(null);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Failed to delete post'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
  
  @override
  Future<Either<Failure, List<User>>> getUsers() async {
    try {
      final models = await _api.getUsers();
      final users = models.map((model) => model.toEntity()).toList();
      return Right(users);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Failed to fetch users'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
  
  @override
  Future<Either<Failure, User>> getUser(int id) async {
    try {
      final model = await _api.getUser(id);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Failed to fetch user'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
}