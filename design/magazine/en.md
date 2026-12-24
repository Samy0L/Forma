# Forma: store listing texts (English)

For Google Play (store listing) and App Store Connect (the "English (U.S.)" / "English (U.K.)"
localization). Limits are the stores' own, in characters; `test/store_texts_test.dart` checks the lengths
and the banned words (medical promises, "guaranteed results").

Each field is the `text` block under its heading. Copy it exactly, without quotes.

## Name

### App name: App Store and Google Play (max 30)

```text
Forma: Gym Workout Planner
```

### Subtitle: App Store (max 30)

```text
Simple plans for beginners
```

### Short description: Google Play (max 80)

```text
A gym plan built from the machines you have. Every set, step by step.
```

### Promotional text: App Store (max 170)

```text
Know exactly what to do at the gym: a plan for the days you choose, a starting weight worked out for you and every set explained step by step.
```

### Keywords: App Store (max 100)

Comma-separated, no spaces. The app name isn't repeated here: the App Store searches it anyway.

```text
gym,workout,beginner,strength,training,dumbbell,weights,exercise,routine,fitness,machines,muscle
```

## Description

### Full description: App Store and Google Play (max 4000)

If recognizing machines from a photo isn't switched on at launch (LANSARE.md §4b), the second paragraph
becomes: "Answer a few questions, pick the machines you have at your gym or at home, and Forma…".

```text
Forma is for anyone who walks into a gym and doesn't know where to start.

Answer a few questions, take photos of the machines you have at your gym or at home (or pick them from a list), and Forma builds a weekly plan around the days you choose. At the gym, the app takes you through every exercise: what weight to use, how many reps to do and how long to rest.

WHAT YOU GET
• A plan for your days, from one to seven a week, with a warm-up and a cool-down
• A starting weight based on what you lift now. Not sure yet? Your first workout includes a test set
• Guided workouts: the current set, the weight, the reps and a rest timer
• Simple progression: when you hit all your reps in two workouts in a row, Forma suggests the next weight
• Every exercise explained in brief: the movement, the muscles it works and the most common mistake
• Swaps that use your equipment, for when a machine is taken or an exercise doesn't suit you
• Progress: your workout calendar and personal records
• Progress photos, if you want them: encrypted, kept only on your phone and opened with Face ID or your fingerprint
• Your workouts in your phone's calendar, if you turn on syncing

COMMUNITY
A group with people from your town, found by your approximate area, never your exact location. You can post messages, share a finished workout and report or block anyone. Groups are moderated and are for people aged 16 and over.

PRIVACY
You can use Forma without an account: your plan and history stay on your phone. With an account, you can pick them up again on a new phone. Anonymous statistics and crash reports are only switched on if you agree. You can delete your account at any time, in the app.

Forma isn't a medical service and doesn't replace advice from a doctor or a coach. If you have an injury or a health condition, check with a doctor before you start.
```

### What's new in version 1.0 (max 500)

```text
The first version of Forma: a plan for your days, guided workouts, progress tracking and a group for your town.
```

## Notes for the reviewer

Apple: App Store Connect › App Review Information › Notes. Google: Play Console › App content › App access.

### Reviewer notes (max 4000)

```text
TEST ACCOUNT
The email and password are in the "Sign-in information" fields. On the first screen, tap "I already have an account". The account is confirmed, has a saved plan and is already a member of the test group "Forma Review", which has a few messages.
The app also works without an account: "Start · takes 2 minutes", then "Continue without an account".

WHAT THE APP DOES
A gym plan for beginners: a short questionnaire (goal, level, injuries), the equipment available, a starting weight and the training days. Then guided workouts, set by set. The camera is used only to recognize gym machines and for progress photos, which are optional. Machines can also be added by hand.

COMMUNITY (user-generated content)
The "Community" tab: one group per town, found by approximate area (only the town code leaves the phone) or by a town picked by hand. Users are asked for their year of birth before joining; groups are for people aged 16 and over.
Moderation:
• Word filter, on the server: a message containing a listed word is hidden until it's reviewed.
• Reporting: long-press a message › "Report message" › choose a reason. The message disappears straight away for the person who reported it; after 3 reports it's hidden for everyone.
• Blocking: long-press › "Block {name}", with a confirmation. The blocked person's messages disappear and the moderators are notified. To unblock: group details › "Blocked people".
• Local moderators and administrators review reports within 24 hours. They can hide messages and suspend authors from the Community, temporarily or permanently.
• The Terms prohibit offensive content ("Prohibited content and consequences"). Contact details are in Profile › "Help and contact".

ACCOUNT DELETION
In the app: Profile › Account › "Delete account". On the web: the page given in the Play Console "Account deletion" field.

HEALTH DATA
The plan and workout history are saved to the account only with the health data consent, which is asked for separately. Without it, they stay on the phone.
```
