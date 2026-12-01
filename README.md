# CheckIn

CheckIn is an iOS app for anonymous classroom feedback. Students can share feedback and rate how a class is going without being identified, and professors see the results.

## Features

**Professors**
- Create courses with a join code
- Start check-ins and see anonymous ratings
- Reply to feedback, update its status, or delete it

**Students**
- Join a course with a join code
- Submit anonymous feedback by category
- Upvote feedback and answer check-ins (1–5 rating)

## How to Run

1. Open `CheckIn.xcodeproj` in Xcode 26.
2. Select an iOS Simulator.
3. Build and run (⌘R).

The app connects to a live Firebase project; no extra setup is needed.

## Security Rules

`firestore.rules` contains the Firestore security rules. It is the same file deployed to the live database, included here for review.
