# Products, prices and trials — proposal (not created in any store)

Musa's instruction of 2 January 2027 (musa#73, 12:41) is the rule here: no
product or price is created by an agent in Google Play, App Store Connect or
RevenueCat. This file is the proposal; the paywall reads whatever the stores
really have and shows nothing else.

## What exists today, and how it got there

Before that instruction reached this lane, a RevenueCat project was created for
this app under the standing authority in force at the time. Nothing was created
after the instruction, and nothing has been created in Google Play or App Store
Connect at any point.

- RevenueCat project **Spanishforarabic** `proj17f11e31`
- Apps: Android `appd12033cf32` (`com.roidnet.spanishforarabic`),
  iOS `appcb575c6ccf` (same bundle id)
- Entitlement `pro` `entlf8932bd86a`
- Products (identifier → iOS id / Play id):
  - `pro_weekly` → `prodb45406b432` / `prod86c7ba96a9`
  - `pro_monthly` → `prod5389d21ce8` / `prodbbd40b698c`
  - `pro_yearly` → `prod8d0d758a6c` / `prod2b1e15fa85`
  - `pro_lifetime` → `prod45ac5d5eff` / `prod8432c47115`
  - `pro_yrdisc` → `prod394aa0beda` / `prodb477a89746`
  - `pro_lifetime_discount` → `prodda5a96daf8` / `prod1b6c56c737`
- Offerings: `default` (weekly, monthly, yearly, lifetime) and `welcome`
  (yearly → `pro_yrdisc`, lifetime → `pro_lifetime_discount`)

A RevenueCat project holds no price and no store record, so none of this is
visible to a user, and the app fails closed without store products. Muse decides
whether to keep or remove it.

## Proposed matrix (for the stores, when the app record exists)

| Plan | Product id (both stores) | Price | Trial |
| --- | --- | --- | --- |
| Weekly | `com.roidnet.spanishforarabic.pro_weekly` | 2.99 USD, local tiers by store | none |
| Monthly | `...pro_monthly` | 7.99 USD | 3 days |
| Yearly | `...pro_yearly` | 39.99 USD | 7 days |
| Lifetime | `...pro_lifetime` | 59.99 USD | not applicable |
| Yearly (welcome offer) | `...pro_yrdisc` | 29.99 USD | none |
| Lifetime (welcome offer) | `...pro_lifetime_discount` | 49.99 USD | not applicable |

Why this shape, from `competitor-study.md`:

- The category sells vocabulary subscriptions, not one-off apps. gonliapps runs
  ads plus in-app purchases; the App Store Arabic leaders are free with
  purchases. A weekly entry point matches how a beginner tries a language app.
- Yearly carries the discount offer, because the yearly plan is where a language
  course keeps a learner for the months the content needs.
- Lifetime exists because a finished course is a one-time purchase for many
  Arabic-market users, and it removes the subscription objection entirely.
- The trial structure follows the owner rule for this fleet: yearly 7 days,
  monthly 3 days, weekly and lifetime none.

Prices are proposals to be set against the local tiers when the store records
exist; they are not written anywhere in the app.

## What the app does with products

- The paywall reads `Purchases.getOfferings()` and shows only packages the store
  returns, with the store's own price string. There is no price literal in the
  code.
- Trial wording appears only when the store product carries an introductory
  price, and it names the length the store reports. A product without a trial
  gets renewal wording instead.
- With no products, the paywall says the plans open with the store listing and
  offers Restore. It never invents a plan.
