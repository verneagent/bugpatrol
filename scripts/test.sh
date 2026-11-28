#!/usr/bin/env bash
# Run the unit suite the way CI does.
#
# Tests that assert on the env handed to a mocked subprocess see
# `{**os.environ, **invocation.env}` (see fix_runner._spawn_fix_agent and
# triage_runner._spawn_triage_agent). A host that exports one of those keys
# therefore satisfies an assertion that production code never satisfies: from
# 2026-11-10 to 2026-11-28 the DISABLE_PROMPT_CACHING assertion in
# test_fix_runner was green on a dev box that exported it and red on CI with
# KeyError. Scrub the host-owned keys so a local run means what CI means.
#
# `--inherit-env` skips the scrub; CI uses it for the deliberately contaminated
# run that proves the suite is invariant to these variables.
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ "${1:-}" != "--inherit-env" ]]; then
  while IFS= read -r var; do
    unset "$var"
  done <<'EOF'
DISABLE_PROMPT_CACHING
CLAUDE_CODE_DISABLE_THINKING
DEEPSEEK_API_KEY
http_proxy
https_proxy
HTTP_PROXY
HTTPS_PROXY
RUNNER_NAME
BUGPATROL_RUNNER_NAME
EOF
fi

exec "${PYTHON:-python3}" -m unittest discover -s tests
