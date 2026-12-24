# ram-top - Real RAM (PSS) and Linux memory breakdown monitor.
#
# Displays a concise breakdown of Linux memory (/proc/meminfo + zram) and ranks
# running applications by Proportional Set Size (PSS) from /proc/<pid>/smaps_rollup.
# Unlike RSS (shown by top/htop/btop per process), PSS divides shared libraries
# proportionally across subprocesses so multi-process apps (Chrome, Electron,
# QtWebEngine) are measured accurately without double-counting.
#
# Usage:
#   ram-top [OPTIONS] [LIMIT]
#   ram-top --help

function ram-top --description 'Show real Linux RAM breakdown and top applications by PSS'
    set -l limit 15
    set -l by_proc 0

    for arg in $argv
        switch $arg
            case -h --help
                echo "Usage: ram-top [OPTIONS] [LIMIT]"
                echo ""
                echo "Show Linux memory breakdown (/proc/meminfo + zram) and top applications"
                echo "ranked by real Proportional Set Size (PSS) instead of inflated RSS."
                echo ""
                echo "Columns:"
                echo "  APPLICATION  Grouped application name (or PID + process with --procs)"
                echo "  PSS          Proportional Set Size (real RAM share, no double-counting)"
                echo "  RSS          Resident Set Size sum (for comparison with btop/htop)"
                echo "  %RAM         PSS share of total usable RAM"
                echo "  PROCS        Number of processes grouped into this application"
                echo ""
                echo "Options:"
                echo "  -p, --procs  List individual processes (PIDs) instead of grouping by app"
                echo "  -a, --all    Show all entries instead of limiting output"
                echo "  -h, --help   Show this help message and exit"
                echo ""
                echo "Arguments:"
                echo "  LIMIT        Maximum rows to display (positive integer, default: 15)"
                return 0
            case -p --procs
                set by_proc 1
            case -a --all
                set limit 0
            case '*'
                if string match -qr '^[1-9][0-9]*$' -- $arg
                    set limit $arg
                else
                    echo "ram-top: invalid argument '$arg' (expected a positive integer, --procs, --all, or --help)" >&2
                    return 1
                end
        end
    end

    python3 -c '
import collections
import os
import subprocess
import sys

limit = int(sys.argv[1])
by_proc = sys.argv[2] == "1"


def fmt_mib(kib: float) -> str:
    mib = kib / 1024.0
    if mib >= 1024.0:
        return f"{mib / 1024.0:.2f} GiB"
    return f"{mib:.1f} MiB"


def read_meminfo() -> dict[str, int]:
    info: dict[str, int] = {}
    with open("/proc/meminfo", encoding="utf-8") as fh:
        for line in fh:
            if ":" not in line:
                continue
            key, val = line.split(":", 1)
            parts = val.split()
            if parts and parts[0].isdigit():
                info[key.strip()] = int(parts[0])
    return info


def classify_app(comm: str, cmd: str) -> str:
    low = cmd.lower()
    if "/google/chrome/chrome" in low:
        return "Google Chrome"
    if "/chromium/chromium" in low or "/chromium/chrome" in low:
        return "Chromium"
    if "brave" in low and ("/brave" in low or "brave-browser" in low):
        return "Brave"
    if "firefox" in low and "/firefox" in low:
        return "Firefox"
    if "librewolf" in low:
        return "LibreWolf"
    if "/antigravity/" in low or "sidecars/" in low:
        return "Antigravity"
    if "obsidian" in low:
        return "Obsidian"
    if "visual-studio-code" in low or "/code/" in low:
        return "VS Code"
    if "positron" in low:
        return "Positron"
    if "zotero" in low:
        return "Zotero"
    if "zapzap" in low:
        return "ZapZap"
    if comm == "anki" or "--application-name=anki" in low or "qtwebengine" in low:
        return "Anki / QtWebEngine"
    if "soffice.bin" in comm or "libreoffice" in low:
        return "LibreOffice"
    if "prismlauncher" in low:
        return "Prism Launcher"
    if "rstudio" in low:
        return "RStudio"
    if "dockerd" in comm or "containerd" in comm:
        return "Docker / containerd"
    if "pipewire" in comm or "wireplumber" in comm:
        return "PipeWire / WirePlumber"
    if "xdg-desktop-por" in comm or "xdg-document" in comm or "xdg-permission" in comm:
        return "XDG Portals"
    if "dbus-broker" in comm:
        return "D-Bus Broker"
    if "speech-dispatch" in comm or comm.startswith("sd_"):
        return "Speech Dispatcher"
    return comm


def get_zram_summary() -> str | None:
    try:
        out = subprocess.check_output(
            ["zramctl", "--noheadings", "--output=NAME,ALGORITHM,DISKSIZE,DATA,COMPR"],
            env={"LC_ALL": "C"},
            stderr=subprocess.DEVNULL,
        ).decode(errors="replace").strip()
    except Exception:
        return None
    if not out:
        return None
    lines = []
    for row in out.splitlines():
        parts = row.split()
        if len(parts) >= 5:
            name, algo, disk, data, compr = parts[:5]
            lines.append(f"{name} ({algo}, max {disk}): {data} -> {compr} compressed")
    return " | ".join(lines) if lines else None


