#!/usr/bin/env bash
#
# Validate the CI credentials and push them to the GitHub repository's Actions secrets.
#
# Why this exists: a CI credential that expires does not announce itself: a mathpass past its
# date silently degrades every container to on-demand licensing, and a changed cloud password
# fails only at the end of a release. So: check each credential
# against the live service FIRST, then upload, and never print a secret value. Ported from
# PureMath's scripts/sync_ci_secrets.sh.
#
#   scripts/sync_ci_secrets.sh                  validate everything, push what is valid
#   scripts/sync_ci_secrets.sh --check          validate only, push nothing (run it periodically)
#   scripts/sync_ci_secrets.sh --skip-wolfram   skip the slow (~20 s) cloud login check
#   scripts/sync_ci_secrets.sh --help           this text
#
# Secrets pushed (the names .github/workflows/build_paclet.yml reads):
#   WP_MATHPASS_B64               .mathpass, base64 (the tabs survive the secret store that way);
#                                 licenses the containers offline, pinned to the CI MathID
#   WOLFRAMSCRIPT_ENTITLEMENTID   from .env, optional; the on-demand fallback when no mathpass
#   WOLFRAM_CLOUD_USER            from .env; the account the release deploys as, which
#                                 scripts/release.wls requires to be the one scripts/pacletpage.wl
#                                 names (the Wolfram Institute's)
#   WOLFRAM_CLOUD_PASSWORD        from .env
#
# Sources (all gitignored, none committed): .env, .mathpass.
#
# Knobs:
#   WP_REPO=owner/name            target repository (default WolframInstitute/WolframPhysics)
#
# Prerequisites: gh (logged in, for the push),
# wolframscript for the cloud login check (skipped with a note when absent).
# Exit: 0 every credential checked out (and, without --check, was pushed); 1 otherwise; 2 usage.
#
set -uo pipefail
cd "$(dirname "$0")/.."
REPO="${WP_REPO:-WolframInstitute/WolframPhysics}"
CHECK_ONLY=0; SKIP_WL=0
for a in "$@"; do
    case "$a" in
        --check) CHECK_ONLY=1 ;;
        --skip-wolfram) SKIP_WL=1 ;;
        -h|--help) sed -n '2,/^set -uo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown flag: $a (try --help)" >&2; exit 2 ;;
    esac
done
ok()   { printf '  \033[32mOK\033[0m    %s\n' "$1"; }
bad()  { printf '  \033[31mFAIL\033[0m  %s\n' "$1"; FAILED=1; }
skip() { printf '  \033[33mSKIP\033[0m  %s\n' "$1"; }
# with_timeout <seconds> <cmd...>: coreutils timeout where present (Linux, or macOS with
# coreutils); a bare macOS has none, and the check then simply runs unguarded.
with_timeout() { if command -v timeout >/dev/null 2>&1; then timeout "$@"; else shift; "$@"; fi; }
FAILED=0; PUSH=()

[ -f .env ] || { echo ".env not found - nothing to sync"; exit 1; }
set -a; . ./.env; set +a

echo "validating CI credentials for $REPO"

# --- mathpass: must carry the MathID the CI containers pin themselves to, and be in date ---
# Every CI container runs with a fixed machine-id and hostname (see the
# workflow's "Stage license" step), which gives it MathID 6536-73489-11225; a mathpass for
# any other MathID licenses nothing there. That MathID is the machine identity PureMath's CI
# mathpass is registered to (the pmci pin), kept verbatim: WP_MATHPASS_B64 must be that same
# mathpass, and a new pin needs a new mathpass.
CI_MATHID="6536-73489-11225"
HAVE_MATHPASS=0
if [ ! -s .mathpass ]; then
    skip ".mathpass absent - CI will fall back to the on-demand entitlement"
