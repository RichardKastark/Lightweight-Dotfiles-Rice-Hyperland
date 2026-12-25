# storage-top - Arch Linux (Pacman/AUR) & Flatpak package storage auditor.
#
# Displays a disk & package-storage breakdown and ranks installed packages by:
#   - OWN:       Package's own installed size (no dependencies).
#   - EXCLUSIVE: Package + dependencies kept alive ONLY by it (~ `pacman -Rns` savings).
#   - FULL TREE: Package + entire transitive dependency closure (including shared deps).
#
# Also supports Flatpak apps & runtimes, filtering by source (--pacman/--aur/--flatpak),
# listing all individual packages including dependencies (--pkgs), and inspecting the
# exact exclusive vs. shared dependency breakdown of any package (--inspect <pkg>).
#
# Usage:
#   storage-top [OPTIONS] [LIMIT]
#   storage-top --inspect <PACKAGE>
#   storage-top --help

function storage-top --description 'Rank Arch (Pacman/AUR) & Flatpak packages by real disk footprint (OWN / EXCLUSIVE / FULL TREE)'
    set -l limit 15
    set -l mode explicit
    set -l sort_by ""
    set -l src_filter all
    set -l inspect_pkg ""

    set -l idx 1
    set -l total (count $argv)
    while test $idx -le $total
        set -l arg $argv[$idx]
        switch $arg
            case -h --help
                echo "Usage: storage-top [OPTIONS] [LIMIT]"
                echo "       storage-top --inspect <PACKAGE>"
                echo ""
                echo "Audit disk usage of installed Arch Linux (Pacman/AUR) and Flatpak packages."
                echo "Defaults to explicitly installed packages + Flatpak apps sorted by EXCLUSIVE."
                echo ""
                echo "Size Columns:"
                echo "  OWN        Package's own installed size (no dependencies)"
                echo "  EXCLUSIVE  OWN + dependencies used ONLY by this package (~ pacman -Rns savings)"
                echo "  FULL TREE  OWN + all transitive dependencies (includes shared libraries)"
                echo "  DEPS       Unique / total dependencies (u/t)"
                echo ""
                echo "Scope & Source Filters:"
                echo "  --explicit         Explicitly installed packages + Flatpak apps (default)"
                echo "  --pkgs, --deps     All individual packages (explicit + deps + orphans + runtimes)"
                echo "  --pacman           Only official Pacman repository packages"
                echo "  --aur              Only foreign / AUR packages"
                echo "  --flatpak          Only Flatpak applications (or + runtimes with --pkgs)"
                echo ""
                echo "Sorting & Inspection:"
                echo "  -s, --sort <KEY>   Sort by: exclusive (default for explicit), own (default for --pkgs), tree"
                echo "  -i, --inspect PKG  Show detailed exclusive vs. shared dependencies for a package"
                echo "  -a, --all          Show all matching rows (no limit)"
                echo "  -h, --help         Show this help message and exit"
                echo ""
                echo "Arguments:"
                echo "  LIMIT              Maximum rows to display (positive integer, default: 15)"
                return 0
            case --explicit
                set mode explicit
            case --pkgs --deps --all-pkgs
                set mode pkgs
            case --pacman
                set src_filter pacman
            case --aur
                set src_filter aur
            case --flatpak
                set src_filter flatpak
            case -a --all
                set limit 0
            case -s --sort
                set idx (math $idx + 1)
                if test $idx -gt $total
                    echo "storage-top: --sort requires a value (exclusive, own, tree)" >&2
                    return 1
                end
                set sort_by $argv[$idx]
                if not contains -- $sort_by exclusive own tree
                    echo "storage-top: invalid sort key '$sort_by' (expected: exclusive, own, tree)" >&2
                    return 1
                end
            case -i --inspect
                set idx (math $idx + 1)
                if test $idx -gt $total
                    echo "storage-top: --inspect requires a package name" >&2
                    return 1
                end
                set inspect_pkg $argv[$idx]
            case '*'
                if string match -qr '^[1-9][0-9]*$' -- $arg
                    set limit $arg
                else
                    echo "storage-top: invalid argument '$arg' (use --help for usage)" >&2
                    return 1
                end
        end
        set idx (math $idx + 1)
    end

    if test -z "$sort_by"
        if test "$mode" = pkgs
            set sort_by own
        else
            set sort_by exclusive
        end
    end

    python3 -c '
