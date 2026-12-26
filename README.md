# UIM Base — legacy package, staged retirement

**Status (2026-12-26):** UIM Base is being consolidated into the active UIM
and Neko ecosystem. Do not start new development on `uim-base` or copy the
legacy umbrella into another package. The source remains available while
replacement APIs, supported releases and consumers are verified.

## Replacement ownership

| Legacy area | Canonical destination |
| --- | --- |
| Portable collections, errors, identifiers, strings, types, numerics and patterns | [uim-foundation](https://github.com/UIMSolutions/uim-foundation), `uim.foundation.*` |
| INI, JSON, XML, YAML, property lists, portable i18n | Foundation format subpackages; Framework for transport, gettext/loading and legacy integration |
| Commands, named events, repositories and service lifecycle | [uim-framework](https://github.com/UIMSolutions/uim-framework), existing service/OOP integration with Foundation |
| CSS and HTML | Framework `uim.web.css`, `uim.web.html`; no parallel tag class hierarchy |
| OData | [vibe-odata](https://github.com/UIMSolutions/vibe-odata), `vibe.odata`; not a second Framework protocol stack |
| Compiler scaffolding | Empty/import-only packages, no compiler to migrate; real tooling in [uim-developer](https://github.com/UIMSolutions/uim-developer) |
| Domain entities | Portable identity/validation in Foundation; typed service contracts in Framework and domain/application rules in the owning bounded context |
| BIM | Preserve existing 20 source modules until domain ownership and geometry/property validation are decided |
| GraphQL | Prior Framework syntax proposal was not merged. An explicit supported scope and safe execution contract are still required. |

The historical [retirement inventory and current checkpoint](https://github.com/UIMSolutions/uim-foundation/blob/main/docs/architecture/uim-base-retirement.md)
records the staged migration decisions and caveats. Source-path matching alone
does not establish behavioral or source compatibility.

## Latest verified migration candidates

- [Foundation PR #93](https://github.com/UIMSolutions/uim-foundation/pull/93)
  was merged after DMD, LDC, architecture and documentation-build checks.
  The checked adaptive Simpson and Romberg APIs are exported through
  `uim.foundation.numerics`; invalid or exhausted numerical work returns
  false/NaN, not a silently accepted estimate.
- [vibe-odata PR #26](https://github.com/UIMSolutions/vibe-odata/pull/26)
  was merged after LDC build/test, HTTP smoke and generated-entity checks.
  Remote search and custom query options extend the existing Query and typed
  client. They do not implement local search or arbitrary custom server options.

These are Git main changes, not claims that a released DUB package already
contains them. Choose verified released versions for production consumers.
Existing APIs and migration details are linked in the destination repositories.

## HTML replacement guidance

The legacy `htmls` package contains 71 source D files plus the example and
umbrella module. Its element/attribute/document, forms, lists, table and
semantic/media roles correspond to the existing Framework web HTML model.

- `DHtmlElement`, `IHtmlElement`, `DHtmlAttribute` → `HtmlElement`,
  `HtmlNode`, `htmlElement`, `attr`, `boolAttr`, `text`, `add`,
  `getAttr`, `addClass` in `uim.web.html`.
- Legacy document title/lang/charset, metadata, stylesheet and script APIs →
  `htmlDocument` and the existing fluent document methods. Placement and
  output whitespace are not guaranteed identical.
- Form/input/label/button/select/textarea/list/table helpers → corresponding
  Framework helpers; use the existing generic `htmlElement(tag)` and
  `attr(name,value)` / `boolAttr(name)` for tags or attributes without a
  convenience helper (canvas, cite, hgroup, search, output, table sections,
  closedby, row/column spans, form association, etc.).
- Legacy HTML content and attribute values are concatenated without contextual
  escaping; tag names and self-closing behavior are caller-controlled. Do not
  copy those renderers into Framework or silently substitute raw markup for
  text. Framework separates text/attribute escaping from intentional trusted
  raw HTML; raw markup, executable scripts, CSS and URLs still require their
  own trust policy. This is a migration guide, not a security certification or
  drop-in legacy facade.

No individual legacy classes need to be retained just to implement a tag
factory or single attribute setter. The example/test cases and downstream
imports must still be verified when switching.

## Retirement gate

A fresh scan on 2026-12-26 found no exact `uim-base` reference in 103 tracked
DUB manifests/selections in nine accessible current scoped repositories.
That is not proof of no released or external consumers. Framework main was
not fully green at that checkpoint; independent repairs are in progress.

Keep this repository and its historical tags intact until all remaining
nonempty legacy areas have a verified disposition (including BIM, GraphQL,
remaining numerics, OOP/event/format compatibility), consumer imports and
build/release references are checked, current replacement and downstream
CI is successful, and a migration notice with validated release versions is
published. Archive it read-only after those gates rather than deleting history.

Existing copyright and license statements remain with their source.
