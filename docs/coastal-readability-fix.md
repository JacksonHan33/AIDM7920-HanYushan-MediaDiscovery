# Coastal readability correction

The user approved the single light coastal mockup. Cause: fixed light app surfaces had inherited dark-mode system navigation labels, secondary text, search and Form rows.

Applied root `preferredColorScheme(.light)` (app only), startup UIKit navigation/tab/search appearances and matching SwiftUI toolbar schemes/backgrounds. All navigation titles use navy; gallery introduction and readable captions use explicit slate. Filter group headings and footers have explicit foregrounds; form rows are white and reset row soft blue. Scene number badges use navy with white digits. Search prompt uses slate. This also covers the Health and breathing captions. No film/session/game logic changes.

Colors: title #193B57, secondary #486178, background #F2F8FD, soft blue #DFF0FB. Action blue is #216FA8, slightly deeper than mockup #277DBA to keep small controls above 4.5:1 even on soft blue. The nine foreground/background combinations pass WCAG contrast calculations; see evaluation/coastal-contrast-verification.json. System placeholder/disabled styles and image content are not covered by those palette calculations.

Verify on iPhone: records title; film nav/search; gallery intro; filter headings, rows and footers; bottom tabs; repeat while the system appearance is dark. Phone visual acceptance is pending; no generated mockup is presented as a real device screenshot.
