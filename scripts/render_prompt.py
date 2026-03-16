#!/usr/bin/env python3
import sys
from pathlib import Path

if len(sys.argv) != 4:
    print("Usage: render_prompt.py <template> <feature_name> <request_text>")
    sys.exit(1)

template_path = Path(sys.argv[1])
feature_name = sys.argv[2]
request_text = sys.argv[3]
project_root = Path(__file__).resolve().parents[1]

def read(rel: str) -> str:
    p = project_root / rel
    if p.exists():
        return p.read_text(encoding="utf-8")
    return f"[MISSING FILE: {rel}]"

mapping = {
    "{{PROJECT_ROOT}}": str(project_root),
    "{{FEATURE_NAME}}": feature_name,
    "{{REQUEST_TEXT}}": request_text,
    "{{SYSTEM_OVERVIEW}}": read(".ai/context/system-overview.md"),
    "{{SYSTEM_MAP}}": read(".ai/context/system-map.md"),
    "{{MODULE_BOUNDARIES}}": read(".ai/context/module-boundaries.md"),
    "{{CODING_STANDARDS}}": read(".ai/context/coding-standards.md"),
    "{{TESTING_STRATEGY}}": read(".ai/context/testing-strategy.md"),
    "{{REQUIREMENTS}}": read(f"openspec/specs/{feature_name}/requirements.md"),
    "{{DESIGN}}": read(f"openspec/specs/{feature_name}/design.md"),
    "{{TASKS}}": read(f"openspec/specs/{feature_name}/tasks.md"),
    "{{VALIDATION}}": read(f"openspec/specs/{feature_name}/validation.md"),
    "{{ARCHIVE}}": read(f"openspec/specs/{feature_name}/archive.md"),
    "{{TEST_OUTPUT}}": read(".ai-run/results/test-output.txt"),
    "{{GIT_DIFF}}": read(".ai-run/results/git.diff"),
}
content = template_path.read_text(encoding="utf-8")
for k, v in mapping.items():
    content = content.replace(k, v)
print(content)