import collections
import os
import re
import shutil
import subprocess
import sys

limit = int(sys.argv[1])
mode = sys.argv[2]
sort_by = sys.argv[3]
src_filter = sys.argv[4]
inspect_pkg = sys.argv[5]


def fmt_bytes(n: float) -> str:
    if n >= 1024 ** 3:
        return f"{n / (1024 ** 3):.2f} GiB"
    if n >= 1024 ** 2:
        return f"{n / (1024 ** 2):.1f} MiB"
    if n >= 1024:
        return f"{n / 1024:.1f} KiB"
    return f"{int(n)} B"


def parse_size(text: str) -> int:
    """Parse pacman IEC sizes (KiB/MiB/GiB) and Flatpak SI sizes (kB/MB/GB)."""
    cleaned = text.replace("\xa0", " ").strip()
    m = re.match(r"^([0-9]+(?:[.,][0-9]+)?)\s*([A-Za-z]+)$", cleaned)
    if not m:
        return 0
    val = float(m.group(1).replace(",", "."))
    unit = m.group(2)
    factors = {
        "B": 1,
        "KiB": 1024,
        "MiB": 1024 ** 2,
        "GiB": 1024 ** 3,
        "TiB": 1024 ** 4,
        "kB": 1000,
        "KB": 1000,
        "MB": 1000 ** 2,
        "GB": 1000 ** 3,
        "TB": 1000 ** 4,
    }
    return int(val * factors.get(unit, 1))


def strip_dep_spec(token: str) -> str:
    """Strip version operators while preserving 32/64-bit ELF soname suffixes."""
    m = re.match(r"^([^<>=]+\.so)=.*-(32|64)$", token.strip())
    if m:
        return f"{m.group(1)}-{m.group(2)}"
    return re.split(r"[<>=]", token, maxsplit=1)[0].strip()


def dir_size_bytes(path: str) -> int:
    if not os.path.exists(path):
        return 0
    try:
        out = subprocess.check_output(
            ["du", "-sb", path],
            env={"LC_ALL": "C"},
            stderr=subprocess.DEVNULL,
        ).decode(errors="replace")
        return int(out.split()[0])
    except Exception:
        return 0


# ---------------------------------------------------------------------------
# 1. Load Pacman / AUR database in two fast calls (`pacman -Sl` + `pacman -Qi`)
# ---------------------------------------------------------------------------
repo_map: dict[str, str] = {}
try:
    sl_out = subprocess.check_output(
        ["pacman", "-Sl"], env={"LC_ALL": "C"}, stderr=subprocess.DEVNULL
    ).decode(errors="replace")
    for line in sl_out.splitlines():
        parts = line.split()
        if len(parts) >= 4 and parts[3].startswith("[installed"):
            repo_map.setdefault(parts[1], parts[0])
except Exception:
    pass

foreign_set: set[str] = set()
try:
    qm_out = subprocess.check_output(
        ["pacman", "-Qmq"], env={"LC_ALL": "C"}, stderr=subprocess.DEVNULL
    ).decode(errors="replace")
    foreign_set = set(qm_out.split())
except Exception:
    pass

orphan_set: set[str] = set()
try:
    qtd_out = subprocess.check_output(
        ["pacman", "-Qtdq"], env={"LC_ALL": "C"}, stderr=subprocess.DEVNULL
    ).decode(errors="replace")
    orphan_set = set(qtd_out.split())
except subprocess.CalledProcessError:
    orphan_set = set()
except Exception:
    pass

