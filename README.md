# Spanish from Arabic (com.roidnet.spanishforarabic)

Spanish for Arabic speakers: sounds, words, phrases, dialogues, short lessons,
pronunciation notes and a daily review, explained in simple Modern Standard
Arabic. Offline, on-device only, Latin digits everywhere.

## What is in it

- **24 sound topics** — every Spanish letter or letter group with the nearest
  Arabic sound and four real words.
- **304 words** in 15 topics (greetings, numbers, family, food, home, city,
  time, verbs, adjectives, body, travel, work, clothes, nature, little words).
- **96 phrases** in 8 situations (introducing yourself, cafe, shop, the way,
  airport, doctor, work, politeness and emergencies).
- **8 dialogues**, line by line in Spanish, Arabic and English.
- **10 short lessons**, three steps each, then one check question.
- **30 check questions** on gender, articles, plurals, the present tense,
  questions, negation, `hay`/`tener`, adjectives and pronunciation.
- **Daily review** with a Leitner schedule (1, 3, 7, 21 days).

## Free part and Pro

Free opens 35% of every section, never more than 100 items. One rewarded ad
opens 10 more items, or one lesson. Pro opens everything and removes all ads.
Prices and trials come from the stores through RevenueCat; nothing is typed
into the app.

## Structure

```
lib/core/content/   the whole Spanish pack (sounds, words, phrases, dialogs, lessons, quiz)
lib/core/state/     progress: review boxes, daily counts, rewards, flags
lib/core/ads/       five formats: banner, interstitial, app-open, native, rewarded
lib/core/billing/   RevenueCat, entitlement "pro"
lib/features/       home, section, lesson, review, practice, stats, settings, paywall, onboarding
test/               content, free tier, name wrap, back guard, owner rules, label doubling, glyphs
```

## Checks

```
flutter analyze
flutter test
```

Release build and the emulator proof (Arabic and English) run in GitHub Actions:
`emulator-proof.yml` builds the release APK and proves it opens and stays up in
both languages; `ads-proof.yml` proves the five ad formats on Google's test
units.

## Content

Written from the author's own knowledge, not copied from a book or a course.
Arabic is original simple Fusha, not a translation of the English line.
