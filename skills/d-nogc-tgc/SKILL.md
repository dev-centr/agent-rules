---
name: d-nogc-tgc
description: >-
  Use when writing D, choosing @nogc versus the process GC, nogc, tgc,
  Tgc_default, import tgc.gcobj, thread-local GC, a Phobos function with no
  @nogc implementation, std.process from @nogc code, or the collector for a
  DUB package.
---

# @nogc versus tgc

Follow [general/d-nogc-tgc.md](../../general/d-nogc-tgc.md).

## Decide per function

1. If every call in the function is already `@nogc`, mark the function `@nogc`.
2. If a needed function has no `@nogc` implementation, leave the decision function `@nogc` and make the allocating call from a thread that uses `tgc`.
3. Do not mark a function `@nogc` and then call allocating Phobos from it.
4. Do not add `tgc` to a program that never calls a non-`@nogc` function.

## Link it

In the root module (`source/app.d`, or the library's package module):

```d
import tgc.gcobj;
```

In `dub.sdl`, on the configurations that run:

```sdl
dependency "tgc" version="~>0.2.0"
versions "Tgc_default"
```

A path dependency on the hive checkout is for an unpublished app. A published package uses the registry version. `tgc` is already on code.dlang.org.

`Tgc_default` selects `gcopt=gc:tgc` at startup. Without that version, the process still needs `import tgc.gcobj` and the runtime flag `--DRT-gcopt=gc:tgc`.

## What stays where

| Work | Collector |
| --- | --- |
| Path membership, command classification, other pure checks | `@nogc` |
| `std.process`, and file or JSON calls that are not `@nogc` | `tgc` on that thread |

Shared GC data across threads uses a `tgc` region (`import tgc`). Private allocations do not need a region.
