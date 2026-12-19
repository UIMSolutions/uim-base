# Core collection migration

Canonical owner: UIM Foundation collections, pinned to verified main
`cdcfcb17f6e28b75f5e12ebcea9258368fcac152`. Legacy `uim.core.containers.sequential.arrays.*` modules and signatures
are retained. The Base root CI exercises adapter calls; existing module tests remain.

| Legacy module | Foundation replacement | Semantics |
|---|---|---|
| chunks | arrays.chunks | preserve input views; zero size empty; no size overflow |
| compact | arrays.compact | remove null references only |
| deduplicate | arrays.deduplicate | consecutive equal values (Phobos uniq) |
| flatten | arrays.flatten | flatten exactly one nesting level, stable order; supports empty input |
| unique | arrays.unique | global first occurrence, equality-based (not necessarily hashable) |
| without | arrays.without | remove one or multiple values without mutating input |
| duplicates | arrays.duplicates | counts total occurrences minus one; optimized hash path for strings/integrals/bool, legacy equality-based fallback for other key types |

The single-value duplicates overload uses Foundation for all supported equality
types. The multi-value fallback uses Foundation's single-value count to preserve
legacy equality behavior for floating and custom types; the associative-array
key requirements remain unchanged. No Foundation code copied into Base or
Framework. New applications should use Foundation (or suitable Phobos operations)
directly. Foundation's unique and deduplicate intentionally have different
contracts; adjacent deduplication can use Phobos uniq directly.

The Framework already forwards chunks, compact, without and selected
duplicate/unique inputs. Its separate integration candidate must be reviewed
before replacing the remaining implementations there; no concurrent modification
of that PR. Other array/map functions need semantic comparison before forwarding.

## Associative maps

Existing Foundation maps implementations are sufficient, without a new pin.

| Legacy module | Disposition |
|---|---|
| check | delegate all 4 active predicates |
| every | delegate pair/key/live-value iteration; retain single-value snapshot via Phobos |
| has | delegate the one active hasValue overload; fix comparison of tuples rather than values |
| pairs | delegate all four functions; each result pair is a one-entry map, not a two-element array |
| set | delegate setValue; shallow-copy semantics, original map unchanged |
| filter, get, remove | remove inactive commented-out implementations only; point to canonical Foundation modules, no new public overloads |

No callback order is guaranteed. Live iteration must not structurally mutate the input.
Snapshot every(map, valueDelegate) preserves the prior copy-before-callback behavior.
Missing keys and null values are distinct; new code should import the explicit
Foundation maps.get API and pass a fallback, rather than revive the inactive
JSON-specific or Null!V overload. Plain maps remain technology-independent.
No code copied into Foundation; Base retains module paths and license headers.

## Grouping and positions

| Legacy function | Disposition |
|---|---|
| group.groupBy | Foundation groupCollect, preserving runtime delegates and input order per bucket |
| positions.positions | Foundation indexPositions, preserving all observed keys and ascending index order |
| array_.intersect | forward to the existing sibling intersect module; stable left-side order and duplicates |
| array_.index / indexes | retain linear equality searches (selected-key overload includes absent requested keys; not equivalent to indexPositions) |
| array_.castTo | fix the previously broken template; convert each element with Phobos std.conv.to |

Framework main already forwards groupBy and positions to these same Foundation
implementations. No new Foundation algorithm or dependency update is required.
Keep the legacy signatures and copyright headers. Tests exercise captured
runtime delegates, empty input, text and numeric keys, missing selected keys,
intersection duplicates, and element conversions in the full-package CI.
