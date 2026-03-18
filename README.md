# SoApp - Scan. Shop. Simplify. 🛒

**SoApp** is a next-generation retail ecosystem that bridges the gap between physical shopping and digital convenience. It empowers customers with a "Scan & Go" experience while providing store owners and administrators with powerful tools to manage operations, inventory, and support.

---

## 🚀 Key Features

### 📱 Customer App (Flutter)
- **Scan & Go**: Scan product barcodes/RFID tags to add them to your digital cart.
- **Seamless Checkout**: Pay via the app and walk out—no queues.
- **Smart Cart**: Real-time total calculation and budget management.
- **Support System**: Integrated ticketing system for help and inquiries.
- **Order History**: Digital receipts and past order tracking.
- **Premium UI**: Glassmorphism design with dark mode aesthetics.

### 💻 Admin Dashboard (Next.js)
- **Single Super-Admin**: Centralized control over the entire platform.
- **Operational Efficiency**: Manage Stores, Products, Orders, and Users from one place.
- **Support Command Center**: Linear-style issue tracking system to resolve customer tickets.
- **System Health**: Real-time monitoring of system status and critical metrics.
- **RFID Management**: Tools to provision and manage RFID tags for products.
- **Analytics**: Comprehensive revenue and usage insights.

### 🏪 Store Owner Portal (Next.js)
- **Store Management**: Update store details, hours, and policies.
- **Inventory Control**: Add/Edit products and manage stock levels.
- **Order Processing**: View live orders and fulfillment status.

---

## 📁 Project Structure

```
SoApp/
├── customer_app/      # 📱 Flutter Mobile App (iOS/Android)
│   ├── lib/
│   │   ├── features/  # Feature-based architecture (Auth, Shop, Support)
│   │   ├── services/  # API & Storage services
│   │   ├── widgets/   # Reusable UI components
│   │   └── utils/     # Themes, Constants
│   └── pubspec.yaml
│
├── dashboard/         # 💻 Admin & Store Web Dashboard (Next.js 14)
│   ├── app/
│   │   ├── admin/     # Super-Admin routes (Operations, System)
│   │   ├── store/     # Store Owner routes
│   │   └── (public)/  # Auth screens (Login)
│   ├── components/    # Shadcn UI + Custom components
│   └── lib/           # Utils & API clients
│
├── backend/           # ⚙️ FastAPI + Supabase (PostgreSQL)
│   ├── app/
│   │   ├── api/v1/    # REST API Endpoints (Customer, Admin, Store)
│   │   ├── core/      # Security (JWT), Config
│   │   ├── models/    # SQLAlchemy ORM Models
│   │   └── schemas/   # Pydantic Data Schemas
│   ├── seeds/         # Data seeding scripts
│   └── requirements.txt
│
└── README.md          # Project Documentation
```

---

## 🛠️ Tech Stack

| Component | Technology |
|-----------|------------|
| **Mobile App** | Flutter 3.x, Dart |
| **Web Dashboard** | Next.js 14 (App Router), TypeScript, Tailwind CSS, Shadcn UI |
| **Backend API** | FastAPI (Python), Uvicorn |
| **Database** | PostgreSQL (Supabase), SQLAlchemy (Async) |
| **Authentication** | JWT (JSON Web Tokens), Role-Based Access Control (RBAC) |
| **Infrastructure** | Docker (Optional), Vercel (Frontend), Railway/Render (Backend) |

---

## ⚡ Quick Start Guide

### 1. Backend Setup (FastAPI)

```bash
cd backend

# Create & activate virtual environment
python3 -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Configure Environment
cp .env.example .env
# Edit .env with your Database URL and Secret Keys

# Seed Super Admin (Important!)
python3 seed_admin.py
# Default Creds: admin@soapp.com / SoApp@Admin2025!

# Run Server
python3 -m uvicorn app.main:app --reload --port 8000
```

### 2. Admin/Store Dashboard Setup (Next.js)

```bash
cd dashboard

# Install dependencies
npm install

# Run Development Server
npm run dev
# Access at http://localhost:3000
```

### 3. Customer App Setup (Flutter)

```bash
cd customer_app

# Get dependencies
flutter pub get

# Run App
flutter run
# Select your device simulator (iOS/Android)
```

---

## 🏷️ How RFID Works in SoApp

SoApp uses RFID/NFC technology to enable a "Scan & Go" checkout experience. Here is the operational flow for both store owners and customers:

### 🏪 Store Owner: Setup Flow
*(Note: At this stage, SoApp focuses on non-FMCG inventory like apparel, electronics, and specialty goods, rather than fast-moving consumer groceries).*

1. **Add Product**: The Store Owner logs into the dashboard (`/store/products`) and clicks "Add Product". They fill out the item's details (Name, Description, Price, Stock), upload high-quality images, and assign it a unique tracking SKU (e.g., `DENIM-JKT-L`).
2. **Receive Tags**: The owner receives a batch of official SoApp NFC tags for their inventory.
3. **Scan & Register**: The owner goes to the RFID Registration panel (`/store/rfid`), uses their phone to scan a new NFC tag to read its hardcoded Tag UID (e.g., `04:A2:3B:7C:D1:EE`), and submits this UID to link it strictly to the `DENIM-JKT-L` SKU.
4. **Physical Placement**: The activated NFC sticker is physically attached to the jacket's price tag or inner label in the store.

### 🛒 Customer: Shopping Flow
1. **Tap to Add**: A customer walks up to the denim jacket and taps their phone against the NFC sticker. The SoApp mobile app reads the Tag UID and sends it to the backend.
2. **Cart Auto-fill**: The backend looks up the UID, finds the matching `DENIM-JKT-L` SKU, pulls the images, price, and description you wrote earlier, and instantly drops that item into the customer's digital cart.
3. **Checkout**: Once the customer completes their digital payment, the linked tag's status permanently updates from `active` to `sold`, disabling it from being scanned by other customers.


## � Troubleshooting

### Dashboard: Turbopack Cache Crash
If `npm run dev` crashes with a `TurbopackInternalError` (panic/range index error), clear the corrupted cache:

```bash
rm -rf dashboard/.next
npm run dev
```

---

## �🔐 Accounts & Roles

| Role | Username (Default) | Password | Permissions |
|------|--------------------|----------|-------------|
| **Super Admin** | `admin@soapp.com` | `adminpassword123` | Full System Access |
| **Store Owner** | `store@test.com` | `password123` | Store Management |
| **Customer** | (Register via App) | (User Defined) | Shopping, Support |

---

## 🧪 Testing Support System

1. **Customer**: Log in to the mobile app, go to **Profile > Help & Support**, and create a ticket.
2. **Admin**: Log in to the Web Dashboard (`/app/admin`), go to **Operations > Support**, and view/reply to the ticket.

---

## 👩‍💻 Contributors

- **Shaili Nishad** - Lead Developer

---

*Built for the future of retail.* 🚀
