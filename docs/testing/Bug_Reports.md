# AI-Lingo — Bug Reports

Bugs were found by reading the code and running the automated tests, and fixed in the code. "Resolved in code" means the fix is written and reviewed; the last column says how it is verified. Update the status after the check is done.

## Summary

| ID | Severity | Title | Area | Status |
|---|---|---|---|---|
| BUG-01 | **Critical** | Release build has no INTERNET permission | Android | **Fixed and verified** |
| BUG-02 | **High** | Learner data can be deleted on the next launch | Local storage | Resolved in code, verification pending |
| BUG-03 | Medium | Suggestions of the previous account stay after switching accounts | State | Resolved in code, verification pending |
| BUG-04 | Medium | "No connection" screen is never shown | Navigation | Resolved in code, verification pending |
| BUG-05 | Low | "Available offline" switch and "Found in" row do nothing | Vocabulary | Resolved in code, verification pending |
| BUG-06 | Low | Test schedule can be one day late around daylight-saving changes | Progress | Open, deferred (low priority) |

---

### BUG-01 — Release build has no INTERNET permission
- **Where:** `android/app/src/main/AndroidManifest.xml`. `INTERNET` existed only in the debug and profile manifests.
- **Steps:** `flutter build apk --release`, install, try to sign in.
- **Expected:** sign in, Firestore and Gemini work as in debug.
- **Actual:** network calls would fail in the release APK only.
- **Resolution:** added `<uses-permission android:name="android.permission.INTERNET"/>` to the main manifest (present on `main`, tag `v1.0.0`).
- **Verification:** the release APK was installed and works.

### BUG-02 — Learner data can be deleted on the next launch
- **Where:** `lib/core/storage/local_store.dart`.
- **Cause:** when secure storage threw an error, `loadKey()` returned a new random key without saving it. The existing encrypted box could not be opened with it, and the `catch` in `open()` deleted the box (words, sessions, tests, profile). Because the key was not saved, the same happened at every launch.
- **Steps (keystore unavailable or reset):** make secure storage fail once, save words, restart.
- **Expected:** data stays.
- **Actual:** the box is deleted silently and the app starts empty.
- **Resolution:** `loadKey()` retries once and returns `null` if the key cannot be read. In that case the app uses a temporary session box and the real box stays on disk untouched. The box is deleted only when the key was read successfully and the box is still unreadable.
- **Limit:** if the key is lost for good (for example the box is restored without the key), the data cannot be decrypted and is lost. This is expected for encrypted data.
- **Verification:** save words, restart the app, confirm they remain. The class is not covered by unit tests yet (it needs a mock of secure storage).

### BUG-03 — Previous account's suggestions remain after an account switch
- **Where:** `lib/features/practice/cubit/scenarios_cubit.dart`, created once in `app.dart`.
- **Steps:** sign in as A (A2), open Practice, sign out, sign in as B (C1), open Practice within 6 hours.
- **Expected:** suggestions made from B's profile.
- **Actual:** B sees A's list until 6 hours pass.
- **Resolution:** the cubit follows the user id. When it changes it clears the load time, the session counter and the state, so the next screen loads new suggestions. A late answer of a request made for the old account is ignored.
- **Verification:** the test in `known_issues_test.dart` (the `skip` is removed after the fix) and the two-account manual check.

### BUG-04 — "No connection" screen is never shown
- **Where:** `Routes.noConnection` was registered but nothing opened it.
- **Expected:** when the learner opens Practice without internet, a screen offers "Open saved items" and "Try again".
- **Resolution:** `PracticeScreen` listens to `ScenariosCubit`. On an error it checks the connection with a DNS lookup (3 s). If there is no connection it opens the No connection screen; otherwise the normal error view stays. The check does not depend on the exception type, because the HTTP client can wrap socket errors.
- **Verification:** turn on airplane mode, open Practice, expect the screen; turn it off, tap "Try again", expect suggestions.

### BUG-05 — "Available offline" switch and "Found in" row do nothing
- **Where:** `app_router.dart` (`onOpenLesson: () {}`) and `word_detail_screen.dart`.
- **Actual:** the row looked tappable but did nothing, and the switch changed only a local value. Every saved word is already stored on the device, so the switch promised a choice that does not exist.
- **Resolution:** the switch is removed. The "Found in" row is information only (no arrow, no tap) with a chat icon. `NavRow.onTap` is now optional.
- **Verification:** open a saved word and check that the switch is gone and the row gives no tap feedback.

### BUG-06 — Test schedule can be one day late around daylight-saving changes
- **Where:** `LearningState.daysSinceTest` subtracts two local midnights with `difference(...).inDays`.
- **Actual:** across a clock change the difference is 6 days 23 hours and counts as 6 days.
- **Status:** open, low priority, not fixed in this release.
- **Suggested fix:** compare calendar dates (`DateTime.utc(y, m, d)`) before subtracting.

---

### Observations (not defects)
- On a fresh login the splash waits up to 8 seconds for Firestore when the profile is not stored locally and the phone is offline.
- `google-services.json` is committed. This is normal for Firebase; restrict the API key in Google Cloud and keep App Check enforced.
- The release build is signed with the debug key (acceptable for a demo, not for a store release).
- One info-level lint remains in `gemini_ai_service.dart:134` (braces around an `if`).