qi_out = subprocess.check_output(
    ["pacman", "-Qi"], env={"LC_ALL": "C"}, stderr=subprocess.DEVNULL
).decode(errors="replace")

pkgs: dict[str, dict] = {}
provides_map: dict[str, list[str]] = collections.defaultdict(list)

for block in qi_out.strip().split("\n\n"):
    info: dict[str, str] = {}
    last_key = ""
    for line in block.splitlines():
        if ":" in line and not line.startswith(" "):
            k, v = line.split(":", 1)
            last_key = k.strip()
            info[last_key] = v.strip()
        elif last_key:
            info[last_key] = info[last_key] + " " + line.strip()
    name = info.get("Name", "")
    if not name:
        continue
    size_b = parse_size(info.get("Installed Size", "0 B"))
    explicit = "Explicitly installed" in info.get("Install Reason", "")
    raw_deps = info.get("Depends On", "")
    dep_tokens = [] if raw_deps == "None" else [strip_dep_spec(t) for t in raw_deps.split() if t]
    raw_req = info.get("Required By", "")
    req_by = [] if raw_req == "None" else [t.strip() for t in raw_req.split() if t.strip()]
    raw_prov = info.get("Provides", "")
    prov_tokens = [] if raw_prov == "None" else [strip_dep_spec(t) for t in raw_prov.split() if t]

    is_foreign = name in foreign_set
    if is_foreign:
        src_kind = "aur"
        src_label = "AUR"
    else:
        src_kind = "pacman"
        repo_name = repo_map.get(name, "repo")
        src_label = f"Pacman ({repo_name})"

    pkgs[name] = {
        "name": name,
        "size": size_b,
        "explicit": explicit,
        "orphan": name in orphan_set,
        "dep_tokens": dep_tokens,
        "req_by": req_by,
        "src_kind": src_kind,
        "src_label": src_label,
        "version": info.get("Version", ""),
    }
    provides_map[name].append(name)
    for p in prov_tokens:
        if p and p != name:
            provides_map[p].append(name)

# Resolve concrete installed dependency adjacency graph
adj: dict[str, set[str]] = {}
for name, p in pkgs.items():
    resolved: set[str] = set()
    for tok in p["dep_tokens"]:
        if tok in pkgs:
            resolved.add(tok)
        elif tok in provides_map:
            for prov in provides_map[tok]:
                if prov in pkgs:
                    resolved.add(prov)
    resolved.discard(name)
    adj[name] = resolved


def reachable(seeds: set[str]) -> set[str]:
    visited = set(seeds)
    q = collections.deque(seeds)
    while q:
        cur = q.popleft()
        for nxt in adj.get(cur, ()):
            if nxt not in visited:
                visited.add(nxt)
                q.append(nxt)
    return visited


explicit_names = {n for n, p in pkgs.items() if p["explicit"]}
tree_cache: dict[str, set[str]] = {}


def get_tree(name: str) -> set[str]:
    if name not in tree_cache:
        tree_cache[name] = reachable({name})
    return tree_cache[name]


def get_exclusive_deps(name: str) -> set[str]:
    """Dependencies kept alive ONLY by `name` (unreachable from all other explicit packages)."""
    other_roots = explicit_names - {name}
    kept_alive = reachable(other_roots)
    return (get_tree(name) - {name}) - kept_alive


# ---------------------------------------------------------------------------
# 2. Load Flatpak apps & runtimes (if flatpak is installed)
# ---------------------------------------------------------------------------
flatpak_apps: list[dict] = []
flatpak_runtimes: dict[tuple[str, str], dict] = {}
has_flatpak = shutil.which("flatpak") is not None

