# pkg-audit-flatpak - Audit installed Flatpak applications by maintenance age.
#
# Lists installed Flatpak applications (or all refs with --all) that have not
# been updated on their remote for at least N months (default: 6), sorted from
# oldest (top) to newest within the cutoff (bottom).
#
# Sources used:
#   - `flatpak list` to enumerate installed refs, origins, and scope (user/system).
#   - `flatpak remote-info` (online) for upstream commit Date, Version, and EOL status.
#   - `flatpak info` (local fallback) when offline or when no remote is configured.
#
# Usage:
#   pkg-audit-flatpak [OPTIONS] [MONTHS]
#   pkg-audit-flatpak --help

function pkg-audit-flatpak --description 'List Flatpak apps unmaintained for >= N months (oldest first)'
    set -l months 6
    set -l include_all 0

    for arg in $argv
        switch $arg
            case -h --help
                echo "Usage: pkg-audit-flatpak [OPTIONS] [MONTHS]"
                echo ""
                echo "List installed Flatpak applications that have not been updated for at least"
                echo "MONTHS months (default: 6), ordered from oldest (top) to newest (bottom)."
                echo "Use 0 to list all installed Flatpaks regardless of age."
                echo ""
                echo "Columns:"
                echo "  PACKAGE   Flatpak application name (or ref ID)"
                echo "  SOURCE    Flatpak (<origin> / <user|system>)"
                echo "  UPDATED   Latest upstream commit date (or local install date if offline)"
                echo "  AGE       Elapsed time since last update"
                echo "  VERSION   Currently installed version (or branch if unversioned)"
                echo "  STATUS    Health flags (EOL, UPDATE AVAILABLE, NOT ON REMOTE, local date)"
                echo ""
                echo "Options:"
                echo "  -a, --all   Include runtimes and extensions in addition to applications"
                echo "  -h, --help  Show this help message and exit"
                return 0
            case -a --all
                set include_all 1
            case '*'
                if string match -qr '^[0-9]+$' -- $arg
                    set months $arg
                else
                    echo "pkg-audit-flatpak: invalid argument '$arg' (expected a non-negative integer, --all, or --help)" >&2
                    return 1
                end
        end
    end

    if not command -q flatpak
        echo "pkg-audit-flatpak: 'flatpak' command not found" >&2
        return 1
    end

    python3 -c '
import calendar
import datetime
import subprocess
import sys

months = int(sys.argv[1])
include_all = sys.argv[2] == "1"
now = datetime.datetime.now(datetime.timezone.utc)

# Subtract N calendar months from current UTC date, clamping end-of-month days.
if months == 0:
    cutoff = now
else:
    total_months = now.year * 12 + (now.month - 1) - months
    y, m_zero = divmod(total_months, 12)
    m = m_zero + 1
    d = min(now.day, calendar.monthrange(y, m)[1])
    cutoff = now.replace(year=y, month=m, day=d)


def fmt_age(dt: datetime.datetime) -> str:
    """Format elapsed calendar age as Xy Ym (>= 1 year) or Xm Yd (< 1 year)."""
    y1, m1, d1 = dt.year, dt.month, dt.day
    y2, m2, d2 = now.year, now.month, now.day
    if d2 < d1:
        m2 -= 1
        if m2 == 0:
            m2 = 12
            y2 -= 1
        d2 += calendar.monthrange(y2, m2)[1]
    days = d2 - d1
    if m2 < m1:
        m2 += 12
        y2 -= 1
    mos = m2 - m1
    years = y2 - y1
    if years > 0:
        return f"{years}y {mos}m"
    return f"{mos}m {days}d"


def parse_kv(text: str) -> dict[str, str]:
    """Parse `flatpak info` / `flatpak remote-info` key-value lines (lowercased keys)."""
    data: dict[str, str] = {}
    for line in text.splitlines():
        if ":" in line:
            k, v = line.split(":", 1)
            key = k.strip().lower()
            if key:
                data[key] = v.strip()
    return data


def parse_date(date_str: str) -> datetime.datetime | None:
    """Parse Flatpak timestamp strings (e.g. `2026-12-14 22:57:45 +0000`)."""
    for fmt in ("%Y-%m-%d %H:%M:%S %z", "%Y-%m-%d %H:%M:%S"):
        try:
            dt = datetime.datetime.strptime(date_str.strip(), fmt)
            if dt.tzinfo is None:
                dt = dt.replace(tzinfo=datetime.timezone.utc)
            return dt.astimezone(datetime.timezone.utc)
        except ValueError:
            continue
    return None


list_cmd = [
    "flatpak",
    "list",
    "--columns=ref,application,name,version,branch,origin,installation",
]
if not include_all:
    list_cmd.insert(2, "--app")

