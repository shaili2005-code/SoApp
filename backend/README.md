# SoApp Backend - FastAPI + Supabase

High-performance backend API for SoApp's NFC/RFID-powered social platform.

## 🛠️ Tech Stack

| Technology | Purpose |
|------------|---------|
| **FastAPI** | Modern async Python web framework |
| **Supabase** | PostgreSQL database + Auth + Realtime |
| **SQLAlchemy 2.0** | Async ORM for database operations |
| **Pydantic v2** | Data validation & serialization |
| **JWT** | Stateless authentication |
| **Uvicorn** | ASGI server |

## 📁 Project Structure

```
backend/
├── app/
│   ├── api/
│   │   └── v1/
│   │       ├── endpoints/
│   │       │   ├── auth.py       # Register, login, logout
│   │       │   ├── users.py      # User management
│   │       │   ├── profiles.py   # Profile CRUD
│   │       │   ├── nfc_tags.py   # Tag registration
│   │       │   └── scan.py       # Core scan functionality
│   │       └── router.py
│   ├── core/
│   │   ├── config.py      # Settings & env vars
│   │   ├── security.py    # JWT & password hashing
│   │   └── supabase.py    # Supabase client
│   ├── db/
│   │   └── database.py    # SQLAlchemy setup
│   ├── models/
│   │   ├── user.py        # User model
│   │   ├── profile.py     # Profile (digital card)
│   │   ├── nfc_tag.py     # NFC/RFID tags
│   │   └── connection.py  # Scan connections
│   ├── schemas/           # Pydantic schemas
│   └── main.py           # FastAPI app entry
├── requirements.txt
├── .env.example
└── README.md
```

## 🚀 Quick Start

### 1. Set up Supabase

1. Go to [supabase.com](https://supabase.com) and create a new project
2. Note down your:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **Anon Key**: `eyJhbGci...` (public)
   - **Service Key**: `eyJhbGci...` (private, for admin)
   - **Database Password**: (from project creation)

### 2. Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Edit .env with your Supabase credentials
nano .env  # or open with any editor
```

### 3. Install Dependencies

```bash
# Create virtual environment (recommended)
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install packages
pip install -r requirements.txt
```

### 4. Run the Server

```bash
# Development mode with auto-reload
uvicorn app.main:app --reload --port 8000

# Production mode
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

### 5. Access the API

- **API Docs (Swagger)**: http://localhost:8000/docs
- **Alternative Docs (ReDoc)**: http://localhost:8000/redoc
- **Health Check**: http://localhost:8000/health

---

## 📡 API Endpoints

### Authentication
| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/api/v1/auth/register` | Create new account |
| `POST` | `/api/v1/auth/login` | Login, get JWT token |
| `POST` | `/api/v1/auth/logout` | Logout (client-side) |

### Users
| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/v1/users/me` | Get current user |
| `PATCH` | `/api/v1/users/me` | Update user info |
| `DELETE` | `/api/v1/users/me` | Deactivate account |

### Profiles (Digital Business Cards)
| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/v1/profiles/me` | Get my profile |
| `POST` | `/api/v1/profiles/` | Create profile |
| `PATCH` | `/api/v1/profiles/me` | Update profile |
| `GET` | `/api/v1/profiles/{id}` | View any profile |

### NFC Tags
| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/api/v1/tags/` | Register new tag |
| `GET` | `/api/v1/tags/` | List my tags |
| `GET` | `/api/v1/tags/{id}` | Get tag details |
| `PATCH` | `/api/v1/tags/{id}` | Update tag |
| `DELETE` | `/api/v1/tags/{id}` | Unregister tag |

### Scan (Core Functionality)
| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/api/v1/scan/` | Scan tag → get profile |
| `POST` | `/api/v1/scan/connect` | Scan & save connection |
| `GET` | `/api/v1/scan/connections` | Get my connections |

---

## 🔐 Authentication Flow

```
1. User registers → Gets JWT token
2. User saves token in app storage
3. All authenticated requests include header:
   Authorization: Bearer <token>
4. Token expires after 7 days (configurable)
```

---

## 📱 Flutter Integration

In your Flutter app, make API calls like:

```dart
// Example: Login
final response = await http.post(
  Uri.parse('$baseUrl/api/v1/auth/login'),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({
    'email': 'user@example.com',
    'password': 'password123',
  }),
);

// Example: Scan NFC tag
final response = await http.post(
  Uri.parse('$baseUrl/api/v1/scan/'),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({
    'tag_uid': nfcTagUid,  // From NFC scan
  }),
);
```

---

## 👩‍💻 Development

### Run Tests
```bash
pytest -v
```

### Database Migrations (if needed)
```bash
# Initialize alembic
alembic init alembic

# Create migration
alembic revision --autogenerate -m "description"

# Apply migration
alembic upgrade head
```

---

## 📝 License

Part of SoApp - Built with ❤️ by Shaili Nishad
