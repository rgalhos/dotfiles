#!/bin/sh

mode_cmd="$1"
[ $# -gt 0 ] && shift

cfgdir="${XDG_CONFIG_HOME:-$HOME/.config}"
datadir="${XDG_DATA_HOME:-$HOME/.local/share}"

say() { printf 'icon-lookup: %s\n' "$*" >&2; }

iface_get() {
    v=""
    if command -v dconf >/dev/null 2>&1; then
        v="$(dconf read "/org/gnome/desktop/interface/$1" 2>/dev/null | tr -d "'")"
    fi
    if [ -z "$v" ] && command -v gsettings >/dev/null 2>&1; then
        v="$(gsettings get org.gnome.desktop.interface "$1" 2>/dev/null | tr -d "'")"
    fi
    # No dconf / gsettings, or nothing set there: what gtk-3.0/settings.ini says.
    if [ -z "$v" ] && [ -f "$cfgdir/gtk-3.0/settings.ini" ]; then
        case "$1" in
            icon-theme)   k=gtk-icon-theme-name ;;
            cursor-theme) k=gtk-cursor-theme-name ;;
            cursor-size)  k=gtk-cursor-theme-size ;;
            *)            k="" ;;
        esac
        [ -n "$k" ] && v="$(sed -n "s/^$k=//p" "$cfgdir/gtk-3.0/settings.ini" | head -n 1)"
    fi
    printf '%s' "$v"
}
# ===== which themes exist =====
roots() {
    printf '%s\n' "$datadir/icons" "$HOME/.icons"
    set -f
    old_ifs="$IFS"; IFS=:
    for d in ${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; do
        [ -n "$d" ] && printf '%s/icons\n' "$d"
    done
    IFS="$old_ifs"
    set +f
}

valid_name() { printf '%s' "$1" | grep -Eq '^[A-Za-z0-9._+ -]+$'; }

# ===== looking icons up ourselves (resolve) =====
TAB="$(printf '\t')"

# theme_dirs THEME: the folder of THEME in every icon root that has it.
theme_dirs() {
    roots | while IFS= read -r r; do
        [ -f "$r/$1/index.theme" ] && printf '%s/%s\n' "$r" "$1"
    done
}

# theme_chain THEME: THEME, the themes it inherits from (depth first, as the spec says), hicolor last.
theme_chain() {
    queue="$1"; seen=""; out=""; n=0
    while [ -n "$queue" ] && [ "$n" -lt 24 ]; do
        cur="${queue%%,*}"
        if [ "$queue" = "$cur" ]; then queue=""; else queue="${queue#*,}"; fi
        cur="$(printf '%s' "$cur" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
        [ -n "$cur" ] || continue
        case ",$seen," in *",$cur,"*) continue ;; esac
        seen="$seen,$cur"
        out="$out
$cur"
        n=$((n + 1))
        base="$(theme_dirs "$cur" | head -n 1)"
        if [ -n "$base" ]; then
            inh="$(sed -n 's/^Inherits=//p' "$base/index.theme" | head -n 1 | tr -d '\r')"
            [ -n "$inh" ] && queue="$inh${queue:+,}$queue"
        fi
    done
    case ",$seen," in *",hicolor,"*) ;; *) out="$out
hicolor" ;; esac
    printf '%s\n' "$out" | sed '/^$/d'
}