list_out = subprocess.check_output(
    list_cmd, env={"LC_ALL": "C"}, stdin=subprocess.DEVNULL
).decode(errors="replace")

rows = []
for line in list_out.splitlines():
    if not line.strip():
        continue
    cols = line.split("\t")
    while len(cols) < 7:
        cols.append("")
    ref, app_id, name, version, branch, origin, installation = [c.strip() for c in cols[:7]]
    if not ref:
        continue

    scope_flag = "--user" if installation == "user" else "--system"
    display_name = name or app_id or ref
    installed_ver = version or branch or "-"

    # Query local metadata for commit hash, fallback date, and local EOL flag.
    local_kv: dict[str, str] = {}
    try:
        local_out = subprocess.check_output(
            ["flatpak", "info", scope_flag, ref],
            env={"LC_ALL": "C"},
            stdin=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        ).decode(errors="replace")
        local_kv = parse_kv(local_out)
    except subprocess.CalledProcessError:
        pass

    # Query remote metadata for latest upstream commit date and EOL status.
    remote_kv: dict[str, str] = {}
    remote_ok = False
    if origin:
        try:
            remote_out = subprocess.check_output(
                ["flatpak", "remote-info", scope_flag, origin, ref],
                env={"LC_ALL": "C"},
                stdin=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                timeout=15,
            ).decode(errors="replace")
            remote_kv = parse_kv(remote_out)
            remote_ok = True
        except Exception:
            remote_ok = False

    notes: list[str] = []
    dt = None
    if remote_ok:
        dt = parse_date(remote_kv.get("date", ""))
        if "end-of-life" in remote_kv or "end-of-life-rebase" in remote_kv:
            notes.append("EOL")
        local_commit = local_kv.get("commit", "")
        remote_commit = remote_kv.get("commit", "")
        if local_commit and remote_commit and local_commit != remote_commit:
            rem_ver = remote_kv.get("version", "")
            if rem_ver and rem_ver != installed_ver:
                notes.append(f"UPDATE AVAILABLE ({rem_ver})")
            else:
                notes.append("UPDATE AVAILABLE")
    if dt is None:
        dt = parse_date(local_kv.get("date", ""))
        if "end-of-life" in local_kv or "end-of-life-rebase" in local_kv:
            notes.append("EOL")
        if origin:
            notes.append("local date")
        else:
            notes.append("NO REMOTE")

    if dt is None:
        continue

    if dt <= cutoff:
        orig = origin or "local"
        inst = installation or "?"
        src = f"Flatpak ({orig} / {inst})"
        rows.append((dt, display_name, app_id, src, installed_ver, notes))

# Sort oldest first (longest unmaintained at the top).
rows.sort(key=lambda r: r[0])

use_color = sys.stdout.isatty()
BOLD = "\033[1m" if use_color else ""
DIM = "\033[2m" if use_color else ""
CYAN = "\033[36m" if use_color else ""
YELLOW = "\033[33m" if use_color else ""
RED = "\033[31m" if use_color else ""
RESET = "\033[0m" if use_color else ""

kind_label = "refs" if include_all else "applications"
print(
    f"{BOLD}Flatpak {kind_label} unmaintained for >= {months} months "
    f"(cutoff: {cutoff:%Y-%m-%d}){RESET}"
)
if not rows:
    print("No Flatpak packages match this criteria.")
    sys.exit(0)

w_name = max(len("PACKAGE"), *(len(r[1]) for r in rows))
w_src = max(len("SOURCE"), *(len(r[3]) for r in rows))
w_ver = max(len("VERSION"), *(len(r[4]) for r in rows))

header = (
    f"{BOLD}"
    + "PACKAGE".ljust(w_name)
    + "  "
    + "SOURCE".ljust(w_src)
    + "  "
    + "UPDATED".ljust(10)
    + "  "
    + "AGE".ljust(10)
    + "  "
    + "VERSION".ljust(w_ver)
    + f"  STATUS{RESET}"
)
print(header)
sep = "-" * (w_name + w_src + w_ver + 36)
print(f"{DIM}{sep}{RESET}")

for dt, name, _app_id, src, ver, notes in rows:
    age = fmt_age(dt)
    note_str = ", ".join(notes)
    note_col = RED if any(k in note_str for k in ("EOL", "NO REMOTE")) else YELLOW
    print(
        f"{name:<{w_name}}  {CYAN}{src:<{w_src}}{RESET}  "
        f"{dt:%Y-%m-%d}  {age:<10}  {DIM}{ver:<{w_ver}}{RESET}  "
        f"{note_col}{note_str}{RESET}"
    )

print(f"\n{DIM}Total: {len(rows)} Flatpak {kind_label}{RESET}")
' $months $include_all
end
