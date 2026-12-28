import 'package:dio/dio.dart';
import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/core/network/failure.dart';

abstract final class RequestExecutor {
  static Future<ApiResult<T>> run<T>(Future<T> Function() request) async {
    try {
      return ApiSuccess(await request());
    } on Failure catch (failure) {
      return ApiFailure(failure);
    } on DioException {
      return const ApiFailure(NetworkFailure());
    } catch (_) {
      return const ApiFailure(UnknownFailure());
    }
  }
}