# theme_table ORD BASE: one line per icon folder of the theme at BASE:
#   ord  base  dir  size  min  max  type  threshold  scale
theme_table() {
    awk -v ord="$1" -v base="$2" '
        { sub(/\r$/, "") }
        /^\[/ { sec = substr($0, 2); sub(/\].*$/, "", sec); next }
        /^[ \t]*(#|;|$)/ { next }
        {
            k = $0; v = $0
            sub(/=.*/, "", k); sub(/^[^=]*=/, "", v)
            if (sec == "Icon Theme") {
                if (k == "Directories" || k == "ScaledDirectories")
                    list = list (list == "" ? "" : ",") v
            } else P[sec, k] = v
        }
        END {
            n = split(list, D, ",")
            for (i = 1; i <= n; i++) {
                d = D[i]
                if (d == "" || P[d, "Size"] == "") continue
                size = P[d, "Size"] + 0
                scale = (P[d, "Scale"] == "") ? 1 : P[d, "Scale"] + 0
                min = (P[d, "MinSize"] == "") ? size : P[d, "MinSize"] + 0
                max = (P[d, "MaxSize"] == "") ? size : P[d, "MaxSize"] + 0
                thr = (P[d, "Threshold"] == "") ? 2 : P[d, "Threshold"] + 0
                type = (P[d, "Type"] == "") ? "Threshold" : P[d, "Type"]
                printf "%s\t%s\t%s\t%d\t%d\t%d\t%s\t%d\t%d\n", ord, base, d, size, min, max, type, thr, scale
            }
        }' "$2/index.theme"
}

# do_resolve THEME SIZE NAME...: one `find` over the theme folders and one `awk` pass, so the time
# does not grow with the number of names. The first theme in the chain that has an icon wins; inside
# it the folder whose size is closest to SIZE (the spec's distance rules), svg before png before
# xpm; /usr/share/pixmaps comes last.
do_resolve() {
    theme="$1"; target="$2"; shift 2
    if ! valid_name "$theme"; then say "not a usable theme name: $theme"; exit 2; fi
    case "$target" in ''|*[!0-9]*) say "not a size: $target"; exit 2 ;; esac

    nameset=""
    for n in "$@"; do
        case "$n" in
            /*) [ -f "$n" ] && printf '%s\t%s\n' "$n" "$n"; continue ;;
            ''|*[!A-Za-z0-9._+@-]*) continue ;;
        esac
        nameset="$nameset $n"
    done
    [ -n "$nameset" ] || return 0

    table="$(mktemp)" || exit 1
    trap 'rm -f "$table"' EXIT
    i=0
    theme_chain "$theme" | while IFS= read -r t; do
        i=$((i + 1))
        theme_dirs "$t" | while IFS= read -r b; do theme_table "$i" "$b"; done
    done > "$table"
    if [ ! -s "$table" ]; then say "no icon theme called $theme found"; return 0; fi
    # Last resort: loose icons in /usr/share/pixmaps (ord 999 = after every theme).
    printf '999\t/usr/share/pixmaps\t.\t48\t48\t48\tFixed\t0\t1\n' >> "$table"

    {
        awk -F'\t' '$1 != 999 { print $2 }' "$table" | sort -u | while IFS= read -r b; do
            find -L "$b" -type f \( -name '*.svg' -o -name '*.png' -o -name '*.xpm' \) 2>/dev/null
        done
        find /usr/share/pixmaps -maxdepth 1 -type f 2>/dev/null
    } | awk -v target="$target" -v names="$nameset" -v table="$table" '
        BEGIN {
            n = split(names, NL, " ")
            for (i = 1; i <= n; i++) want[NL[i]] = 1
            nb = 0; cnt = 0
            while ((getline line < table) > 0) {
                split(line, f, "\t")
                b = f[2]; key = b SUBSEP f[3]
                if (!(b in seen)) { nb++; bases[nb] = b; seen[b] = 1 }
                if (!(key in M)) { M[key] = line; di[key] = ++cnt }
            }
        }
        {
            p = $0
            base = ""
            for (i = 1; i <= nb; i++)
                if (index(p, bases[i] "/") == 1) { base = bases[i]; break }
            if (base == "") next
            rel = substr(p, length(base) + 2)
            k = match(rel, /\/[^\/]*$/)
            if (k > 0) { d = substr(rel, 1, k - 1); fl = substr(rel, k + 1) } else { d = "."; fl = rel }
            e = match(fl, /\.[^.]*$/)
            if (e == 0) next
            nm = substr(fl, 1, e - 1); ext = substr(fl, e + 1)
            if (!(nm in want)) next
            er = (ext == "svg") ? 0 : (ext == "png") ? 1 : (ext == "xpm") ? 2 : 3
            if (er == 3) next
            key = base SUBSEP d
            if (!(key in M)) next
            split(M[key], f, "\t")
            ord = f[1] + 0; size = f[4] + 0; mn = f[5] + 0; mx = f[6] + 0
            type = f[7]; thr = f[8] + 0; scale = f[9] + 0
            if (type == "Fixed") {
                dist = size * scale - target
            } else if (type == "Scalable") {
                lo = mn * scale; hi = mx * scale
                dist = (target < lo) ? lo - target : (target > hi) ? target - hi : 0
            } else {
                lo = (size - thr) * scale; hi = (size + thr) * scale
                dist = (target < lo) ? lo - target : (target > hi) ? target - hi : 0
            }
            if (dist < 0) dist = -dist
            better = 0
            if (!(nm in bo)) better = 1
            else if (ord < bo[nm]) better = 1
            else if (ord == bo[nm]) {
                if (dist < bd[nm]) better = 1
                else if (dist == bd[nm]) {
                    if (er < be[nm]) better = 1
                    else if (er == be[nm] && di[key] < bi[nm]) better = 1
                }
            }
            if (better) { bo[nm] = ord; bd[nm] = dist; be[nm] = er; bi[nm] = di[key]; bp[nm] = p }
        }
        END { for (nm in bp) printf "%s\t%s\n", nm, bp[nm] }
    '
    return 0
}
case "$mode_cmd" in
    get)
        echo "icons=$(iface_get icon-theme)" ;;
    resolve)
        [ $# -ge 2 ] || { say "usage: resolve <theme> <size> <icon name>..."; exit 2; }
        do_resolve "$@" ;;
    *)
        say "usage: icon-lookup.sh get | resolve <theme> <size> <name>..."
        exit 2 ;;
esac
exit 0
