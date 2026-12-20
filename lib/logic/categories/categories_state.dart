import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../data/models/category.dart';

enum CategoriesStatus { initial, loading, success, failure }

class CategoriesState extends Equatable {
  const CategoriesState({
    this.status = CategoriesStatus.initial,
    this.categories = const <Category>[],
    this.failure,
  });

  final CategoriesStatus status;
  final List<Category> categories;
  final Failure? failure;

  @override
  List<Object?> get props => [status, categories, failure];
}
