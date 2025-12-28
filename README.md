# SoApp - Scan. Shop. Simplify. 🛒

A premium mobile application with a stunning dark theme UI featuring glassmorphism effects, smooth animations, and modern design patterns.

## 📁 Project Structure

```
SoApp/
├── frontend/          # Flutter mobile app
│   ├── lib/
│   │   ├── main.dart
│   │   ├── screens/
│   │   ├── widgets/
│   │   └── utils/
│   ├── assets/
│   ├── ios/
│   ├── android/
│   └── pubspec.yaml
│
├── backend/           # FastAPI + Supabase
│   ├── app/
│   │   ├── api/       # API routes
│   │   ├── core/      # Config, security
│   │   ├── db/        # Database
│   │   ├── models/    # SQLAlchemy models
│   │   └── schemas/   # Pydantic schemas
│   ├── requirements.txt
│   └── README.md
│
└── README.md          # This file
```

## ✨ Features

- **Premium Dark Theme** - Gradient colors (purple → cyan/teal)
- **Glassmorphism Design** - Frosted glass cards with backdrop blur
- **Smooth Animations** - Staggered entrance animations, glow effects
- **NFC/RFID Support** - Scan and share digital profiles
- **Reusable Widgets** - Modular, customizable components

---

## 🚀 Frontend (Flutter App)

### Prerequisites
- Flutter SDK 3.10+
- Xcode (for iOS) / Android Studio (for Android)

### Quick Start

```bash
# Navigate to frontend
cd frontend

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Running Options

| Platform | Command |
|----------|---------|
| iOS Simulator | `flutter run -d "iPhone 17 Pro"` or Xcode Play button |
| Android | `flutter run -d android` |
| Chrome | `flutter run -d chrome` |
| macOS | `flutter run -d macos` |

> **Note**: For iOS, if you encounter CodeSign errors, open `ios/Runner.xcworkspace` in Xcode and run from there.

### Hot Reload
- Press `r` for hot reload
- Press `R` for full restart
- Press `q` to quit

---

## 🔧 Backend (FastAPI + Supabase)

### Prerequisites
- Python 3.10+
- Supabase account (free tier works!)

### Quick Start

```bash
# Navigate to backend
cd backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Copy and configure environment
cp .env.example .env
# Edit .env with your Supabase credentials

# Run the server
uvicorn app.main:app --reload --port 8000
```

### API Documentation
Once running, visit:
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

See [backend/README.md](backend/README.md) for detailed API documentation.

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|------------|
| **Frontend** | Flutter 3.38+, Dart 3.10+ |
| **UI** | Google Fonts, Material Design 3, Glassmorphism |
| **Backend** | FastAPI, Python 3.10+ |
| **Database** | Supabase (PostgreSQL) |
| **Auth** | JWT (JSON Web Tokens) |
| **ORM** | SQLAlchemy 2.0 (Async) |

## 👩‍💻 Author

**Shaili Nishad** - [@shaili2005-code](https://github.com/shaili2005-code)

---

*Built with ❤️ using Flutter & FastAPI*

