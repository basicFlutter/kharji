---
trigger: glob
globs: **/lib/**/*.dart
description: Code generation with build_runner and json_serializable
---

# Code Generation

- List `build_runner` as a dev dependency when the project uses codegen.
- Run after modifying annotated files:

```shell
dart run build_runner build --delete-conflicting-outputs
```

## JSON Models

```dart
@JsonSerializable(fieldRename: FieldRename.snake)
class User {
  final String firstName;
  final String lastName;

  User({required this.firstName, required this.lastName});

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
```
