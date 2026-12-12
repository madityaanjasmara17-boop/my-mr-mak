# exec this first in every MCP call: helpers do not survive between calls.
_R = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
exec(open(_R + r"\.agents\skills\blender-mcp-character\scripts\charkit.py", encoding="utf8").read(), globals())
exec(open(_R + r"\workspace\2026-11-01_witch-figure-parts\assets\blender\steps\witchlib.py", encoding="utf8").read(), globals())


def step(name):
    exec(open(ROOT + "\\assets\\blender\\steps\\" + name, encoding="utf8").read(), globals())
