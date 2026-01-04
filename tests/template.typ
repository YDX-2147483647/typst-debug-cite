//! The common template for tests.
//! It simplifies outputs for comparison.
//!
//! Usage:
//!
//! ```
//! #import "template.typ": debug-cite, template
//! #show: template
//! ```

#import "../src/lib.typ": debug-cite as _debug-cite

#let debug-cite = _debug-cite.with(
  __internal-formatter: x => html.script(repr(x)),
)

#let template(body) = {
  // Simplify outputs for comparison.
  show bibliography: none
  body
}