if has_flatpak:
    def run_fp(flag: str) -> list[list[str]]:
        try:
            out = subprocess.check_output(
                [
                    "flatpak",
                    "list",
                    flag,
                    "--columns=ref,application,name,size,origin,installation,runtime",
                ],
                env={"LC_ALL": "C"},
                stdin=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            ).decode(errors="replace")
        except Exception:
            return []
        parsed = []
        for line in out.splitlines():
            if not line.strip():
                continue
            cols = line.split("\t")
            while len(cols) < 7:
                cols.append("")
            parsed.append([c.strip() for c in cols[:7]])
        return parsed

    for ref, app_id, name, size_s, origin, inst, _rt in run_fp("--runtime"):
        if not ref:
            continue
        flatpak_runtimes[(ref, inst)] = {
            "ref": ref,
            "app_id": app_id,
            "name": name or app_id or ref,
            "size": parse_size(size_s),
            "origin": origin or "local",
            "installation": inst or "?",
        }

    rt_users: dict[tuple[str, str], list[str]] = collections.defaultdict(list)
    for ref, app_id, name, size_s, origin, inst, rt in run_fp("--app"):
        if not ref:
            continue
        disp = name or app_id or ref
        entry = {
            "ref": ref,
            "app_id": app_id,
            "name": disp,
            "size": parse_size(size_s),
            "origin": origin or "local",
            "installation": inst or "?",
            "runtime": rt,
        }
        flatpak_apps.append(entry)
        if rt:
            rt_users[(rt, inst)].append(disp)

use_color = sys.stdout.isatty()
BOLD = "\033[1m" if use_color else ""
DIM = "\033[2m" if use_color else ""
CYAN = "\033[36m" if use_color else ""
MAGENTA = "\033[35m" if use_color else ""
GREEN = "\033[32m" if use_color else ""
YELLOW = "\033[33m" if use_color else ""
RED = "\033[31m" if use_color else ""
RESET = "\033[0m" if use_color else ""

# ---------------------------------------------------------------------------
# 3. Handle `--inspect <PKG>` mode
# ---------------------------------------------------------------------------
if inspect_pkg:
    if inspect_pkg in pkgs:
        p = pkgs[inspect_pkg]
        full = get_tree(inspect_pkg) - {inspect_pkg}
        excl = get_exclusive_deps(inspect_pkg)
        shared = full - excl
        own_b = p["size"]
        excl_b = own_b + sum(pkgs[d]["size"] for d in excl)
        full_b = own_b + sum(pkgs[d]["size"] for d in full)
        reason = "Explicit" if p["explicit"] else ("Orphan" if p["orphan"] else "Dependency")

        ver_str = p["version"]
        src_str = p["src_label"]
        print(f"{BOLD}Package Inspection: {inspect_pkg} ({ver_str}){RESET}")
        print(f"  Source        : {src_str}  [{reason}]")
        print(f"  OWN size      : {fmt_bytes(own_b)}")
        print(f"  EXCLUSIVE     : {YELLOW}{fmt_bytes(excl_b)}{RESET}  ({len(excl)} unique deps — ~pacman -Rns savings)")
        print(f"  FULL TREE     : {fmt_bytes(full_b)}  ({len(full)} total transitive deps)")
        if p["req_by"]:
            req_preview = ", ".join(p["req_by"][:10])
            req_extra = len(p["req_by"]) - 10
            more = f" (+{req_extra} more)" if req_extra > 0 else ""
            print(f"  Required by   : {req_preview}{more}")
        else:
            print(f"  Required by   : {DIM}None (safe leaf package){RESET}")

        print(f"\n{BOLD}Exclusive dependencies ({len(excl)} — removed with pacman -Rns):{RESET}")
        if excl:
            for d in sorted(excl, key=lambda x: pkgs[x]["size"], reverse=True)[:20]:
                d_sz = fmt_bytes(pkgs[d]["size"])
                print(f"  {d_sz:>10s}  {d}")
            if len(excl) > 20:
                print(f"  {DIM}... and {len(excl) - 20} more{RESET}")
        else:
            print(f"  {DIM}None{RESET}")

        print(f"\n{BOLD}Top shared dependencies ({len(shared)} — kept by other packages):{RESET}")
        if shared:
            for d in sorted(shared, key=lambda x: pkgs[x]["size"], reverse=True)[:12]:
                d_sz = fmt_bytes(pkgs[d]["size"])
                print(f"  {DIM}{d_sz:>10s}  {d}{RESET}")
            if len(shared) > 12:
                print(f"  {DIM}... and {len(shared) - 12} more{RESET}")
        else:
            print(f"  {DIM}None{RESET}")
        sys.exit(0)

    # Try matching Flatpak app by name or application ID (case-insensitive)
    q_low = inspect_pkg.lower()
    fp_match = next(
        (
            a
            for a in flatpak_apps
            if a["name"].lower() == q_low or a["app_id"].lower() == q_low or a["ref"].lower() == q_low
        ),
        None,
    )
    if fp_match:
        rt_key = (fp_match["runtime"], fp_match["installation"])
        rt_obj = flatpak_runtimes.get(rt_key)
        users = rt_users.get(rt_key, [])
        rt_size = rt_obj["size"] if rt_obj else 0
        is_uniq_rt = bool(rt_obj and len(users) == 1)
        excl_b = fp_match["size"] + (rt_size if is_uniq_rt else 0)
        full_b = fp_match["size"] + rt_size

        fp_name = fp_match["name"]
        fp_id = fp_match["app_id"]
        fp_orig = fp_match["origin"]
        fp_inst = fp_match["installation"]
        fp_sz = fmt_bytes(fp_match["size"])
        print(f"{BOLD}Flatpak Inspection: {fp_name} ({fp_id}){RESET}")
        print(f"  Source        : Flatpak ({fp_orig} / {fp_inst})")
        print(f"  OWN size      : {fp_sz}")
        print(f"  EXCLUSIVE     : {YELLOW}{fmt_bytes(excl_b)}{RESET}")
        print(f"  FULL TREE     : {fmt_bytes(full_b)}")
        if rt_obj:
            others = ", ".join(u for u in users if u != fp_name)
            status = "EXCLUSIVE (only used by this app)" if is_uniq_rt else f"SHARED with: {others}"
            rt_ref = rt_obj["ref"]
            print(f"  Runtime       : {rt_ref} ({fmt_bytes(rt_size)}) — {status}")
        else:
            rt_name = fp_match["runtime"] or "None"
            print(f"  Runtime       : {rt_name}")
        sys.exit(0)

    print(f"storage-top: package \"{inspect_pkg}\" not found in Pacman/AUR or Flatpak.", file=sys.stderr)
    sys.exit(1)

