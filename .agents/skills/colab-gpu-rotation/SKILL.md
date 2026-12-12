---
name: colab-gpu-rotation
description: Mandatory whenever Google Colab reports a GPU usage limit ("Cannot connect to GPU backend", "You cannot currently connect to a GPU due to usage limits", "Tidak dapat terhubung ke backend GPU", "batas penggunaan") or too many sessions, when a GPU runtime cannot be had, and before choosing which Google account opens Colab, even when the user does not mention it. Switches the work to the next free Google account in the user's rotation by itself, skipping accounts in use right now (another agent's colab-mcp tab, or a notebook with a running runtime, such as the user's own work) so a running session is never disturbed, writes the limited account and the moment in a limit log, and removes it from the log - usable again - once 24 hours have passed in real time (internet clock, not the laptop's uptime or clock) with scripts/colab-accounts.mjs. Also use for "ganti akun colab", "akun colab kena limit", "akun sedang dipakai", "tambah akun colab", "catatan limit gpu", "akun mana yang kena limit".
card-type: any
---

# Switch Colab accounts when the GPU limit is hit

The user signs in to several Google accounts in their own AdFree Browser. Each account
is named by its **authuser number** and opened by changing that number in the
Colab address: `colab.research.google.com/?authuser=0`, `?authuser=1`,
`?authuser=3`. No password or email is needed: AdFree Browser keeps the sign-in. When
Colab's GPU usage limit hits one account, the work moves on to the next account by
itself, the limited account goes into the limit log, and 24 hours later it
leaves the log and joins the rotation again. All of it is kept by
[`scripts/colab-accounts.mjs`](../../../scripts/colab-accounts.mjs).

## Never collide with a session that is running

An account somebody is using is skipped, not shared. Every time
`open_colab_browser_connection` opens Colab, `scripts/colab-connect.mjs` first
reads the Colab tabs in the user's AdFree Browser and counts an account as **in use**
when it has:

- a colab-mcp page (address with `mcpProxyToken`, or the scratch notebook
  `notebooks/empty.ipynb`): another agent is working there;
- a notebook whose runtime is connected or connecting, or whose runtime state
  cannot be read: the user's own work, or an agent's. A notebook whose runtime
  is plainly disconnected uses no GPU and does not count;
- been picked by another agent in the last 60 seconds (the time colab-mcp waits
  for its page), so two agents starting together do not take the same account.

The first account that is neither limited nor in use is taken, made current
and the switch written to `history.jsonl` with the reason. Being in use is not
a limit: nothing goes into the limit log, and the account is simply free again
once its runtime or tab is gone. When no account is free, Colab is not opened
at all, so nothing running is touched: `open_colab_browser_connection` returns
false and `node scripts/colab-accounts.mjs list` says why (`BLOCKED: tidak ada
akun Colab yang bebas …`).

If Colab itself says the account has too many sessions (someone started using it
on another device), the hook or `detect` moves on to the next free account the
same way, without a limit entry.

Only colab-mcp tabs are ever closed by `close-tabs`; a notebook the user opened
is never closed, stopped or reconnected. Use on another computer or browser
cannot be seen from here; Colab's "too many sessions" message is the signal
then.

## Real time, not laptop time

Every limit is stored as an absolute UTC moment read from an **internet clock**
(the HTTP `Date` header of Google and Cloudflare, median of the sources that
answer), and expiry is checked against that clock again each time the log is
read. Nothing counts uptime, timers or how long a process or the laptop has been
running, so the 24 hours keep passing while the laptop sleeps or is shut down,
and a wrong laptop clock does not matter. Offline, the system calendar clock is
used (it also keeps running while the laptop is off), corrected by the last
offset measured against the internet clock. `node scripts/colab-accounts.mjs time`
shows the real time, its source and how far off the laptop clock is.

The log is pruned on every command of the script, every time
`open_colab_browser_connection` opens Colab, and after every colab-mcp tool call
(the colab hook asks the internet clock only when a limit may be over). So
whenever anything reads the log it is already current: an account whose 24 hours
are over is gone from it and usable.

## Where things are

```
%USERPROFILE%/.mrmak/colab/accounts.json   accounts (authuser numbers) in rotation order, the
                                           current one, the limit log (account, limitedAt, until, reason)
%USERPROFILE%/.mrmak/colab/history.jsonl   every add, limit, switch and release
```

Personal: outside the repository, never committed. `MRMAK_COLAB_DIR` moves it
(tests use this).