else
    EXP="$(awk '{for(i=1;i<=NF;i++) if ($i ~ /::/) {n=split($i,p,":"); print p[n]}}' .mathpass | sort | tail -1)"
    TODAY="$(date +%Y%m%d)"
    if ! grep -q "$CI_MATHID" .mathpass; then
        bad ".mathpass does not contain the CI MathID $CI_MATHID (the containers pin to it)"
    elif [ -n "$EXP" ] && [ "$EXP" -lt "$TODAY" ] 2>/dev/null; then
        bad ".mathpass expired on $EXP - request a new password for MathID $CI_MATHID"
    else
        ok "WP_MATHPASS_B64 (MathID $CI_MATHID, expires ${EXP:-unknown})"
        PUSH+=("WP_MATHPASS_B64=$(base64 < .mathpass | tr -d '\n')")
        HAVE_MATHPASS=1
    fi
fi

# --- on-demand entitlement: the licensing fallback. Activating against it costs metered time,
#     so it is checked for shape, not by a kernel launch. Required only when no mathpass will
#     be pushed; without either, every CI kernel fails to license. ---
if [ -z "${WOLFRAMSCRIPT_ENTITLEMENTID:-}" ]; then
    if [ "$HAVE_MATHPASS" = "1" ]; then
        skip "WOLFRAMSCRIPT_ENTITLEMENTID absent from .env - no on-demand fallback (the mathpass licenses CI)"
    else
        bad "WOLFRAMSCRIPT_ENTITLEMENTID missing from .env and no .mathpass: CI has no license"
    fi
elif printf '%s' "$WOLFRAMSCRIPT_ENTITLEMENTID" | grep -qE '[[:space:]]'; then
    bad "WOLFRAMSCRIPT_ENTITLEMENTID contains whitespace"
else
    ok "WOLFRAMSCRIPT_ENTITLEMENTID (present; not activated here, activation is metered)"
    PUSH+=("WOLFRAMSCRIPT_ENTITLEMENTID=$WOLFRAMSCRIPT_ENTITLEMENTID")
fi

# --- Wolfram Cloud login: the account the build deploys as ---
if [ "$SKIP_WL" = "1" ]; then
    skip "WOLFRAM_CLOUD_* (--skip-wolfram)"
elif [ -z "${WOLFRAM_CLOUD_USER:-}" ] || [ -z "${WOLFRAM_CLOUD_PASSWORD:-}" ]; then
    bad "WOLFRAM_CLOUD_USER / WOLFRAM_CLOUD_PASSWORD missing from .env"
elif ! command -v wolframscript >/dev/null 2>&1; then
    skip "WOLFRAM_CLOUD_* (no local wolframscript to verify with)"
else
    # "RememberMe" -> False: the check must not replace the cached login of whoever runs it.
    CONN="$(with_timeout 120 wolframscript -code '$AllowInternet=True; Quiet@CloudConnect[Environment["WOLFRAM_CLOUD_USER"],Environment["WOLFRAM_CLOUD_PASSWORD"],"RememberMe"->False]; Print["CONNECTED=", $CloudConnected]' 2>/dev/null | grep -o 'CONNECTED=True')"
    if [ -z "$CONN" ]; then
        bad "WOLFRAM_CLOUD_* rejected by the cloud"
    else
        ok "WOLFRAM_CLOUD_* ($WOLFRAM_CLOUD_USER)"
        PUSH+=("WOLFRAM_CLOUD_USER=$WOLFRAM_CLOUD_USER" "WOLFRAM_CLOUD_PASSWORD=$WOLFRAM_CLOUD_PASSWORD")
    fi
fi

echo
if [ "$CHECK_ONLY" = "1" ]; then
    echo "--check: validated ${#PUSH[@]} secret(s), pushed nothing"
    exit $FAILED
fi
[ ${#PUSH[@]} -eq 0 ] && { echo "nothing valid to push"; exit 1; }

command -v gh >/dev/null 2>&1 || { echo "gh CLI not found - cannot push secrets" >&2; exit 1; }
echo "pushing ${#PUSH[@]} secret(s) to $REPO"
for kv in "${PUSH[@]}"; do
    name="${kv%%=*}"; value="${kv#*=}"
    if printf '%s' "$value" | gh secret set "$name" -R "$REPO" 2>/dev/null; then
        ok "pushed $name"
    else
        bad "could not push $name"
    fi
done
echo
gh secret list -R "$REPO" 2>/dev/null | sed 's/^/  /'
[ "$FAILED" = "1" ] && echo && echo "one or more credentials need attention (see FAIL above)"
exit $FAILED
