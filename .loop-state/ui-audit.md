# UI audit — requested tri-theme synthesis

Date: 2026-12-07. Scope: current `codex/release-reliability` checkout. Evidence class: source inspection only. No physical-device UI run, screenshot comparison, accessibility service run or frame-time measurement was performed for this report. This is not a production acceptance sign-off.

## Outcome

**Phase 3 gate: NOT PASSED.** The existing Flutter design system is useful and should be extended rather than replaced. It does not satisfy all seven rules in the supplied prompt. A token inventory is provided in `design-tokens.json`; it describes actual source values rather than pretending the requested redesign has shipped.

No local `.opencode/skills`, `.claude/skills` or `.agents/skills` directories were found. The named `frontend-ui-ux`, `design-systems`, and `accessibility` skills are not available in this checkout/session catalog. Ponytail Audit guidance was inspected. No unavailable skill was represented as loaded.

## Seven-rule compliance matrix

| Rule | Source evidence | Assessment | Needed acceptance |
|---|---|---|---|
| 1. Layered, translucent, blurred, specular surfaces | `lib/ui/widgets/glass_container.dart` calls a plain `Container` with an opaque semantic surface. Its `blurSigma` and `withShadow` inputs do not affect rendering. | FAIL. The class comment promises frost but the implementation supplies a solid card. No Liquid Glass compliance claim is justified. | Implement an intentionally bounded glass surface with clipping, backdrop filtering and an opaque high-contrast fallback. Measure GPU cost before proliferating blur. Review text contrast over varied backgrounds and both appearances. |
| 2. Frosted bottom navigation with icon morphs | `home_shell.dart` uses `ChhayaNavigation`, labeled destinations, and `NavigationRail` at width 720. `chhaya_navigation.dart` uses a solid `ColoredBox`, transparent Material `NavigationBar` and one `AnimatedPositioned` indicator (`easeOutCubic`, 320 ms). Selection uses outlined/filled Material icons. | PARTIAL. Responsive, animated navigation exists; no frosted surface or actual icon morphing exists in this component. | Implement the specified morph/frost treatment without breaking destination semantics, keyboard navigation or reduced motion. |
| 3. Dense, grouped bubbles, tails, timestamps/read ticks and media cards | `chat_screen.dart` has asymmetric rounded rectangles (16/8 corner radii), replies, timestamps/status and attachment views. `message_attachment_view.dart` has image preview, voice playback and explicit decrypted-file export. | PARTIAL. Existing messenger affordances exist. An asymmetric radius is not a drawn bubble tail, and source evidence does not establish full grouping/waveform parity. | Specify adjacency/group boundaries, long/RTL text, multi-recipient receipt labels, waveform behavior and interrupted media states; verify on devices. |
| 4. SF typography and SF Symbols | `ChhayaTypography.forPlatform` maps ordinary Inter text to Cupertino system text/display on Apple platforms; brand type remains Departure Mono. App navigation uses `Icons.*`. | PARTIAL, with required platform adaptation. SF Symbols are not used throughout. | Use Apple system faces/icons where their platform and license allow. Keep licensed Inter/Material or another approved set on Android/Windows. Do not redistribute Apple font, symbol or emoji assets across platforms without checking the applicable license. Brand type can remain distinct. |
| 5. Contextual blue/green accent and neutral surfaces | Actual light accent is coral `#A84D34`; active dark accent is `#F0A38B`, with warm neutral surfaces. | FAIL against this new prompt. The existing coral identity is coherent, but it is not a blue/green context accent. | Define exactly which contexts change accent, retain stable state meanings, implement paired theme tokens and test all text/background pairs. Do not equate light/dark/system preferences with three distinct visual brands. |
| 6. Springs on every interaction, no jank | `SwipeReply` uses `SpringSimulation`. Message entrance uses `easeOutBack`; press-down uses `easeOut`; press-release uses an exponential curve. Existing comments describe some of these as springs despite non-physics implementations. | PARTIAL. There are spring interactions, but not every transition is a spring; no runtime smoothness evidence exists. | Use springs for spatial settling where helpful; retain static reduced-motion variants. Correct misleading comments, check interruption/reversal and measure release/profile builds on slow devices. Do not animate security state to imply stronger encryption. |
| 7. WCAG 2.2 AA, text scaling, reduced motion | `ChhayaMotion.reduced` handles both `disableAnimations` and `accessibleNavigation`; contextual actions have semantics; existing widget tests cover selected large-text scenes and semantic color pairs. `PressableScale` checks only `disableAnimations`. | PARTIAL / UNVERIFIED. Test source is not a complete accessibility audit. | Run native TalkBack/VoiceOver, keyboard/focus and switch-access checks; audit targets, focus order, error announcements, RTL and text scaling across flows; verify contrast on composited glass surfaces. |

