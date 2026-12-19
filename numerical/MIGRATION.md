# UIM Base numerical migration
The portable implementations of trapezoid, Simpson, central first derivative, and bisection now live in [UIM Foundation numerics](https://github.com/UIMSolutions/uim-foundation/tree/dd8d03c7fd212df025d493dfdf0d0dbf67ae5d28/numerics) (merged PR [#75](https://github.com/UIMSolutions/uim-foundation/pull/75), verified main `dd8d03c7fd212df025d493dfdf0d0dbf67ae5d28`). The DUB dependency is pinned to this exact verified revision.

The original `uim.numerical.integration` and `uim.numerical.solvers` signatures, default arguments and module paths remain available as forwarding adapters. Existing finite successful calls retain their intended numerical results, subject to normal roundoff and the new checked algorithms. New applications should use Foundation directly.

| Legacy name | Canonical replacement |
|---|---|
| `trapezoid(f,a,b,n)` | `tryTrapezoid(f,a,b,n,result)` |
| `simpson(f,a,b,n)` | `trySimpson(f,a,b,n,result)` |
| `derivativeCentral(f,x,h)` | `tryCentralDerivative(f,x,h,result)` |
| `bisection(f,a,b,tol,maxIter)` | `tryBisection(f,a,b,tol,maxIter,result)` |

Compatibility decision: the legacy scalar adapters return NaN on a checked numerical failure; they do not throw an assertion or return an unconverged bisection estimate. Bisection uses positional absolute tolerance instead of accepting a small residual as proof of a root location. Exact endpoint roots now succeed. Callbacks that throw still propagate the exception. Check NaN in legacy callers, or migrate to the boolean Foundation API. Other numerical methods remain unchanged in this step.

Foundation PR and exact main CI passed both compilers, architecture and documentation. Base's previous main workflow (run 23693882107) failed; historical logs are unavailable. The new targeted numerical CI job supplements the unchanged full project build/test job. Do not merge this PR unless targeted and full integration checks succeed. No files or repository are deleted.

See [full area-by-area migration inventory](https://github.com/UIMSolutions/uim-foundation/blob/dd8d03c7fd212df025d493dfdf0d0dbf67ae5d28/docs/architecture/uim-base-migration-2026-12-19.md) for further ownership/replacement decisions.
