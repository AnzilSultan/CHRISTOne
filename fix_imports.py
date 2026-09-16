import os
import re

files_to_fix = [
    (r"d:\Christ\Project\MainProject\lib\features\campus\data\models\application_model.dart", [
        ("import '../domain/entities/application.dart';", "import 'package:christone/features/campus/domain/entities/application.dart';")
    ]),
    (r"d:\Christ\Project\MainProject\lib\features\campus\data\models\event_model.dart", [
        ("import '../domain/entities/event.dart';", "import 'package:christone/features/campus/domain/entities/event.dart';")
    ]),
    (r"d:\Christ\Project\MainProject\lib\features\campus\data\models\project_model.dart", [
        ("import '../domain/entities/project.dart';", "import 'package:christone/features/campus/domain/entities/project.dart';")
    ]),
    (r"d:\Christ\Project\MainProject\lib\features\campus\data\repositories\campus_repository.dart", [
        ("import '../domain/entities/project.dart';", "import 'package:christone/features/campus/domain/entities/project.dart';"),
        ("import '../domain/entities/event.dart';", "import 'package:christone/features/campus/domain/entities/event.dart';"),
        ("import '../domain/entities/application.dart';", "import 'package:christone/features/campus/domain/entities/application.dart';"),
        ("import '../domain/repositories/campus_repository_interface.dart';", "import 'package:christone/features/campus/domain/repositories/campus_repository_interface.dart';"),
        ("import '../models/project_model.dart';", "import '../models/project_model.dart';"), # This one is actually fine since it's in data/repositories, going to data/models
        ("import '../models/event_model.dart';", "import '../models/event_model.dart';"),
        ("import '../models/application_model.dart';", "import '../models/application_model.dart';")
    ]),
    (r"d:\Christ\Project\MainProject\lib\features\campus\presentation\providers\campus_provider.dart", [
        ("import '../domain/repositories/campus_repository_interface.dart';", "import 'package:christone/features/campus/domain/repositories/campus_repository_interface.dart';"),
        ("import '../data/repositories/campus_repository.dart';", "import 'package:christone/features/campus/data/repositories/campus_repository.dart';"),
        ("import '../domain/entities/project.dart';", "import 'package:christone/features/campus/domain/entities/project.dart';"),
        ("import '../domain/entities/event.dart';", "import 'package:christone/features/campus/domain/entities/event.dart';"),
        ("import '../domain/entities/application.dart';", "import 'package:christone/features/campus/domain/entities/application.dart';")
    ])
]

for file_path, replacements in files_to_fix:
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    for old_str, new_str in replacements:
        content = content.replace(old_str, new_str)
        
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
        
print("Replacements done.")
