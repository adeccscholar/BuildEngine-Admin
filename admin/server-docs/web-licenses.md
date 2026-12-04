# Browser JavaScript: Licenses and Attribution

[TOC|Content]

The BuildEngine Server runs its UI on the server's own origin. It does
**not** load Mermaid, highlight.js or MathJax from a public CDN at page-view
time. These assets are installed as version-pinned BuildEngine-managed tools
with SHA-256 verification before being served through the local `/js/` and
`/assets/` routes.

## Existing browser libraries

| Component | Managed version | Upstream project license | Local license copy |
| --- | --- | --- | --- |
| [Mermaid](https://github.com/mermaid-js/mermaid) | 11.17.2 | MIT, including the upstream copyright and permission notice | [LICENSE](/js/mermaid/LICENSE.txt) |
| [highlight.js](https://github.com/highlightjs/highlight.js) | 11.12.0 | BSD-3-Clause | [LICENSE](/js/highlighting/LICENSE.txt) and [NOTICE](/js/highlighting/NOTICE.txt) |
| [MathJax](https://github.com/mathjax/MathJax) | 3.2.2 | Apache-2.0 | [LICENSE](/js/mathjax/LICENSE.txt) |

The license files were copied from the exact version tags of the respective
upstream projects. The BuildEngine-managed asset installer places them next
to the respective runtime assets. Existing deployed tool directories that
predate this change need their metadata/notice files installed before those
local license URLs become available. Nothing in this page changes the
licenses or ownership of these projects.

## First-party navigation

The three server reading modes, hamburger button, keyboard controls and
preference persistence are original BuildEngine-Common JavaScript. They
introduce **no new third-party dependencies**, no external fonts and no
tracking/telemetry network requests. Navigation preferences are stored only
in the browser's origin-scoped storage.

## Verification obligations

The exact bundled distributions may contain additional incorporated works.
The pinned upstream project license is not automatically a complete
file-by-file audit of every transitive work included in a minified browser
bundle. Before redistribution outside the existing deployment, compare
the downloaded distribution's accompanying notices with the project-level
LICENSE/NOTICE material and preserve any additional required attributions.

This page records version-specific source evidence and the delivery paths,
not a blanket legal certification of every transitive component.