## Setting up the rotation (once)

The user signs in to each Google account in their AdFree Browser themselves (an agent
never signs in or types a password). Each account then has a number: the first
signed-in account is `authuser=0`, the next `authuser=1`, and so on, as Colab
shows in its address after choosing that account. Add the numbers in the order
they should be used:

```bash
node scripts/colab-accounts.mjs add 0 1 2 3
```

Colab is then opened at `?authuser=N` for the chosen account, and a Colab tab
belongs to the account in its address (no `authuser` = 0). The numbers follow
the order of sign-in in AdFree Browser (per profile): when the user signs an account out or adds one,
the numbers can shift; run `list` and fix the rotation with `remove`/`add`.
`--email` (with one number) only adds a label to `list`.

A notebook that needs `HF_TOKEN` needs it in the Colab **Secrets** of every
account in the rotation (Secrets belong to one Google account); the user adds
it. Results stay in each runtime's history
([result-history](../colab-ai-setup/references/result-history.md)) and are not
sent to Drive, so tell the user to pick and download what they want from the
limited account's history before its runtime is gone, if it still runs.

## When the limit is hit

The colab hook already logs the limit and switches when a `run_code_cell` (or a
failed colab-mcp call) carries Colab's limit message; its
`[colab-gpu-rotation]` note says what to do (it reads the Colab tabs to log the
account whose page shows the message, which matters when several agents work at
once). When the message shows in the page
instead (the dialog after Runtime → Change runtime type → GPU, a disconnect
banner) or the GPU check cell finds no GPU on a GPU runtime, run:

```bash
node scripts/colab-accounts.mjs detect
```

It reads the open Colab tabs in AdFree Browser, and on the limit message logs that
account and switches (`SWITCH: …`). If the message is clearly there but `detect`
cannot read it, `node scripts/colab-accounts.mjs limit --reason "<what Colab said>"`
does the same for the current account.

Then carry on with the next account, without asking:

1. `get_cells`, so the notebook is saved in `tools/colab/<name>/`
   ([colab-save-local](../colab-save-local/SKILL.md)). The cells stay readable
   even when the runtime is gone.
2. `node scripts/colab-accounts.mjs close-tabs <limited number>`: closes that
   account's colab-mcp tab (never the user's own notebooks). colab-mcp serves one
   Colab page at a time, so the old page must go.
3. `open_colab_browser_connection`: `scripts/colab-connect.mjs` opens Colab with
   the first free account and approves the connection. If it returns false, no
   account is free: run `list` and report its `BLOCKED:` line. If the colab-mcp
   tools do not come back after it, the server still holds the old page:
   `BLOCKED: colab-mcp perlu dihubungkan ulang (/mcp → colab-mcp → Reconnect)`.
4. Runtime → Change runtime type → GPU, then rebuild the cells from the saved
   `tools/colab/<name>/<name>.ipynb` (same order, same code) and run them from
   the top. The new runtime starts with an empty history.
5. Continue the task where it stopped. Mention the switch in one line of the
   final report (from which account to which), not as a separate stop.

## Other commands

| Command | What it does |
| --- | --- |
| `list` | accounts in order, `*` on the current one, each limit with since, until and time left, accounts in use and why, and which account a new connection would get |
| `current [--authuser]` | the account a new Colab connection would get now (free: not limited, not in use) |
| `use <N>` | make an account current by hand (the user's choice) |
| `release <N>` | take an account out of the limit log early, only when the user says it works again |
| `remove <N>` | take an account out of the rotation |
| `prune` | remove limits whose 24 hours are over (every command already does this) |
| `json` | the whole state with the real time, for other tools |

Exit code 3 with a `BLOCKED:` line means no account is left.

## Blockers

`BLOCKED:` and stop, after the notebook is saved:

- no account is free (all limited, or the rest in use by other agents or the
  user): give the line the script prints (it names when the first limit ends).
  Never take an account that is in use to get going;
- the rotation has no accounts and the GPU limit is hit:
  `BLOCKED: GPU Colab kena limit dan belum ada akun cadangan. Tambahkan nomor authuser-nya, misalnya node scripts/colab-accounts.mjs add 0 1 2`;
- the next account's Colab opens a Google sign-in page or asks for Secrets
  permission, or lacks a Secret the notebook needs (`HF_TOKEN`): the user does
  that themselves.

Never make a new Google account, sign in, or type a password or token for the
user.
