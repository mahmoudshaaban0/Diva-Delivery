/// {{name.titleCase()}} data.
///
/// NOTE: assumed payload until the API contract is shared. Read each field
/// with a safe default, like [id].
class {{name.pascalCase()}}ResponseModel {
  const {{name.pascalCase()}}ResponseModel({required this.id});

  {{name.pascalCase()}}ResponseModel.fromJson(Map<String, dynamic> json)
    : id = '${json['id'] ?? ''}';

  final String id;
}
