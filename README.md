# Infinite Merge

Native offline classic 2048 for iOS. Version 1.0.0, build 3.

- Bundle ID: `com.midsubspace.infinitemerge`
- Minimum iOS: 16.0
- SwiftUI, iPhone and iPad
- No ads, accounts, tracking or network dependencies

## Implemented
Classic 4×4 board, four-direction swipes, one merge per tile per move, two initial tiles, 90%/10% spawn probabilities, score and best score, one-step undo, automatic local saving, 2048 victory and endless continuation, game-over detection, new-game confirmation, local statistics, dark mode and optional haptics.

## Build
GitHub Actions runs on main pushes or manual dispatch. XcodeGen generates the project, Xcode compiles it, and the workflow uploads an unsigned IPA. Download the artifact from a successful run and sign it using your sideloading workflow. Unsigned IPAs cannot be installed directly. Engine unit tests are included; CI currently compiles the app but does not execute tests.

## Planned features
| Priority | Feature |
|---|---|
| High | App icon and launch branding |
| High | Individual tile movement, merge and spawn animations |
| High | VoiceOver and compact-screen improvements |
| Medium | 3×3, 5×5 and 6×6 boards with separate saves |
| Medium | Additional themes and sound effects |
| Medium | Detailed statistics and optional Game Center |
| Medium | Daily challenges and no-undo mode |
| Low | Multiple undo, shareable score cards, iCloud sync and localization |

## Changelog
### 1.0.0 build 3
Remove scrolling game container to resolve vertical swipe conflicts. Expand board to available screen area with rectangular tiles and compact controls; adapt layout for landscape. Device verification pending.

### 1.0.0 build 2
Fix Swift stored-property initialization error in GameStore. Build 1 failed during compilation; build 2 verification pending.

### 1.0.0 build 1
Initial classic game, persistence, statistics, settings, tests and unsigned IPA workflow. Build and device verification pending.

Independent implementation inspired by Gabriele Cirulli's original 2048 (https://play2048.co/).
