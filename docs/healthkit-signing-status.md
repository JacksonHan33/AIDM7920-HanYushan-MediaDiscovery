# HealthKit integration status — 2026-11-20

## Real-device verification update
Student added HealthKit through Xcode, successfully rebuilt/installed and explicitly reported granting permission. Shared screenshot confirms both heart-rate and HRV SDNN values with separate timestamps rendered in the app. Do not preserve personal sample values in this repository. Earlier profile failure is historical; current student Xcode signing and real-device read path are verified by this evidence. Entitlement is configured, and user-initiated authorization UI is enabled. Revocation/no-record paths still require manual checks.

Implemented read-only HKHealthStore authorization and latest heart-rate / HRV SDNN queries, timestamps, old-data label, no-read-data and error states. Health samples are not persisted or uploaded. No pressure inference from HRV.

Unsigned iOS compilation succeeded. Signed build using installed provisioning profile failed: profile `com.hanyushan.MoodCheck` lacks HealthKit and its entitlement. This is a confirmed local profile failure, not proof that the user's entire account can never support HealthKit.

Default project does not request HealthKit entitlement and UI does not invoke HealthKit authorization while `MoodHarbourHealthEnabled` is absent/false. To enable: configure HealthKit capability and a matching valid provisioning profile in Xcode, set CODE_SIGN_ENTITLEMENTS to MoodCheck/MoodCheck.entitlements, add Boolean MoodHarbourHealthEnabled=true to generated Info.plist, then verify signed build and real-device permission/read behavior. Do not switch UI flag before signing succeeds. No account purchase or signing portal mutation performed.