## Specific implementation issues to fix

1. `GlassContainer` accepts blur/shadow settings that have no effect and claims 24px blur/78% opacity in its comment. Implement the bounded treatment or rename/remove the unused controls; do not claim frost from that class today.
2. `PressableScale`'s reduced-motion policy differs from `ChhayaMotion.reduced`: a user requesting accessible navigation alone can still get scale motion. Reuse the shared policy and verify that pointer, semantic and keyboard activation remain functional.
3. The prompt's instruction to use SF assets everywhere must be adapted to platform licensing rather than copied mechanically. The current Apple system-font proxy approach avoids bundling proprietary font files, while retaining Inter elsewhere.
4. Two dark-color systems coexist. The active `ChhayaTheme.materialDark` is warm coral/neutral; `ChhayaDarkTheme` retains a green terminal palette. Exported legacy tokens must not be mistaken for the active appearance. Test the actual MaterialApp theme wiring when redesigning.

## Component library and tooling

The app is Flutter. Storybook and axe-core are web-oriented and are not native Flutter acceptance tools. A Flutter component showcase route or Widgetbook-style development target can demonstrate the actual production widgets without adding a second React implementation. It should expose appearance, text scale, RTL, reduced motion and enabled/error/loading states. No Storybook or equivalent interactive showcase was created in this report.

Use Flutter semantics/widget accessibility checks plus Android/iOS accessibility tooling for native acceptance. Run axe only for a separately rendered web surface where it can inspect meaningful DOM; a zero axe count does not certify a native Flutter interface. Playwright/Detox also cannot be assumed to drive the current Flutter targets directly; use a verified Flutter-compatible device harness.

## Existing tests inspected, not executed

- `test/unit/ui/apple_motion_test.dart`: swipe threshold, normal/reduced contextual reply, image viewer, appearance persistence, selected contrast pairs.
- `test/unit/ui/mobile_design_test.dart`: scene fitting across viewport/text-scale/appearance cases.
- Theme and appearance test files exist; they were inventoried, not fully executed for this report.

## Next verifiable design slice

Make one bounded shared glass/navigation component with an opaque accessibility fallback, proper clipping, matching dark tokens and focused semantics tests. Capture actual device screenshots and profile its frame timings before changing every screen. Then finish bubble grouping/tails and build the Flutter showcase from shared components.

No UI screen, native asset, application code or test package was changed by this review. Full UI compliance, accessibility and smoothness remain unverified.

## Implementation follow-up in this loop

The coordinator subsequently implemented bounded ClipRRect/BackdropFilter glass with the existing blur/shadow controls and an opaque fallback for high contrast or shared reduced-motion policy. Two light/dark accessibility widget cases passed. PressableScale now uses the shared reduced-motion policy; two normal/accessible-navigation cases passed. These close the specific inert-glass and press-motion source defects above, not the complete seven-rule visual mandate. Actual composited contrast, screenshots, device performance, frosted navigation, contextual accent, full bubble design and component showcase remain outstanding.
