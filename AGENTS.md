# AGENTS.MD

READ ~/Projects/agent-scripts/{AGENTS.MD,TOOLS.MD} BEFORE ANYTHING (skip if files missing).

Write first-party source without explanatory comments. Express intent in names
and code. Test important invariants such as observer compatibility and
accessibility timeouts.

Preserve project documentation, legal and third-party notices, shebangs,
required compiler, build, lint, type and coverage directives, and wording
required by a verified external contract. Keep runtime strings and fixture
data intact. Remove trailing spaces and redundant blank lines left by a
deleted comment.

Repo-local note: keep AXorcist changes minimal and synced back to Peekaboo when bumping the submodule.