# ---------------------------------------------------------------------------
# 4. Compute Summary Header
# ---------------------------------------------------------------------------
st = os.statvfs("/")
disk_total = st.f_blocks * st.f_frsize
disk_avail = st.f_bavail * st.f_frsize
disk_used = disk_total - (st.f_bfree * st.f_frsize)
disk_pct = (disk_used / disk_total * 100.0) if disk_total else 0.0

pac_official = [p for p in pkgs.values() if p["src_kind"] == "pacman"]
pac_aur = [p for p in pkgs.values() if p["src_kind"] == "aur"]
pac_off_bytes = sum(p["size"] for p in pac_official)
pac_off_exp = sum(1 for p in pac_official if p["explicit"])
pac_off_dep = len(pac_official) - pac_off_exp
pac_aur_bytes = sum(p["size"] for p in pac_aur)
fp_apps_bytes = sum(a["size"] for a in flatpak_apps)
fp_rt_bytes = sum(r["size"] for r in flatpak_runtimes.values())

cache_pac = dir_size_bytes("/var/cache/pacman/pkg")
cache_paru = dir_size_bytes(os.path.expanduser("~/.cache/paru"))

print(f"{BOLD}Storage Breakdown (Root /: {fmt_bytes(disk_used)} / {fmt_bytes(disk_total)} used — {disk_pct:.0f}%, {fmt_bytes(disk_avail)} free){RESET}")
print(
    f"  {CYAN}Pacman (official){RESET}: {fmt_bytes(pac_off_bytes):>10s}  "
    f"{DIM}({pac_off_exp} explicit + {pac_off_dep} deps, no double-counting){RESET}"
)
print(
    f"  {MAGENTA}AUR / Foreign{RESET}    : {fmt_bytes(pac_aur_bytes):>10s}  "
    f"{DIM}({len(pac_aur)} packages){RESET}"
)
if has_flatpak and (flatpak_apps or flatpak_runtimes):
    print(
        f"  {GREEN}Flatpak (refs){RESET}   : {fmt_bytes(fp_apps_bytes + fp_rt_bytes):>10s}  "
        f"{DIM}({len(flatpak_apps)} apps: {fmt_bytes(fp_apps_bytes)} + {len(flatpak_runtimes)} runtimes: {fmt_bytes(fp_rt_bytes)}){RESET}"
    )
