# @nogc versus tgc

Skill: `skills/d-nogc-tgc/SKILL.md`.

A D function is `@nogc` when every function it calls is `@nogc`. Path checks, token scans, and other stack-only decisions stay in that set.

When the function you need has no `@nogc` implementation, call it from code that uses `tgc` (a thread-local collector). Do not reimplement that function to avoid a collector, and do not drop `@nogc` from the decision functions so the rest of the module can call Phobos.

Link the factory from the root module with `import tgc.gcobj`. Select it at link time with `versions "Tgc_default"` in the DUB configuration. `tgc` is the package on code.dlang.org. A hive checkout may use a path dependency while the app is unpublished.

The process-wide GC stays out of `@nogc` workers. `tgc` keeps the allocating call on the thread that made it.
