import 'package:dartz/dartz.dart';
import 'package:task_radar/core/error/failures.dart';

abstract class UseCase<Output, Params> {
  Future<Either<Failure, Output>> call(Params params);
}
