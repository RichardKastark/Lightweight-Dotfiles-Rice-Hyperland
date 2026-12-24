# pkg-audit - Audit explicitly installed Arch Linux packages by age.
#
# Lists explicitly installed official repository packages (Pacman) and external
# packages (AUR / local) that have not been updated for at least N months
# (default: 6), sorted from oldest (top) to newest within the cutoff (bottom).
#
# Sources used:
#   - Pacman sync DB (`pacman -Sl`) to resolve repository names (core, extra, multilib, ...).
#   - Local package DB (`pacman -Qi`) for native package `Build Date` and fallback timestamps.
#   - AUR RPC v5 (`aur.archlinux.org`) for live `LastModified`, `Maintainer`, and `OutOfDate` metadata.
#
# Usage:
#   pkg-audit [MONTHS]
#   pkg-audit --help

function pkg-audit --description 'List explicitly installed packages unmaintained for >= N months (oldest first)'
    set -l months 6

    for arg in $argv
        switch $arg
            case -h --help
                echo "Usage: pkg-audit [MONTHS]"
                echo ""
                echo "List explicitly installed packages that have not been updated for at least"
                echo "MONTHS months (default: 6), ordered from oldest (top) to newest (bottom)."
                echo ""
                echo "Columns:"
                echo "  PACKAGE   Explicitly installed package name (pacman -Qne / -Qme)"
                echo "  SOURCE    AUR, Local, or Pacman (<repository>: core, extra, multilib, ...)"
                echo "  UPDATED   Last AUR PKGBUILD update (or Pacman Build Date)"
                echo "  AGE       Elapsed time since last update"
                echo "  VERSION   Currently installed version"
                echo "  STATUS    AUR health flags (ORPHAN, OUT-OF-DATE, NOT IN AUR, local date)"
                echo ""
                echo "Options:"
                echo "  -h, --help  Show this help message and exit"
                return 0
            case '*'
                if string match -qr '^[1-9][0-9]*$' -- $arg
                    set months $arg
                else
                    echo "pkg-audit: invalid argument '$arg' (expected a positive integer or --help)" >&2
                    return 1
                end
        end
    end

    python3 -c '
import calendar
import datetime
import json
import subprocess
import sys
import urllib.parse
import urllib.request

months = int(sys.argv[1])
now = datetime.datetime.now(datetime.timezone.utc)

# Subtract N calendar months from current UTC date, clamping end-of-month days.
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


def parse_qi(pkg_list: list[str]) -> list[dict[str, str]]:
    """Query `pacman -Qi` for a package list and parse key-value blocks."""
    if not pkg_list:
        return []
    out = subprocess.check_output(
        ["pacman", "-Qi", *pkg_list], env={"LC_ALL": "C"}
    ).decode(errors="replace")
    blocks = []
    for block in out.strip().split("\n\n"):
        info: dict[str, str] = {}
        for line in block.splitlines():
            if ":" in line and not line.startswith(" "):
                k, v = line.split(":", 1)
                info[k.strip()] = v.strip()
        if info:
            blocks.append(info)
    return blocks


# Build a lookup map of installed native package -> repository name (core, extra, multilib, ...).
repo_map: dict[str, str] = {}
sl_out = subprocess.check_output(["pacman", "-Sl"], env={"LC_ALL": "C"}).decode(
    errors="replace"
)
for line in sl_out.splitlines():
    parts = line.split()
    if len(parts) >= 4 and parts[3].startswith("[installed"):
        repo_map.setdefault(parts[1], parts[0])

rows = []

# 1. Explicit native repository packages (Pacman).
native_pkgs = (
    subprocess.check_output(["pacman", "-Qneq"], env={"LC_ALL": "C"})
    .decode()
    .split()
)
for info in parse_qi(native_pkgs):
    name = info.get("Name", "")
    bd_str = info.get("Build Date", "")
    try:
        dt = datetime.datetime.strptime(
            bd_str, "%a %b %d %H:%M:%S %Y"
        ).astimezone(datetime.timezone.utc)
    except ValueError:
        continue
    if dt <= cutoff:
        repo = repo_map.get(name, "unknown")
        rows.append((dt, name, f"Pacman ({repo})", info.get("Version", ""), []))

