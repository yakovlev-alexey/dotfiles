# Coding

Inspect the existing code and configuration. Follow local patterns and preserve the framework, toolchain, and conventions unless a migration is explicitly approved. Obtain approval for new dependencies, large refactors, exported API or documented endpoint changes, and migrations unless already covered by the request or agreed specification.

Limit changes to the requested work and supporting refactors in the touched area. Changes to the overall stack or testing architecture require an explicit request.

Reuse existing logic, types, and APIs where they fit. Before consolidating, replacing, or removing code, identify its callers and preserve the behavior they rely on unless the requested change explicitly affects it.

Prefer straightforward, readable code. Use descriptive names and explicit control flow. Introduce abstractions when they clarify responsibilities, remove meaningful duplication, or isolate complexity. Judge simplicity by how easily a reader can understand the behavior.
