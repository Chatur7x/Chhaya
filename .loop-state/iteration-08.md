ITERATION: 8
PHASE: 1 design prerequisite
GOAL SLICE: make existing glass card controls functional with opaque accessibility fallback
AGENT: root, qa_engineer, code_reviewer
SKILLS: Ponytail / Ponytail Review
CONTEXT: UI audit found blur and shadow inert; sole profile caller
TASK: bounded clipped backdrop blur; honor shadow; high-contrast/static opaque fallback; tests
DONE: two widget tests and source review pass, device contrast/performance unverified
ARTIFACT: lib/ui/widgets/glass_container.dart
