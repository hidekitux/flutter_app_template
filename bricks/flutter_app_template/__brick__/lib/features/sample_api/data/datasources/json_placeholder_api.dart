import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:{{package_name}}/features/sample_api/data/models/post_model.dart';
import 'package:{{package_name}}/features/sample_api/data/models/user_model.dart';

part 'json_placeholder_api.g.dart';

@RestApi(baseUrl: 'https://jsonplaceholder.typicode.com')
abstract class JsonPlaceholderApi {
  factory JsonPlaceholderApi(Dio dio, {String baseUrl}) = _JsonPlaceholderApi;
  
  @GET('/posts')
  Future<List<PostModel>> getPosts({
    @Query('_page') int? page,
    @Query('_limit') int? limit,
  });
  
  @GET('/posts/{id}')
  Future<PostModel> getPost(@Path('id') int id);
  
  @GET('/posts')
  Future<List<PostModel>> getUserPosts(@Query('userId') int userId);
  
  @POST('/posts')
  Future<PostModel> createPost(@Body() PostModel post);
  
  @PUT('/posts/{id}')
  Future<PostModel> updatePost(
    @Path('id') int id,
    @Body() PostModel post,
  );
  
  @DELETE('/posts/{id}')
  Future<void> deletePost(@Path('id') int id);
  
  @GET('/users')
  Future<List<UserModel>> getUsers();
  
  @GET('/users/{id}')
  Future<UserModel> getUser(@Path('id') int id);
}