import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:{{package_name}}/core/network/api_client.dart';
import 'package:{{package_name}}/features/sample_api/data/datasources/json_placeholder_api.dart';
import 'package:{{package_name}}/features/sample_api/data/repositories/sample_repository_impl.dart';
import 'package:{{package_name}}/features/sample_api/domain/entities/post.dart';
import 'package:{{package_name}}/features/sample_api/domain/entities/user.dart';
import 'package:{{package_name}}/features/sample_api/domain/repositories/sample_repository.dart';

part 'sample_api_providers.g.dart';

@Riverpod(keepAlive: true)
ApiClient apiClient(ApiClientRef ref) {
  return ApiClient();
}

@Riverpod(keepAlive: true)
JsonPlaceholderApi jsonPlaceholderApi(JsonPlaceholderApiRef ref) {
  final client = ref.watch(apiClientProvider);
  return JsonPlaceholderApi(client.dio);
}

@Riverpod(keepAlive: true)
SampleRepository sampleRepository(SampleRepositoryRef ref) {
  final api = ref.watch(jsonPlaceholderApiProvider);
  return SampleRepositoryImpl(api);
}

@riverpod
Future<List<Post>> posts(
  PostsRef ref, {
  int? page,
  int? limit,
}) async {
  final repository = ref.watch(sampleRepositoryProvider);
  final result = await repository.getPosts(page: page, limit: limit);
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (posts) => posts,
  );
}

@riverpod
Future<Post> post(
  PostRef ref,
  int id,
) async {
  final repository = ref.watch(sampleRepositoryProvider);
  final result = await repository.getPost(id);
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (post) => post,
  );
}

@riverpod
Future<List<User>> users(UsersRef ref) async {
  final repository = ref.watch(sampleRepositoryProvider);
  final result = await repository.getUsers();
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (users) => users,
  );
}

@riverpod
Future<User> user(
  UserRef ref,
  int id,
) async {
  final repository = ref.watch(sampleRepositoryProvider);
  final result = await repository.getUser(id);
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (user) => user,
  );
}

@riverpod
class PostsNotifier extends _$PostsNotifier {
  @override
  Future<List<Post>> build() async {
    final repository = ref.watch(sampleRepositoryProvider);
    final result = await repository.getPosts(limit: 20);
    
    return result.fold(
      (failure) => throw Exception(failure.message),
      (posts) => posts,
    );
  }
  
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(sampleRepositoryProvider);
      final result = await repository.getPosts(limit: 20);
      
      return result.fold(
        (failure) => throw Exception(failure.message),
        (posts) => posts,
      );
    });
  }
  
  Future<void> createPost(Post post) async {
    final repository = ref.read(sampleRepositoryProvider);
    final result = await repository.createPost(post);
    
    result.fold(
      (failure) => throw Exception(failure.message),
      (newPost) {
        state = state.whenData((posts) => [newPost, ...posts]);
      },
    );
  }
  
  Future<void> updatePost(Post post) async {
    final repository = ref.read(sampleRepositoryProvider);
    final result = await repository.updatePost(post);
    
    result.fold(
      (failure) => throw Exception(failure.message),
      (updatedPost) {
        state = state.whenData((posts) {
          return posts.map((p) => p.id == updatedPost.id ? updatedPost : p).toList();
        });
      },
    );
  }
  
  Future<void> deletePost(int id) async {
    final repository = ref.read(sampleRepositoryProvider);
    final result = await repository.deletePost(id);
    
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) {
        state = state.whenData((posts) {
          return posts.where((p) => p.id != id).toList();
        });
      },
    );
  }
}