# 2. Explicit foreign packages (AUR / locally built).
foreign_pkgs = (
    subprocess.check_output(["pacman", "-Qmeq"], env={"LC_ALL": "C"})
    .decode()
    .split()
)
aur_data: dict[str, dict] = {}
aur_online = False
if foreign_pkgs:
    try:
        # Query AUR RPC v5 in batches of 100 to keep URL lengths bounded.
        for i in range(0, len(foreign_pkgs), 100):
            batch = foreign_pkgs[i : i + 100]
            qs = "&".join("arg[]=" + urllib.parse.quote(p) for p in batch)
            url = f"https://aur.archlinux.org/rpc/v5/info?{qs}"
            with urllib.request.urlopen(url, timeout=10) as resp:
                for item in json.load(resp).get("results", []):
                    aur_data[item["Name"]] = item
        aur_online = True
    except Exception:
        # Fall back to local pacman Build Date when offline or if AUR is unreachable.
        aur_online = False

    for info in parse_qi(foreign_pkgs):
        name = info.get("Name", "")
        ver = info.get("Version", "")
        notes: list[str] = []
        if aur_online and name in aur_data:
            item = aur_data[name]
            dt = datetime.datetime.fromtimestamp(
                item["LastModified"], tz=datetime.timezone.utc
            )
            src = "AUR"
            if not item.get("Maintainer"):
                notes.append("ORPHAN")
            if item.get("OutOfDate"):
                notes.append("OUT-OF-DATE")
        else:
            bd_str = info.get("Build Date", "")
            try:
                dt = datetime.datetime.strptime(
                    bd_str, "%a %b %d %H:%M:%S %Y"
                ).astimezone(datetime.timezone.utc)
            except ValueError:
                continue
            if aur_online:
                src = "Local"
                notes.append("NOT IN AUR")
            else:
                src = "AUR (offline)"
                notes.append("local date")
        if dt <= cutoff:
            rows.append((dt, name, src, ver, notes))

# Sort oldest first (longest unmaintained at the top).
rows.sort(key=lambda r: r[0])

use_color = sys.stdout.isatty()
BOLD = "\033[1m" if use_color else ""
DIM = "\033[2m" if use_color else ""
CYAN = "\033[36m" if use_color else ""
MAGENTA = "\033[35m" if use_color else ""
YELLOW = "\033[33m" if use_color else ""
RED = "\033[31m" if use_color else ""
RESET = "\033[0m" if use_color else ""

print(
    f"{BOLD}Explicit packages unmaintained for >= {months} months "
    f"(cutoff: {cutoff:%Y-%m-%d}){RESET}"
)
if not rows:
    print("No packages match this criteria.")
    sys.exit(0)

w_name = max(len("PACKAGE"), *(len(r[1]) for r in rows))
w_src = max(len("SOURCE"), *(len(r[2]) for r in rows))
w_ver = max(len("VERSION"), *(len(r[3]) for r in rows))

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

aur_cnt = 0
pac_cnt = 0
for dt, name, src, ver, notes in rows:
    age = fmt_age(dt)
    if src.startswith("AUR"):
        src_col = MAGENTA
        aur_cnt += 1
    elif src.startswith("Local"):
        src_col = RED
    else:
        src_col = CYAN
        pac_cnt += 1

    note_str = ", ".join(notes)
    note_col = RED if any(k in note_str for k in ("ORPHAN", "NOT IN AUR")) else YELLOW
    print(
        f"{name:<{w_name}}  {src_col}{src:<{w_src}}{RESET}  "
        f"{dt:%Y-%m-%d}  {age:<10}  {DIM}{ver:<{w_ver}}{RESET}  "
        f"{note_col}{note_str}{RESET}"
    )

local_cnt = len(rows) - pac_cnt - aur_cnt
extra_local = f", {local_cnt} Local" if local_cnt else ""
print(
    f"\n{DIM}Total: {len(rows)} packages "
    f"({pac_cnt} Pacman, {aur_cnt} AUR{extra_local}){RESET}"
)
' $months
end
