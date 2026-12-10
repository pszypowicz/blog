#!/usr/bin/env bash
#
# http-verify.sh - verify a deployed URL honors the protocol stack in
# docs/PERFORMANCE.md.
#
# Checks (against whatever URL is passed, default: https://blog.szypowi.cz/):
#   - TLS 1.3 is negotiated
#   - HTTP/3 is advertised via Alt-Svc
#   - HTTP/3 actually works when forced
#   - Brotli compression is served when requested
#   - HTML routes and the fingerprinted stylesheet carry exactly the
#     Cache-Control from static/_headers
#   - HTML revalidation returns 304 on a conditional GET with If-None-Match
#
# Uses homebrew curl (ngtcp2 + nghttp3 required for --http3).

set -euo pipefail

URL=${1:-https://blog.szypowi.cz/}
CURL=${CURL:-/opt/homebrew/opt/curl/bin/curl}

if [[ ! -x "$CURL" ]]; then
    CURL=$(command -v curl)
fi

if ! grep -q 'HTTP3\|ngtcp2\|nghttp3' <<<"$("$CURL" --version)"; then
    echo "WARN: curl at $CURL does not advertise HTTP/3 support; some checks will be skipped" >&2
    HAS_HTTP3=0
else
    HAS_HTTP3=1
fi

pass() { printf '  \033[32mOK\033[0m  %s\n' "$*"; }
fail() { printf '  \033[31mFAIL\033[0m %s\n' "$*"; FAILS=$((FAILS+1)); }
FAILS=0

echo "==> Verifying $URL"

# --- TLS 1.3 ---
# %{ssl_version} is missing from some curl bottles; parse -sv stderr instead.
tls_ver=$("$CURL" -sv -o /dev/null "$URL" 2>&1 | awk -F'[ /]' '/^\* SSL connection using/ {print $5; exit}')
if [[ "$tls_ver" == "TLSv1.3" ]]; then
    pass "TLS negotiated: $tls_ver"
else
    fail "TLS negotiated: ${tls_ver:-unknown} (want TLSv1.3)"
fi

# --- HTTP/2 baseline ---
headers=$("$CURL" -sI "$URL")
if grep -qi '^alt-svc:.*h3' <<<"$headers"; then
    pass "Alt-Svc advertises HTTP/3"
else
    fail "Alt-Svc does not advertise HTTP/3"
fi

# --- HTTP/3 probe ---
if [[ "$HAS_HTTP3" -eq 1 ]]; then
    h3=$("$CURL" -sI --http3 -o /dev/null -w '%{http_version}\n' "$URL" 2>/dev/null || echo "error")
    if [[ "$h3" == "3" ]]; then
        pass "HTTP/3 negotiated when forced"
    else
        fail "HTTP/3 forced request negotiated http_version='$h3'"
    fi
fi

# --- Brotli ---
# Under pipefail a filter that exits non-zero on no match would abort the
# script, so awk extracts the header and a missing one is reported as a FAIL.
enc=$("$CURL" -sI -H 'Accept-Encoding: br' "$URL" | awk -F': ' 'tolower($1)=="content-encoding"{sub(/\r$/,"",$2); print tolower($2); exit}' || true)
if [[ "$enc" == "br" ]]; then
    pass "Brotli served (content-encoding: br)"
else
    fail "Brotli not served (content-encoding: '$enc')"
fi

# --- Cache-Control per route ---
# Pages joins the values of every _headers rule that matches a path, so a
# substring match would accept a merged, conflicting header. Compare the
# whole value.
HTML_CC='public, max-age=300, stale-while-revalidate=60'
ASSET_CC='public, max-age=31536000, immutable'
base=${URL%/}

check_cc() {
    local path=$1 want=$2 got
    got=$("$CURL" -sI "$base$path" | awk -F': ' 'tolower($1)=="cache-control"{sub(/\r$/,"",$2); print $2; exit}' || true)
    if [[ "$got" == "$want" ]]; then
        pass "Cache-Control on $path: $got"
    else
        fail "Cache-Control on $path: '${got:-none}' (want '$want')"
    fi
}

home_html=$("$CURL" -s "$URL" || true)
post=$(echo "$home_html" | grep -oE 'href="?/p/[^" >]+/' | head -1 | sed -E 's/^href="?//' || true)
for path in / /about/ /post/ /tags/ ${post:+"$post"}; do
    check_cc "$path" "$HTML_CC"
done
[[ -n "$post" ]] || fail "No /p/ post link found in homepage HTML"

asset=$(echo "$home_html" | grep -oE '/[^" ]+\.[0-9a-f]{64}\.css' | head -1 || true)
if [[ -n "$asset" ]]; then
    check_cc "$asset" "$ASSET_CC"
else
    fail "No fingerprinted stylesheet found in homepage HTML"
fi

# --- HTML revalidation (304 on If-None-Match or If-Modified-Since) ---
# CF Pages emits Last-Modified rather than ETag on cached HTML; browsers try
# both header families, so the script does too.
headers=$("$CURL" -sI "$URL")
# Send the ETag back exactly as received, quotes and any W/ prefix included.
etag=$(echo "$headers" | awk -F': ' 'tolower($1)=="etag"{sub(/\r$/,"",$2); print $2; exit}')
lm=$(echo "$headers" | awk -F': ' 'tolower($1)=="last-modified"{sub(/\r$/,"",$2); print $2; exit}')

if [[ -n "$etag" ]]; then
    status=$("$CURL" -s -o /dev/null -w '%{http_code}' -H "If-None-Match: $etag" "$URL")
    label="ETag"
elif [[ -n "$lm" ]]; then
    status=$("$CURL" -s -o /dev/null -w '%{http_code}' -H "If-Modified-Since: $lm" "$URL")
    label="Last-Modified"
else
    status=""
    label="none"
fi

if [[ "$status" == "304" ]]; then
    pass "Conditional GET returns 304 ($label)"
elif [[ -z "$status" ]]; then
    fail "No ETag or Last-Modified header on HTML response"
else
    fail "Conditional GET returned $status, expected 304 (tried $label)"
fi

printf '\n'
if (( FAILS > 0 )); then
    printf '\033[31mHTTP VERIFY FAIL\033[0m (%d checks failed)\n' "$FAILS"
    exit 1
fi
printf '\033[32mHTTP VERIFY OK\033[0m\n'
