import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:limitless_code_template/features/{{feature.snakeCase()}}/presentation/{{folder.snakeCase()}}/{{name.snakeCase()}}_event.dart';
import 'package:limitless_code_template/features/{{feature.snakeCase()}}/presentation/{{folder.snakeCase()}}/{{name.snakeCase()}}_state.dart';

/// Rules: the state extends `BaseState`; emit only through
/// `state.copyWith(...)`; map errors inline in the `switch` on `Result`.
@injectable
class {{name.pascalCase()}}Bloc extends Bloc<{{name.pascalCase()}}Event, {{name.pascalCase()}}State> {
  {{name.pascalCase()}}Bloc() : super(const {{name.pascalCase()}}State());
}
