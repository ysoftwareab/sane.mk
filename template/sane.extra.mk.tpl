#!/usr/bin/env bash
set -eEuo pipefail -o errtrace -o functrace
shopt -s inherit_errexit 2>/dev/null || true
export PS4='+(${BASH_SOURCE[0]}:${LINENO}): ${FUNCNAME[0]:+${FUNCNAME[0]}(): }'
# shellcheck disable=SC2154
trap 'e=$?; set +x; s() { cmd="${BASH_COMMAND}"; >&2 echo "bash: *** [command] ${cmd}"; local i=0; while caller $i; do ((++i)); done | while read l f p; do echo "bash: *** [$p:$l $f]${e:+ Error }$e"; e=""; done; }; >&2 echo; >&2 s' ERR # editorconfig-checker-disable-line
# shellcheck disable=SC2145,SC2294
function exe() { printf '%s\n' "$(pwd)\$ $(printf '%q ' "$@")" >&2 && "$@"; }
export -f exe
[[ -z "${VERBOSE:-${V:-}}" ]] || set -x

SANE_MK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"

# Header
sed '/^# BEGIN # includes$/,$d' "${SANE_MK_ROOT}/template/sane.extra.mk" \
    | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}'

# Inline each root *.mk include with BEGIN/END markers; copy other body lines as-is.
# template/*.mk includes are generated from their own .tpl.
# An include inside an `ifeq (...,$(SANE_MK_TPL))` block belongs to the top-most
# template only; nested templates skip it.
IN_TOP_GUARD=
while IFS= read -r LINE; do
    if [[ "${LINE}" =~ ^ifeq.*SANE_MK_TPL ]]; then
        IN_TOP_GUARD=1
    elif [[ "${LINE}" == endif ]]; then
        IN_TOP_GUARD=
    fi
    if [[ "${LINE}" =~ ^include[[:space:]]+\$\(SANE_MK_ROOT\)/([^[:space:]]+\.mk) ]]; then
        FILE="${BASH_REMATCH[1]}"
        if [[ -n "${IN_TOP_GUARD}" && -n "${SANE_MK_NESTED:-}" ]]; then
            continue
        fi
        echo
        echo "# BEGIN # ${FILE}"
        if [[ "${FILE}" == template/*.mk ]]; then
            SANE_MK_NESTED=1 "${SANE_MK_ROOT}/${FILE}.tpl"
        else
            cat "${SANE_MK_ROOT}/${FILE}"
        fi
        echo "# END # ${FILE}"
    else
        echo "${LINE}"
    fi
done < <(sed -n '/^# BEGIN # includes$/,/^# END # includes$/p' \
    "${SANE_MK_ROOT}/template/sane.extra.mk" | sed '1d;$d' \
    | sed -e '/./,$!d' -e :a -e '/^\n*$/{$d;N;ba' -e '}')

# Footer
sed -n '/^# END # includes$/,$p' "${SANE_MK_ROOT}/template/sane.extra.mk" \
    | sed -e '1d' -e '/./,$!d'
