# Wordiva

## 1. Name of the App
**Wordiva** – English Vocabulary and Communication Learning App

## 2. Description
Wordiva is a Flutter-based English learning application designed to improve vocabulary, pronunciation, and communication skills. The app helps users search real English word meanings, learn useful words by topic, practice daily communication, and build confidence through quizzes and interactive learning.

## 3. End Users
- Students
- Beginners learning English
- Job seekers
- Interview candidates
- Working professionals

## 4. Outcome
By using Wordiva, users can:
- Improve their English vocabulary
- Learn new words with meanings, pronunciation, and examples
- Develop practical English communication skills
- Build confidence through quizzes and regular practice
- Save favourite words and review learning progress

## 5. Technical Flow

```text
+-------------------+
|  Login / Signup   |
+---------+---------+
          |
          v
+-------------------+
|   Home Dashboard  |
+---------+---------+
          |
          v
+-------------------+
| Dictionary API    |
| Search            |
+---------+---------+
          |
          v
+-------------------+
| Display Word      |
| Details           |
+---------+---------+
          |
          +---------------------------+---------------------------+
          |                           |                           |
          v                           v                           v
+-------------------+       +-------------------+       +-------------------+
| Vocabulary        |       | Quiz              |       | Communication     |
| Learning          |       | Practice          |       | Practice          |
+---------+---------+       +---------+---------+       +---------+---------+
          |                           |                           |
          +-------------+-------------+-------------+-------------+
                        |
                        v
              +-------------------+
              | Favourites        |
              +---------+---------+
                        |
                        v
              +-------------------+
              | Local Storage     |
              +-------------------+
```

**Flow Summary:**  
Login/Signup → Home Dashboard → Dictionary API Search → Display Word Details → Vocabulary Learning → Quiz → Communication Practice → Favourites → Local Storage.

## Technologies Used
- **Flutter** – Cross-platform app development framework
- **Dart** – Programming language
- **Material 3** – Modern UI design system
- **Dictionary API** – Real-time word meanings, phonetics, examples, synonyms, and antonyms
- **Firebase Authentication** – For cloud authentication when configured (the app also supports secure local authentication setup)
- **Local Storage (Hive/SQLite/SharedPreferences)** – For saving favourites, recent searches, cached word data, and user session/preferences

## Key Features
- Secure Login, Signup, Forgot Password, and Logout flow
- Real-time English dictionary search
- Word details: meaning, phonetics, pronunciation, part of speech, examples, synonyms, and antonyms
- Daily Word section
- Topic-based vocabulary learning
- Vocabulary quiz and practice activities
- English communication practice
- Favourites and recent search history
- Light/Dark mode support
- Offline access for saved and cached vocabulary data

## Run the Application
```bash
cd "test application/Source-Code"
flutter pub get
flutter run
```

## Repository
Student repository - Deepasri V - 2526J0827
