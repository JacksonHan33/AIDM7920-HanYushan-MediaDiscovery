# Scene background music

User requested cheerful, scene-appropriate BGM during decorating, with a user-controlled switch. Implementation choice: three original synthesized instrumental loops bundled offline; visible toolbar control, default off, one persistent user preference across scenes. No network/audio permissions or external music service required.

1. [x] Playback eligibility test observed red, then all16 combinations passed; three unique resource names checked.
2. [x] Three deterministic stereo loops generated and checked: seaside plucked strings, flower-shop marimba, café electric piano. PCM peak/RMS/seams and AVFoundation decode verified. Ruling: local AAC encoder unavailable, so use22.05kHz stereo16-bit PCM WAV instead of relying on a codec service.
3. [x] AVAudioPlayer looping,0.7s fade-in, ambient session, persistent visible toolbar/menu toggle; view/scene-phase gating, interruption handler and headphone-disconnect opt-out implemented.
4. [x] Policy/audio/old regression checks and four Python tests passed; final unsigned iOS build succeeded. Three files verified in app bundle. Physical-device audio audibility/toggle/route/interruption verification remains pending. No commit/push in this task.

## User-directed revision2
Student rejected v1's synthesized texture as eerie. Updated original scores to sunny major-key acoustic arrangements, with system GM piano/guitar sample rendering and light percussion. Removed pad/FM/echo/sub-bass voices; retained controls/lifecycle. Five Python tests, playback policy, AVFoundation decode and updated app-bundle hashes/build passed. An8-second audition file is available; warmth remains a listening judgement for the student.
