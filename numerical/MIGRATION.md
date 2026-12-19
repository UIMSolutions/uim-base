# UIM Base numerical migration
The portable implementations of trapezoid, Simpson, central first derivative, and bisection now live in [UIM Foundation numerics](https://github.com/UIMSolutions/uim-foundation/tree/dd8d03c7fd212df025d493dfdf0d0dbf67ae5d28/numerics) (merged PR [#75](https://github.com/UIMSolutions/uim-foundation/pull/75), verified main `dd8d03c7fd212df025d493dfdf0d0dbf67ae5d28`). The DUB dependency now pins the later verified main revision listed below, which includes this migration.

The original `uim.numerical.integration` and `uim.numerical.solvers` signatures, default arguments and module paths remain available as forwarding adapters. Existing finite successful calls retain their intended numerical results, subject to normal roundoff and the new checked algorithms. New applications should use Foundation directly.

| Legacy name | Canonical replacement |
|---|---|
| `trapezoid(f,a,b,n)` | `tryTrapezoid(f,a,b,n,result)` |
| `simpson(f,a,b,n)` | `trySimpson(f,a,b,n,result)` |
| `derivativeCentral(f,x,h)` | `tryCentralDerivative(f,x,h,result)` |
| `bisection(f,a,b,tol,maxIter)` | `tryBisection(f,a,b,tol,maxIter,result)` |

Compatibility decision: the legacy scalar adapters return NaN on a checked numerical failure; they do not throw an assertion or return an unconverged bisection estimate. Bisection uses positional absolute tolerance instead of accepting a small residual as proof of a root location. Exact endpoint roots now succeed. Callbacks that throw still propagate the exception. Check NaN in legacy callers, or migrate to the boolean Foundation API. Other integration and root-finding algorithms remain unchanged.

Foundation PR and exact main CI passed both compilers, architecture and documentation. Base's previous main workflow (run 23693882107) failed; historical logs are unavailable. The new targeted numerical CI job supplements the unchanged full project build/test job. Do not merge this PR unless targeted and full integration checks succeed. No files or repository are deleted.

See [full area-by-area migration inventory](https://github.com/UIMSolutions/uim-foundation/blob/dd8d03c7fd212df025d493dfdf0d0dbf67ae5d28/docs/architecture/uim-base-migration-2026-12-19.md) for further ownership/replacement decisions.

## Linear algebra migration (Foundation PR #77)
Foundation [PR #77](https://github.com/UIMSolutions/uim-foundation/pull/77) and exact main CI are green (DMD, LDC, architecture, documentation). The numerical manifest now pins `97fdd9e5c1b82c039baafcf04f4c64f5ab6b32ad`. Vector dot, norm, normalization, cross and matrix multiplication, matrix-vector multiplication, transpose and linear system solve forward to the canonical Foundation algorithms. Legacy Vector and Matrix structs remain for compatibility; no files or public type names removed. Their zero-sized allocation constructors now explicitly fill elements with zero (D floating defaults are NaN). Legacy metadata can disagree with storage; migrated matrix operations reject mismatches.

Scalar dot/norm return NaN on failure and no longer promise `nothrow` because the Foundation checked signatures do not declare it. Other migrated operations throw an ordinary Exception on invalid input instead of relying on debug assertions; solve uses relative pivot tolerance 1e-12 and rejects singular/near-singular systems. No claim of accurate solutions for ill-conditioned inputs. Existing determinant/LU, elementwise operators and optimization/statistics have not been migrated. New code should use checked Foundation functions directly. See [linear algebra migration table](https://github.com/UIMSolutions/uim-foundation/blob/97fdd9e5c1b82c039baafcf04f4c64f5ab6b32ad/docs/architecture/uim-base-linear-algebra-migration.md). Require both targeted and full project CI before merging.

## Statistics and bounded optimization (Foundation PR #78)
Foundation [PR #78](https://github.com/UIMSolutions/uim-foundation/pull/78) supplies checked statistics and golden-section minimization. The dependency pins verified main `808538aa7039b765cc0cf6b84f906b3a2221d8c1`. All ten legacy statistics functions, Vector.mean and goldenSectionSearch now forward to Foundation. The legacy sample default remains true and legacy function signatures stay intact. Empty/invalid data, mismatched lengths, undefined statistics or exhausted optimization return NaN (all elements NaN for regression/quartiles). Golden-section search has a defensive 1000-iteration budget; callers needing another budget should call Foundation. R-squared is Pearson r² for simple OLS with intercept; constant y or x is undefined. Numeric precision remains target dependent. Newton, secant, gradient descent and other legacy operations remain pending. See [canonical migration table](https://github.com/UIMSolutions/uim-foundation/blob/808538aa7039b765cc0cf6b84f906b3a2221d8c1/docs/architecture/uim-base-statistics-optimization-migration.md).

## Plist build compatibility
The existing Framework owner is `uim.oop.containers.plist`. No second Plist implementation is introduced into Foundation, and no Framework dependency is added to Base (overlapping `uim.core` modules would conflict). Until callers migrate, the Base package retains its public API. The stale UIMException base is replaced with Exception, nested const payload copying avoids casts, and std.json object construction/read access is adapted. These build compatibility changes do not claim a complete Plist format/feature migration. The entire Base build remains a merge gate.

## Open scalar roots (Foundation PR #79)
[PR #79](https://github.com/UIMSolutions/uim-foundation/pull/79) and exact main CI passed DMD, LDC, architecture and documentation. Both Base manifests pin `cdcfcb17f6e28b75f5e12ebcea9258368fcac152`. `newton` and `secant` now forward to the canonical checked Foundation solvers with the former positive `tol` used for both step and residual tolerance; signatures/defaults unchanged. Exact roots succeed; otherwise both tolerance conditions must hold. Invalid input, stagnation, nonfinite results, zero derivative, degenerate secant or iteration exhaustion return NaN, not the last estimate. Callback exceptions propagate. These methods do not prove a positional root error bound. See [migration and numerical contracts](https://github.com/UIMSolutions/uim-foundation/blob/cdcfcb17f6e28b75f5e12ebcea9258368fcac152/docs/architecture/uim-base-open-root-solvers-migration.md). Gradient descent remains pending.

## Collections compatibility
See [core collection migration](../core/COLLECTIONS-MIGRATION.md). Base core now directly depends on the same verified Foundation revision. No Framework dependency or competing copy of these helpers is added.