mem = read_meminfo()
mem_total = mem.get("MemTotal", 0)
mem_avail = mem.get("MemAvailable", 0)
mem_used_avail = max(0, mem_total - mem_avail)
anon = mem.get("AnonPages", 0)
shmem = mem.get("Shmem", 0)
sunrecl = mem.get("SUnreclaim", 0)
kstack = mem.get("KernelStack", 0)
ptables = mem.get("PageTables", 0)
real_non_recl = anon + shmem + sunrecl + kstack + ptables
page_cache = mem.get("Cached", 0) + mem.get("Buffers", 0) + mem.get("SReclaimable", 0)
swap_total = mem.get("SwapTotal", 0)
swap_used = max(0, swap_total - mem.get("SwapFree", 0))

# Aggregate PSS & RSS across all readable processes
entries: dict[str, list[int]] = collections.defaultdict(lambda: [0, 0, 0])
total_pss = 0
fallback_rss_count = 0

for pid in os.listdir("/proc"):
    if not pid.isdigit():
        continue
    try:
        with open(f"/proc/{pid}/comm", encoding="utf-8", errors="replace") as fh:
            comm = fh.read().strip()
        with open(f"/proc/{pid}/cmdline", "rb") as fh:
            cmd = fh.read().replace(b"\x00", b" ").decode(errors="replace").strip()
    except OSError:
        continue

    pss = 0
    rss = 0
    try:
        with open(f"/proc/{pid}/smaps_rollup", encoding="utf-8") as fh:
            for line in fh:
                if line.startswith("Pss:"):
                    pss = int(line.split()[1])
                elif line.startswith("Rss:"):
                    rss = int(line.split()[1])
    except PermissionError:
        # Root-owned processes cannot expose smaps_rollup to unprivileged users;
        # fall back to VmRSS from /proc/<pid>/status.
        fallback_rss_count += 1
        try:
            with open(f"/proc/{pid}/status", encoding="utf-8") as fh:
                for line in fh:
                    if line.startswith("VmRSS:"):
                        rss = int(line.split()[1])
                        break
        except OSError:
            continue
        pss = rss
    except OSError:
        continue

    if pss == 0 and rss == 0:
        continue

    total_pss += pss
    key = f"{comm} ({pid})" if by_proc else classify_app(comm, cmd)
    entries[key][0] += pss
    entries[key][1] += rss
    entries[key][2] += 1

ranked = sorted(entries.items(), key=lambda kv: kv[1][0], reverse=True)
if limit > 0:
    shown = ranked[:limit]
else:
    shown = ranked

use_color = sys.stdout.isatty()
BOLD = "\033[1m" if use_color else ""
DIM = "\033[2m" if use_color else ""
CYAN = "\033[36m" if use_color else ""
GREEN = "\033[32m" if use_color else ""
YELLOW = "\033[33m" if use_color else ""
RESET = "\033[0m" if use_color else ""

print(f"{BOLD}Linux Memory Breakdown (Total usable: {fmt_mib(mem_total)}){RESET}")
print(
    f"  {GREEN}Available{RESET}         : {fmt_mib(mem_avail):>10s}  "
    f"{DIM}(immediately usable without OOM){RESET}"
)
print(
    f"  {YELLOW}Used (Waybar/free){RESET}: {fmt_mib(mem_used_avail):>10s}  "
    f"{DIM}(MemTotal - MemAvailable){RESET}"
)
print(
    f"  {CYAN}Real Non-Recl.{RESET}    : {fmt_mib(real_non_recl):>10s}  "
    f"{DIM}(Apps {fmt_mib(anon)} + Shmem {fmt_mib(shmem)} + Kernel {fmt_mib(sunrecl + kstack + ptables)}){RESET}"
)
print(
    f"  {DIM}Page Cache/Buffers: {fmt_mib(page_cache):>10s}  "
    f"(reclaimable disk cache){RESET}"
)
zram_str = get_zram_summary()
if zram_str:
    print(f"  {DIM}Swap / ZRAM       : {fmt_mib(swap_used):>10s} / {fmt_mib(swap_total)}  [{zram_str}]{RESET}")
elif swap_total > 0:
    print(f"  {DIM}Swap              : {fmt_mib(swap_used):>10s} / {fmt_mib(swap_total)}{RESET}")

print()
col_title = "PROCESS (PID)" if by_proc else "APPLICATION"
w_name = max(len(col_title), *(len(k) for k, _ in shown)) if shown else len(col_title)
header = (
    f"{BOLD}"
    + col_title.ljust(w_name)
    + "  "
    + "PSS".rjust(10)
    + "  "
    + "RSS".rjust(10)
    + "  "
    + "%RAM".rjust(6)
    + "  "
    + "PROCS".rjust(5)
    + f"{RESET}"
)
print(header)
sep = "-" * (w_name + 39)
print(f"{DIM}{sep}{RESET}")

for name, (pss, rss, cnt) in shown:
    pct = (pss / mem_total * 100.0) if mem_total else 0.0
    col = YELLOW if pss >= 1024 * 1024 else (CYAN if pss >= 256 * 1024 else "")
    print(
        f"{name:<{w_name}}  {col}{fmt_mib(pss):>10s}{RESET}  "
        f"{DIM}{fmt_mib(rss):>10s}{RESET}  {pct:5.1f}%  {cnt:5d}"
    )

note = f" ({fallback_rss_count} root procs via VmRSS)" if fallback_rss_count else ""
print(
    f"\n{DIM}Total userspace PSS: {fmt_mib(total_pss)} across "
    f"{sum(v[2] for v in entries.values())} processes{note}{RESET}"
)
' $limit $by_proc
end