print(
    f"  {DIM}Package Caches   : {fmt_bytes(cache_pac + cache_paru):>10s}  "
    f"(pacman: {fmt_bytes(cache_pac)}, paru: {fmt_bytes(cache_paru)}){RESET}"
)
print()

# ---------------------------------------------------------------------------
# 5. Build Rows for Selected Mode (`explicit` vs `pkgs`)
# ---------------------------------------------------------------------------
rows = []

if mode == "explicit":
    if src_filter in ("all", "pacman", "aur"):
        for name in explicit_names:
            p = pkgs[name]
            if src_filter != "all" and p["src_kind"] != src_filter:
                continue
            full = get_tree(name) - {name}
            excl = get_exclusive_deps(name)
            own_b = p["size"]
            excl_b = own_b + sum(pkgs[d]["size"] for d in excl)
            full_b = own_b + sum(pkgs[d]["size"] for d in full)
            dep_str = f"{len(excl)}/{len(full)}"
            rows.append((name, p["src_label"], p["src_kind"], own_b, excl_b, full_b, dep_str))

    if has_flatpak and src_filter in ("all", "flatpak"):
        for a in flatpak_apps:
            rt_key = (a["runtime"], a["installation"])
            rt_obj = flatpak_runtimes.get(rt_key)
            rt_size = rt_obj["size"] if rt_obj else 0
            uniq_rt = 1 if (rt_obj and len(rt_users.get(rt_key, [])) == 1) else 0
            tot_rt = 1 if rt_obj else 0
            own_b = a["size"]
            excl_b = own_b + (rt_size if uniq_rt else 0)
            full_b = own_b + rt_size
            fp_inst = a["installation"]
            src_label = f"Flatpak ({fp_inst})"
            dep_str = f"{uniq_rt}/{tot_rt} rt"
            rows.append((a["name"], src_label, "flatpak", own_b, excl_b, full_b, dep_str))

    key_idx = {"own": 3, "exclusive": 4, "tree": 5}[sort_by]
    rows.sort(key=lambda r: (r[key_idx], r[3]), reverse=True)
    shown = rows if limit == 0 else rows[:limit]

    if not shown:
        print("No packages match this filter.")
        sys.exit(0)

    w_name = max(len("PACKAGE"), *(len(r[0]) for r in shown))
    w_src = max(len("SOURCE"), *(len(r[1]) for r in shown))
    w_dep = max(len("DEPS (u/t)"), *(len(r[6]) for r in shown))

    header = (
        f"{BOLD}"
        + "PACKAGE".ljust(w_name)
        + "  "
        + "SOURCE".ljust(w_src)
        + "  "
        + "OWN".rjust(10)
        + "  "
        + "EXCLUSIVE".rjust(10)
        + "  "
        + "FULL TREE".rjust(10)
        + "  "
        + "DEPS (u/t)".rjust(w_dep)
        + f"{RESET}"
    )
    print(header)
    sep = "-" * (w_name + w_src + w_dep + 40)
    print(f"{DIM}{sep}{RESET}")

    for name, src_label, src_kind, own_b, excl_b, full_b, dep_str in shown:
        src_col = CYAN if src_kind == "pacman" else (MAGENTA if src_kind == "aur" else GREEN)
        excl_col = RED if excl_b >= 1024 ** 3 else (YELLOW if excl_b >= 256 * 1024 ** 2 else "")
        print(
            f"{name:<{w_name}}  {src_col}{src_label:<{w_src}}{RESET}  "
            f"{fmt_bytes(own_b):>10s}  {excl_col}{fmt_bytes(excl_b):>10s}{RESET}  "
            f"{DIM}{fmt_bytes(full_b):>10s}{RESET}  {DIM}{dep_str:>{w_dep}s}{RESET}"
        )

    print(
        f"\n{DIM}Showing {len(shown)} of {len(rows)} explicit packages "
        f"(sorted by {sort_by.upper()}; use --inspect <pkg> for dep details){RESET}"
    )

