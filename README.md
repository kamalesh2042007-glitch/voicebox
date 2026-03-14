# 🎙️ VoiceBox — Anonymous College Complaint Management System

A full-stack web application for anonymous campus complaint management, built with React + Vite + Supabase.

---

## 📁 Project Structure

```
voicebox/
├── index.html                         # HTML entry point (Google Fonts included)
├── vite.config.js                     # Vite configuration
├── tailwind.config.js                 # Tailwind + custom design tokens
├── postcss.config.js                  # PostCSS (Tailwind + Autoprefixer)
├── package.json                       # Dependencies
├── .env.example                       # Environment variable template
├── supabase-schema.sql                # Full PostgreSQL schema + RLS policies
└── src/
    ├── main.jsx                       # React entry point
    ├── App.jsx                        # Router + route definitions
    ├── styles/
    │   └── index.css                  # Global CSS (Tailwind + custom components)
    ├── lib/
    │   ├── supabase.js                # Supabase client + all DB/storage helpers
    │   ├── constants.js               # Categories, priorities, statuses, locations
    │   └── utils.js                   # Date, export, analytics, clipboard helpers
    ├── hooks/
    │   ├── useAuth.jsx                # Auth context + useAuth hook
    │   └── useComplaints.js           # useComplaints + useComplaint hooks
    ├── components/
    │   ├── shared/
    │   │   ├── Navbar.jsx             # Public navigation bar
    │   │   ├── Footer.jsx             # Public footer
    │   │   ├── StatusBadge.jsx        # StatusBadge, PriorityBadge, CategoryBadge
    │   │   ├── Spinner.jsx            # Spinner, PageLoader, InlineLoader
    │   │   ├── ProtectedRoute.jsx     # Auth guard for admin routes
    │   │   ├── MediaUploader.jsx      # Drag-drop file upload with preview
    │   │   └── MediaGallery.jsx       # Image/video gallery with lightbox
    │   └── admin/
    │       ├── AdminLayout.jsx        # Admin page wrapper
    │       ├── AdminSidebar.jsx       # Admin left sidebar navigation
    │       ├── AdminHeader.jsx        # Admin top header bar
    │       └── StatsCard.jsx          # Dashboard statistics card
    └── pages/
        ├── public/
        │   ├── HomePage.jsx           # Landing page with hero + features
        │   ├── SubmitComplaintPage.jsx # 4-step complaint submission form
        │   ├── SuccessPage.jsx        # Post-submission success + ID display
        │   └── TrackComplaintPage.jsx # Complaint status tracker
        └── admin/
            ├── AdminLoginPage.jsx     # Admin authentication
            ├── AdminDashboard.jsx     # Overview + charts + recent complaints
            ├── AdminComplaintsPage.jsx # Full complaints table + filters
            ├── AdminComplaintDetail.jsx # Single complaint management
            ├── AdminDepartmentsPage.jsx # CRUD department management
            └── AdminAnalyticsPage.jsx  # Charts + KPIs + CSV export
```

---

## 🚀 Getting Started

### 1. Install dependencies
```bash
npm install
```

### 2. Set up Supabase
1. Create a project at [supabase.com](https://supabase.com)
2. In the SQL editor, run the contents of `supabase-schema.sql`
3. Create a Storage bucket named `complaint-media` (set to public)
4. Copy your project URL and anon key from **Settings → API**

### 3. Configure environment
```bash
cp .env.example .env
# Edit .env and add your Supabase credentials
```

### 4. Run the dev server
```bash
npm run dev
# App runs at http://localhost:3000
```

### 5. Build for production
```bash
npm run build
npm run preview
```

---

## 🗃️ Database Tables

| Table             | Purpose                                    |
|-------------------|--------------------------------------------|
| `complaints`      | All submitted complaints                   |
| `departments`     | College departments for complaint routing  |
| `complaint_notes` | Internal admin notes per complaint         |

---

## 🔐 Authentication

- **Students**: No account needed — fully anonymous
- **Admins**: Email/password via Supabase Auth
- Create admin users in Supabase Dashboard → Authentication → Users

---

## 🎨 Design System

| Token     | Value      | Usage                |
|-----------|------------|----------------------|
| Primary   | `#2563EB`  | Buttons, links, CTA  |
| Accent    | `#10B981`  | Success, resolved    |
| Warning   | `#F59E0B`  | Pending status       |
| Danger    | `#EF4444`  | Errors, high priority|
| Neutral   | `#64748B`  | Secondary text       |

**Fonts**: Syne (headings) · DM Sans (body) · JetBrains Mono (complaint IDs)

---

## 📦 Tech Stack

| Layer      | Technology                       |
|------------|----------------------------------|
| Frontend   | React 18, Vite 5                 |
| Styling    | Tailwind CSS 3                   |
| Backend    | Supabase (Auth + DB + Storage)   |
| Database   | PostgreSQL (via Supabase)        |
| Charts     | Recharts                         |
| Icons      | Lucide React                     |
| Routing    | React Router v6                  |
| Date utils | date-fns                         |

---

## 📄 Routes

### Public
| Path                     | Page                     |
|--------------------------|--------------------------|
| `/`                      | Home                     |
| `/submit`                | Submit Complaint         |
| `/success/:complaintId`  | Submission Success       |
| `/track`                 | Track Complaint Status   |

### Admin (requires auth)
| Path                       | Page                    |
|----------------------------|-------------------------|
| `/admin/login`             | Admin Login             |
| `/admin/dashboard`         | Dashboard               |
| `/admin/complaints`        | Complaints List         |
| `/admin/complaints/:id`    | Complaint Detail        |
| `/admin/departments`       | Departments CRUD        |
| `/admin/analytics`         | Analytics & Reports     |
