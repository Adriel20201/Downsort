import ast
import sys

with open(sys.argv[1]) as f:
    src = f.read()

tree = ast.parse(src)
for node in ast.walk(tree):
    if isinstance(node, ast.Assign) and any(getattr(t, "id", "") == "EXTENSIONS" for t in node.targets):
        d = ast.literal_eval(node.value)
        for cat, exts in d.items():
            items = ", ".join(sorted(exts))
            print(f"  {cat}:\n    {items}")
        break