else:
    # `--pkgs` mode: all individual packages (explicit + deps + orphans + flatpak runtimes)
    if src_filter in ("all", "pacman", "aur"):
        for name, p in pkgs.items():
            if src_filter != "all" and p["src_kind"] != src_filter:
                continue
            kind = "explicit" if p["explicit"] else ("orphan" if p["orphan"] else "dep")
            own_b = p["size"]
            full_b = own_b
            excl_b = own_b
            if sort_by in ("exclusive", "tree"):
                full = get_tree(name) - {name}
                full_b = own_b + sum(pkgs[d]["size"] for d in full)
                if p["explicit"]:
                    excl = get_exclusive_deps(name)
                    excl_b = own_b + sum(pkgs[d]["size"] for d in excl)
            rows.append((name, p["src_label"], p["src_kind"], kind, own_b, excl_b, full_b))

    if has_flatpak and src_filter in ("all", "flatpak"):
        for a in flatpak_apps:
            a_inst = a["installation"]
            rows.append((a["name"], f"Flatpak ({a_inst})", "flatpak", "app", a["size"], a["size"], a["size"]))
        for r in flatpak_runtimes.values():
            r_inst = r["installation"]
            rows.append((r["name"], f"Flatpak ({r_inst})", "flatpak", "runtime", r["size"], r["size"], r["size"]))

    key_idx = {"own": 4, "exclusive": 5, "tree": 6}[sort_by]
    rows.sort(key=lambda r: (r[key_idx], r[4]), reverse=True)
    shown = rows if limit == 0 else rows[:limit]

    if not shown:
        print("No packages match this filter.")
        sys.exit(0)

    w_name = max(len("PACKAGE"), *(len(r[0]) for r in shown))
    w_src = max(len("SOURCE"), *(len(r[1]) for r in shown))
    w_kind = max(len("TYPE"), *(len(r[3]) for r in shown))

    header = (
        f"{BOLD}"
        + "PACKAGE".ljust(w_name)
        + "  "
        + "SOURCE".ljust(w_src)
        + "  "
        + "TYPE".ljust(w_kind)
        + "  "
        + "OWN".rjust(10)
        + f"{RESET}"
    )
    print(header)
    sep = "-" * (w_name + w_src + w_kind + 16)
    print(f"{DIM}{sep}{RESET}")

    for name, src_label, src_kind, kind, own_b, _excl_b, _full_b in shown:
        src_col = CYAN if src_kind == "pacman" else (MAGENTA if src_kind == "aur" else GREEN)
        kind_col = RED if kind == "orphan" else (BOLD if kind in ("explicit", "app") else DIM)
        own_col = RED if own_b >= 1024 ** 3 else (YELLOW if own_b >= 256 * 1024 ** 2 else "")
        print(
            f"{name:<{w_name}}  {src_col}{src_label:<{w_src}}{RESET}  "
            f"{kind_col}{kind:<{w_kind}}{RESET}  {own_col}{fmt_bytes(own_b):>10s}{RESET}"
        )

    print(
        f"\n{DIM}Showing {len(shown)} of {len(rows)} total installed packages/runtimes "
        f"(sorted by {sort_by.upper()}){RESET}"
    )
' $limit $mode $sort_by $src_filter $inspect_pkg
end
