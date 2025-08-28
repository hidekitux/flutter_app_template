import 'package:mason/mason.dart';

void run(HookContext context) {
  final organization = context.vars['organization'] as String;
  final packageName = context.vars['package_name'] as String;
  
  // organizationとpackage_nameからandroid_namespaceとandroid_application_idを生成
  // 例: com.example + flutter_app_template → com.example.flutter_app_template
  final androidNamespace = '$organization.$packageName';
  final androidApplicationId = '$organization.$packageName';
  
  // context.varsに追加
  context.vars['android_namespace'] = androidNamespace;
  context.vars['android_application_id'] = androidApplicationId;
}