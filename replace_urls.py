import os
import re

directory = 'lib'
import_statement = "import 'package:mobilebibitnesia/core/config/api_config.dart';\n"

for root, _, files in os.walk(directory):
    for file in files:
        if file.endswith('.dart') and file != 'api_config.dart':
            filepath = os.path.join(root, file)
            with open(filepath, 'r', encoding='utf-8') as f:
                content = f.read()
            
            original_content = content
            
            # Replace static const String baseUrl = 'http://192.168.168.69:8000/api';
            # Note: There might be commented lines like //static const String baseUrl = ... which we should leave as is or replace.
            # It's better to just replace the IP string in those commented lines too, to avoid confusion.
            # But we can just target the active line:
            content = re.sub(
                r"static\s+const\s+String\s+baseUrl\s*=\s*'http://192\.168\.168\.69:8000/api'\s*(;//hotspot|;//wifi|;)?",
                r"static const String baseUrl = ApiConfig.baseUrl;",
                content
            )

            # Also replace the commented ones so they are consistent, although the regex below will catch them.
            content = re.sub(
                r"'http://192\.168\.168\.69:8000/api'",
                r"ApiConfig.baseUrl",
                content
            )

            content = re.sub(
                r"'http://192\.168\.168\.69:8000/api(/[^']*)'",
                r"'${ApiConfig.baseUrl}\1'",
                content
            )

            # Replace storage urls
            content = re.sub(
                r"'http://192\.168\.168\.69:8000/storage/([^']*)'",
                r"'${ApiConfig.storageUrl}/\1'",
                content
            )
            content = re.sub(
                r"'http://192\.168\.168\.69:8000/storage([^']*)'",
                r"'${ApiConfig.storageUrl}\1'",
                content
            )
            
            # Replace img urls
            content = re.sub(
                r"'http://192\.168\.168\.69:8000/img/([^']*)'",
                r"'${ApiConfig.imgUrl}/\1'",
                content
            )

            if content != original_content:
                # Add import if not present
                if "import 'package:mobilebibitnesia/core/config/api_config.dart';" not in content:
                    lines = content.split('\n')
                    last_import = -1
                    for i, line in enumerate(lines):
                        if line.startswith('import '):
                            last_import = i
                    if last_import != -1:
                        lines.insert(last_import + 1, "import 'package:mobilebibitnesia/core/config/api_config.dart';")
                    else:
                        lines.insert(0, "import 'package:mobilebibitnesia/core/config/api_config.dart';")
                    content = '\n'.join(lines)
                
                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write(content)
                print(f"Updated {filepath}")
