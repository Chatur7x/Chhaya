ITERATION: 9
PHASE: 1 security prerequisite
GOAL SLICE: remove newly reported production npm dependency advisories without major-version upgrades
AGENT: root, security_engineer, qa_engineer
SKILLS: Ponytail / Ponytail Review
CONTEXT: four audit findings: three high, one critical; architecture gate remains open
TASK: inspect audit/official advisories; apply compatible lockfile fixes; clean install; rerun backend lint/tests/audit
DONE: clean dependency audit + 62 backend tests + backend lint on final lockfile; no protocol changes
ARTIFACT: .loop-state/dependency-remediation.md
