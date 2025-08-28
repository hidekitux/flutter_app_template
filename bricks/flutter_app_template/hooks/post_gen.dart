import 'dart:io';
import 'package:mason/mason.dart';

void run(HookContext context) async {
  final progress = context.logger.progress('Processing ARB files');

  try {
    // Get the app_name variable from context
    final appName = context.vars['app_name'] ?? 'Flutter App Template';
    
    // Rename .arb.mustache files back to .arb and replace template variables
    final l10nDir = Directory('${Directory.current.path}/lib/l10n');
    if (await l10nDir.exists()) {
      final files = await l10nDir.list().toList();
      for (final file in files) {
        if (file is File && file.path.endsWith('.arb.mustache')) {
          // Read the file content
          String content = await file.readAsString();
          
          // Replace template variables
          content = content.replaceAll('{{app_name}}', appName);
          
          // Write to new .arb file
          final newPath = file.path.replaceAll('.arb.mustache', '.arb');
          final newFile = File(newPath);
          await newFile.writeAsString(content);
          
          // Delete the .mustache file
          await file.delete();
          
          context.logger.detail('Processed ${file.path} to $newPath');
        }
      }
    }
    
    progress.complete('ARB files processed successfully');
  } catch (e) {
    progress.fail('ARB processing failed: $e');
  }
}