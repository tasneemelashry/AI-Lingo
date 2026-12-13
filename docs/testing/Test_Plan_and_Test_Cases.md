# AI-Lingo — Test Plan and Test Cases

Version tested: `main` branch, tag `v1.0.0` (December 2026). Test date: 13 December 2026.

---

## 1. State of the project (what is tested)

| Area | State in the repo |
|---|---|
| Auth (Firebase Auth) | Sign in, Sign up, Forgot password, Check email, e-mail verification, Sign out |
| Setup | Level, level check (AI placement quiz, 15 questions), Interests (min 2), Goals, Preferences, Plan ready |
| Practice and conversation | AI-generated scenarios, scenario intro, text chat with feedback and word cards, leave-chat sheet, completion and feedback screens |
| Vocabulary | Word bank, review quiz, word detail, saved offline (words + grammar lessons) |
| Grammar | 30 topics (A1 to C1), AI lesson (cached), 5-question practice |
| Progress | Streak, weekly minutes, progress test (promote / stay / review), profile |
| Data | Hive (AES-encrypted box, key in `flutter_secure_storage`) per user, profile also copied to Firestore |
| AI | Gemini through Firebase AI Logic, App Check |
| Tests in the repo | 155 automated tests in 12 files under `ai_lingo/test/` (`flutter_test`, `bloc_test`). See `Automated_Testing.md`. |

---

---

## 2. Test Plan

### 2.1 Objectives
1. Confirm that the SRS "Must" requirements work end to end: profile, scenario and dialogue generation, chat, saved words, progress, offline access, clear errors.
2. Protect the logic that decides what the learner sees (level promotion, review queue, streaks, scenario filtering) with automated tests.
3. Find defects that would break the final demonstration or lose learner data.

### 2.2 Scope
| In scope | Out of scope |
|---|---|
| Unit tests of models, cubits, validators and error mapping | Voice features (not in version 1) |
| Manual functional tests on a real Android phone | Quality of the Gemini answers (tested separately with a checklist) |
| Offline and error behaviour | iOS |
| Local data security and persistence | Load or stress testing of Firebase |
| Release-build check | Penetration testing |

### 2.3 Test levels and tools
| Level | Tool | Target |
|---|---|---|
| Unit | `flutter_test`, `bloc_test` | Models, validators, cubits with a fake AI service and fake repositories |
| Widget | `flutter_test` (planned, see Automated_Testing.md section 2.4) | Sign in, Sign up and Conversation screens |
| Manual system test | Physical Android phone, debug and release builds | Test cases in section 3.2 |
| Acceptance (UAT) | 3 to 5 learners | Setup plus one full chat without help |
| AI output review | Checklist | Level fit, topic fit, known-word reuse, number of new words |

### 2.4 Environment
- Android phone with the app installed from a **release** build (and a debug build for the data-inspection tests).
- Firebase project with Auth, Firestore, AI Logic and App Check; two test accounts (A and B); one account with a verified e-mail and one without.
- Network cases: normal Wi-Fi, airplane mode, throttled network.
- Tools: `flutter test`, `adb` (for `run-as` on the debug build).

### 2.5 Entry and exit criteria
| Entry | Exit |
|---|---|
| Build installs and opens | 100% of automated tests pass |
| Test accounts and Firebase project ready | All "High" manual cases executed and passed |
| `flutter pub get` and `flutter analyze` succeed | No open Critical or High bug (BUG-01 and BUG-02 closed) |

### 2.6 Risks
| Risk | Mitigation |
|---|---|
| Free-tier AI limits (HTTP 429) during testing | Test with few accounts, cache lessons, check the message "Too many requests for now" |
| Release build behaves differently from debug (permissions, App Check) | Run the whole smoke list on a release APK (TC-R01 to TC-R03) |
| Little time before the rehearsal | Run High-priority cases first (marked **H**) |
| Logic classes with hard dependencies (see Automated_Testing.md section 2.4) cannot be unit tested yet | Cover them with manual cases and a small refactor after the demo |

### 2.7 Roles
Test design, execution and bug fixing were carried out by the project lead. Fixes to shared files are reviewed in a pull request before merging.

---

## 3. Test Cases

### 3.1 Automated test cases
155 automated tests (154 passing, 1 skipped for an open bug at the time of the run) in 12 files. The full list, setup and results are in [`Automated_Testing.md`](Automated_Testing.md).

### 3.2 Manual test cases
Priority: **H** high, **M** medium, **L** low. "Result" is filled during execution (Pass / Fail / Blocked + bug ID).

**Authentication**

| ID | P | Steps | Expected result | Result |
|---|---|---|---|---|
| TC-A01 | H | Sign up with a new e-mail, name and password `abcd1234` | Account created; "Check your email" screen; verification e-mail arrives | |
| TC-A02 | M | Sign up with password `abc1234` and then `abcdefgh` | Messages "Use at least 8 characters" and "Use letters and numbers"; no request sent | |
| TC-A03 | M | Sign up with `user@@x.com`, empty name | "Enter a valid email" and "Enter your first name" | |
| TC-A04 | M | Sign up with an e-mail that already exists | "This email already has an account. Try signing in." | |
| TC-A05 | H | Sign in with a wrong password; then with an unknown e-mail | The same message both times: "Email or password is incorrect." | |
| TC-A06 | M | Forgot password with a registered and an unregistered e-mail | Both show the "Check your email" screen (no hint about which exists) | |
| TC-A07 | M | Airplane mode, then Sign in | "You're offline. Connect to continue." | |
| TC-A08 | H | Sign up, close the app before verifying, open it again | Splash leads to "Check your email" (not to Home) | |
| TC-A09 | H | Verify the e-mail, tap the check button | Continues to Setup | |
| TC-A10 | H | Profile, Sign out | Welcome screen; back button does not return to the app | |

