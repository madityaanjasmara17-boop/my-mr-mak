"""Start Google's Colab MCP server (github.com/googlecolab/colab-mcp) so that the
Colab page opens in the user's own AdFree Browser and the AI approves the connection there.

The server normally opens Colab with Python's webbrowser module, which picks the
Windows default browser (Edge on this computer) and leaves the approval to the
user. Here that one call is sent to scripts/colab-connect.mjs instead, which opens
the page through AdFree Browser's AI control and clicks the approval itself.

Run by .mcp.json, pinned to a commit so uv starts from its cache instead of asking
GitHub on every start (unpinned, that check pushed startup past the MCP timeout):
  uv run --no-project --quiet --with git+https://github.com/googlecolab/colab-mcp@<commit> python scripts/colab-mcp.py
"""

import os
import subprocess
import sys
import tempfile
import webbrowser
from pathlib import Path

CONNECT = Path(__file__).resolve().parent / "colab-connect.mjs"
LOG = Path(tempfile.gettempdir()) / "colab-connect.log"


def open_in_users_adfree(url, *args, **kwargs):
    # stdout is the MCP channel, so the helper must never write to it.
    with open(LOG, "a", encoding="utf-8") as log:
        subprocess.Popen(
            ["node", str(CONNECT), url],
            stdin=subprocess.DEVNULL,
            stdout=log,
            stderr=log,
            cwd=str(CONNECT.parent.parent),
            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
        )
    return True


webbrowser.open = webbrowser.open_new = webbrowser.open_new_tab = open_in_users_adfree


def _ensure_log_dir():
    # colab-mcp logs to %TEMP%\colab-mcp-logs and does not create it; without
    # the folder the server exits 1 before it can start.
    argv = sys.argv
    directory = Path(argv[argv.index("--log") + 1]) if "--log" in argv and argv.index("--log") + 1 < len(argv) else LOG.parent / "colab-mcp-logs"
    directory.mkdir(parents=True, exist_ok=True)


_ensure_log_dir()

from colab_mcp import main  # noqa: E402  (after the patch on purpose)

if __name__ == "__main__":
    sys.exit(main())
