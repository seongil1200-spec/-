# TradeBridge US for iPhone
iOS source candidate, v1.0.0 (build 1), using the same existing TradeBridge web marketplace as Android. It is **not yet signed, distributed, or Apple-approved**.

## Features
- SwiftUI home, tab navigation, English/Korean/Spanish language choice.
- Open real marketplace and account/sign-up/support/privacy/terms/delete-account flows through the iOS system browser sheet. The site remains the source of jobs and accounts; the app has no separate live jobs database or fake job records. The current login route is inherited from Android and requires end-to-end testing on iPhone.
- Native offline job-search notes, preferred location/trade, readiness checklist and gross weekly pay estimator. These local values are stored in app preferences and are not submitted to the marketplace. Do not put confidential or sensitive data in notes.
- Native reset of local plan; marketplace account removal uses the separate web account-deletion flow.
- No third-party SDK, advertising, or analytics added to this native code. The connected site's data handling must be reviewed independently when completing App Store privacy disclosures.

## Mac / Xcode
- Install Xcode 26 or later (iOS 26 SDK) per Apple's current submission rules.
- Run `bash scripts/prepare-assets.sh` from this directory to restore the checked-in base64 app icon as a PNG before opening the Xcode project.
- Open `TradeBridgeUS.xcodeproj`, select the shared scheme TradeBridgeUS and your iPhone or an iOS Simulator, and click Run.
- Deployment target: iOS 16; device family: iPhone. Proposed bundle ID: `com.tradebridge.us`. Confirm it is available in the Apple developer account; change if necessary.
- In Signing & Capabilities choose the correct Apple Developer team. Automatic signing is configured, but no team or credential is stored here.
- For TestFlight: create the app in App Store Connect, archive on a generic iOS device, then Distribute App to App Store Connect. Sign and submit only after completing the review readiness checklist.
- To smoke-test the arithmetic on macOS: `swiftc TradeBridgeUS/PayMath.swift Tests/PayMathTests.swift -o /tmp/tradebridge-pay-test && /tmp/tradebridge-pay-test`.

## App Store / TestFlight readiness — not yet verified
1. Confirm the Apple Developer Program membership and legal entity; use its actual name rather than DBA only. Confirm the bundle ID/Team. Never commit credentials or signing materials.
2. Check all screen layouts, navigation, the three language selections, real job browsing, filtering, employer registration, posting, applying, saved jobs, authentication and sign-out on a physical iPhone. Specifically verify browser login session continuity, return navigation, and whether translated web routes work. Use actual test accounts and real connectivity.
3. Confirm support, privacy, terms and account deletion pages are complete and accessible; verify actual deletion using a disposable test account. Complete privacy and age-rating declarations based on actual web service data use; provide reviewer access (demo account or approved full-feature demo).
4. Review moderation/reporting/blocking mechanisms for user-generated listings/messages; ensure they are functional and documented.
5. Evaluate App Review guideline 4.2: the app adds native planning/pay tools, but core marketplace features currently open web content, and Apple may still reject it for insufficient native functionality. Do not promise approval; migrate additional core marketplace flows to native screens and authenticated APIs if needed. The site uses the existing preview hostname; verify stable production availability, no placeholder content or access gates before submitting.
6. Use TestFlight for beta, obtain real tester feedback and fix bugs. Capture authentic screenshots, supply accurate listing metadata, and submit for review only when ready.

Apple: https://developer.apple.com/support/upcoming-requirements/
Review: https://developer.apple.com/app-store/review/guidelines/
Enrollment: https://developer.apple.com/programs/enroll/
