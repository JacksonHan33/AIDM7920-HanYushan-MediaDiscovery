# Clear coastal UI implementation plan

**Goal:** implement the user's chosen blue-white visual direction, improve core task flow and add an actual logo/app icon while preserving accepted game/data.
**Architecture:** reusable HarbourTheme/press feedback, native tab navigation, focused breathing sheet, compact movie browse/detail/filter sheets, persisted existing history and favorites. Existing game remains unchanged.
**Spec:** ../specs/2026-12-11-coastal-ui-design.md

1. [x] Logo inspected; opaque1024RGB app icon and reusable brand asset wired.
2. [x] Shared theme, card home/history and focused breathing sheet implemented. Real-time/pause/resume/phase/old-history tests observed red then green.
3. [x] Independently redesigned FilmLibraryView with compact browse, Apply-only draft filters, details and1499 genuine archived poster paths in1500-title library. Search/favorites/source limits retained.
4. [x] Gallery frame and Health control rethemed; game internals/art/save/music kept.
5. [x] Existing Foundation/audio/scene checks and five Python tests passed; independent review found no important correctness issues. Agent-shell asset compiler could not contact CoreSimulator XPC even after allowing service directories. Native Xcode Run then built/signed/installed and showed `Running MoodCheck on 33的iPhone 15 Pro`; built bundle has Assets.car and AppIcon. No screenshot or full tactile acceptance claimed; student needs to review on device.

Execution is authorized by the requested UI/interaction/logo redesign and selected visual direction. Existing user-opened project path retained; no commit/push, history deletion, new permissions or background Health reads introduced.

Build-service exception: user approved write access to CoreSimulator service/log/cache directories to diagnose the actual resource compiler failure. No Health scope or credentials changed. Final native build evidence is in `evaluation/coastal-ui-build-verification.json`.
