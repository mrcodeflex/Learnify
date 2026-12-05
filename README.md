# Learnify

**Learn 12 Languages Without Login.** A Duolingo-style language learning app built
with Flutter. No login, no sign-up, no backend, no API key. All data is stored on
the phone. Lessons work fully offline; only the microphone feature uses the
phone's own speech recognition.

## Features

- **12 languages**: Bangla, English, German, French, Portuguese, Spanish, Korean,
  Hindi, Urdu, Arabic, Chinese, Japanese - each with name, code, flag, script name,
  TTS locale and a full native alphabet.
- **Home**: XP, hearts (5), streak flame, language search, daily goal (50 XP) and a
  grid of all languages with progress.
- **Duolingo path** per language: winding zig-zag skill tree, unit banners
  (CEFR A1 -> B1), locked / pulsing current / gold-crown skill nodes, lessons list.
  Unlock rule: finish a skill to unlock the next one (and Unit N to unlock Unit N+1).
- **Alphabet (Level 0)**: tap a letter to hear it (flutter_tts, speed 0.5) with the
  big letter, sound and an example word.
- **Lessons**: 4 question types in every lesson (multiple choice, listen & choose,
  fill in the blank, match pairs), +10 XP, hearts, "Out of Hearts" screen,
  celebration screen with XP and accuracy.
- **Live Talking**: 8 scenarios x 3 difficulties, WhatsApp-style chat, AI tutor
  avatar with speaking indicator, waveform while listening, live transcript
  (`partialResults: true` + `ValueNotifier`), scoring with Word Error Rate +
  Levenshtein distance, green / red word highlighting, +20 XP per sentence above
  70, Free Talk mode and an end summary. Microphone permission is handled with a
  dialog (including "open settings" when permanently denied).
- **Profile**: total XP, level (XP / 100), streak, lessons done, hearts, weekly XP
  bar chart (Mon-Sun), progress per language, reset.
- **Leaderboard**: offline fake ranking of 10 learners, you are highlighted.

## Curriculum

Per language: **10 units x 2 skills x 10 lessons x 10 questions = 200 lessons and
2000 questions** (24,000 for all 12 languages).

| Unit | CEFR | Skills |
| --- | --- | --- |
| 1 Basics & Greetings | A1 | Greetings & Hello, Goodbye & Politeness |
| 2 Numbers & Time | A1 | Numbers 1-100, Days, Months, Time |
| 3 Family & People | A1 | Family Members, Describing People |
| 4 Food & Drink | A1 | Food & Vegetables, At Restaurant & Drink |
| 5 Daily Life & Home | A2 | Home & Rooms, Daily Routine |
| 6 Travel & Transport | A2 | Travel & Directions, Transport & Airport |
| 7 Shopping & Money | A2 | Shopping & Clothes, Money & Price |
| 8 School & Work | B1 | At School & Study, Job & Office |
| 9 Health & Emotion | B1 | Body & Health, Feelings & Emotions |
| 10 Conversation & Advanced | B1 | Conversation & Questions, Exam & Advanced Sentences |

### How the content works

Real translations live in `lib/data/content/skills_*.dart`, one pipe-separated line
per word or sentence in the fixed order `bn|en|de|fr|pt|es|ko|hi|ur|ar|zh|ja`.
`lib/data/curriculum_data.dart` turns those word banks into the 10 lessons of 10
questions for every skill (deterministic, so a lesson is always the same).
Questions are asked in English (in Bangla for the English course).

To make the course bigger, just add more lines to a skill's list - no other code
changes are needed. Sentence lines mark the hidden word with `[brackets]`.

Live Talking scripts are in `lib/data/talking_scenarios.dart`: every scenario has
10 exchanges in English and Bangla, and its first 3 exchanges in all 12 languages.

## Project structure

```
lib/main.dart                      app entry + bottom navigation
lib/theme/app_theme.dart           colours and theme
lib/models/                        language, lesson and talking models
lib/data/                          languages, curriculum, content, scenarios
lib/services/                      storage, tts, speech, evaluator, sound
lib/screens/                       home, path, alphabet, lesson, talking, profile, leaderboard
lib/widgets/                       progress bar, hearts, buttons
android/                           Android project (com.learnify.app, minSdk 21)
.github/workflows/build.yml        GitHub Actions: builds the release APK
```

## Build the APK on GitHub from your phone (no PC)

### Easiest way: upload the ZIP

1. Open **github.com** in your phone browser and sign in (use "Desktop site" if
   buttons are hidden).
2. Tap **+ -> New repository**, name it `learnify`, press **Create repository**.
3. Tap **uploading an existing file** (or **Add file -> Upload files**) and choose
   **`learnify.zip`** (do not unzip it). Press **Commit changes**.
4. Tap **Add file -> Create new file**. In the name box type exactly
   `.github/workflows/build.yml` (typing the `/` creates the folders).
5. Open the separate `GITHUB_ACTIONS_build.yml` file (it is also inside the ZIP -
   unzip a copy on your phone to read it, but only upload the ZIP), copy all of its
   text and paste it into the editor. Press **Commit changes**.
6. Open the **Actions** tab. The workflow *Build Learnify APK* starts by itself
   (or tap it -> **Run workflow**). It needs about 6-10 minutes.
7. When it shows a green tick, download the APK:
   - **Releases** (right side of the repo page) -> **Learnify latest build** ->
     **app-release.apk**, or
   - open the finished run -> **Artifacts** -> `learnify-release-apk`.
8. Open the downloaded APK and allow "Install unknown apps" for your browser.

### If you can upload the unzipped folder

Unzip on your phone or PC and upload all files and folders (including the hidden
`.github` folder) to the repository. Every push builds a new APK.

## Build locally

```
flutter pub get
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

Use Flutter 3.22.x (Dart 3.4), JDK 17.

## Notes

- **Text-to-speech** uses the voices installed on the phone. If a language does not
  speak, install its voice in *Settings -> System -> Languages -> Text-to-speech*.
- **Speech recognition** uses Android's recogniser. Some languages (for example
  Bangla or Urdu) may need the language pack downloaded once in Google app
  settings. Recognition quality depends on the device.
- The release APK is signed with the debug key so it installs directly. For the Play
  Store create your own keystore.
- Progress is saved in `shared_preferences` on the phone only.

## References followed

Structure and ideas follow LibreLingo (skill tree), Freelingo and Nouv (CEFR
progression and tutor flow), Echo Loop (offline-first speaking pipeline),
Language-Learning-App (screen separation), PanLex BLI and Word Atlas (bilingual
word-list style) and the Fonetic approach to live pronunciation scoring. No code
was copied from these projects.
