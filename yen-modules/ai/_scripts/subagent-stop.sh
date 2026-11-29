#!/usr/bin/env bash
cat <<'MSG'
SUBAGENT STOPPED — check output before re-dispatching.
A silent idle is NOT a clean result. Never infer a finding, a pass, or an absence from
a report that never arrived — verify the artifact or report it as outstanding.
MSG
exit 0