**Setup**

| ID | P | Steps | Expected result | Result |
|---|---|---|---|---|
| TC-S01 | H | On Interests select 1, then 2 topics | Continue enabled only from 2; counter text matches | |
| TC-S02 | H | Level check: answer 15 questions | One question at a time, no feedback shown; result screen shows a level and a summary | |
| TC-S03 | M | Level check: tap "Skip the check" | Returns to the level choice without error | |
| TC-S04 | M | Level result: choose a different level | The chosen level is used in Plan ready | |
| TC-S05 | H | Finish Setup, close the app, reopen | Home opens directly (no setup again) | |
| TC-S06 | M | Level check with airplane mode | Error message with a way to retry or skip; no crash | |

**Practice and conversation**

| ID | P | Steps | Expected result | Result |
|---|---|---|---|---|
| TC-C01 | H | Open Practice | 5 scenarios fit the level and interests; each shows time and new-word count | |
| TC-C02 | H | Start a chat | The AI greets within about 30 s; loading state first; the reply box is enabled | |
| TC-C03 | H | Reply `I want a coffee` | A feedback line appears; a corrected sentence is offered when needed | |
| TC-C04 | M | Reply with an Arabic word | A word card with the English word opens; "Save" stores it | |
| TC-C05 | H | Reply three times | After the closing AI turn the chat is finished; Conversation complete shows turns, known and new words | |
| TC-C06 | H | Open Feedback from the complete screen | Corrections and praise match the replies | |
| TC-C07 | M | Leave a chat after one reply | The sheet warns; after leaving, the session is recorded | |
| TC-C08 | M | Leave a chat before replying | No session is recorded | |
| TC-C09 | H | Turn on airplane mode after the first AI message and send a reply | Error message; the typed text stays available to resend; no crash | |
| TC-C10 | M | Send an empty or space-only reply | Nothing is sent | |
| TC-C11 | M | While the AI is thinking, tap send again | Send and input are disabled; no duplicate message | |
| TC-C12 | M | Finish all suggested chats | New situations are loaded and do not repeat finished titles | |

**Vocabulary and grammar**

| ID | P | Steps | Expected result | Result |
|---|---|---|---|---|
| TC-V01 | H | Save a word in a chat, close and reopen the app | The word is in Vocabulary | |
| TC-V02 | M | Save the same word again (different case) | No duplicate | |
| TC-V03 | H | Review words: answer correctly 3 times | The word becomes "Known" | |
| TC-V04 | M | Answer wrong on a word with mastery 0 | Mastery stays 0 (never negative); the review count goes up | |
| TC-V05 | M | Open a word and use "Use in a chat" | Practice opens | |
| TC-V06 | M | Saved offline: airplane mode, open words and a cached lesson | Both open without a network | |
| TC-G01 | M | Open a grammar topic | The lesson loads once and is cached; reopen offline works | |
| TC-G02 | M | Grammar practice (5 questions) | Answer feedback after each question; best score is kept | |

**Progress**

| ID | P | Steps | Expected result | Result |
|---|---|---|---|---|
| TC-P01 | M | New account, open Progress | Empty state, no crash, zeros | |
| TC-P02 | H | Finish 3 chats | Minutes, streak and weekly chart match; the progress test becomes available | |
| TC-P03 | H | Take the progress test | Result is Promote, Stay or Review; the level changes only on Promote | |
| TC-P04 | M | Use the app on two days in a row | Streak is 2; skipping a day resets it | |

**Offline, performance and security**

| ID | P | Steps | Expected result | Result |
|---|---|---|---|---|
| TC-O01 | H | Airplane mode: open Vocabulary, Saved offline, Progress, Profile | All work normally | |
| TC-O02 | M | Airplane mode: open Practice | A clear message and a retry action; saved content is reachable | |
| TC-N01 | M | Throttle the network heavily and start a chat | After 30 s: "This is taking too long. Please try again." | |
| TC-N02 | L | Set system font size to the largest | Text scales but is clamped (0.9 to 1.15); no overflow | |
| TC-N03 | L | Rotate the phone | Stays in portrait | |
| TC-SEC01 | H | Debug build: `adb shell run-as com.ailingo.app`, copy the Hive file, run `strings` | Saved words and answers are not readable | |
| TC-SEC02 | H | Sign in as A, save words, sign out, sign in as B | B sees none of A's words, sessions or scenarios | |
| TC-SEC03 | M | Search the repository for API keys | No Gemini key in the source (Firebase AI Logic is used) | |
| TC-R01 | H | Build `flutter build apk --release`, install, sign in | Sign in works | |
| TC-R02 | H | Release build: start a chat | The AI answers | |
| TC-R03 | H | Release build: kill and reopen the app | Words and sessions are still there | |

---

### 3.3 Manual execution status
The 51 manual cases were written for a real Android phone (release build). Their "Result" cells are filled in as each case is run. Automated results are in `Automated_Testing.md` and bug results in `Bug_Reports.md`.
