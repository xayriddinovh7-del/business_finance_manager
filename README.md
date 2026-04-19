# FinanceIQ — Business Finance Manager

> A real-time financial dashboard for small and medium businesses in Uzbekistan. Logs transactions via Telegram (voice + text), visualizes them on a web dashboard.

---

## Product Brief

**Who is this for?** Small and medium businesses in Uzbekistan whose finance teams currently track cash flow through WhatsApp, paper notebooks, or scattered Excel files.

**What problem does it solve?** It gives the business owner and finance team a single place to log transactions (via a natural-language Telegram bot — voice or text) and immediately see where money is coming from and going through a professional web dashboard.

**What would v2 look like?** Multi-user roles (owner / accountant / viewer), bank account integration via Open Banking APIs in Uzbekistan, automatic transaction categorization using ML, multi-currency support (UZS/USD/EUR), and a mobile-native companion app.

**One extra feature:** Budget Goals — set monthly spending targets per category and get real-time visual alerts when approaching or exceeding them. This gives the business owner proactive control, not just reactive reporting.

**If I had 3 more days:** I would add Telegram bot webhook integration (FastAPI backend), voice transcription via OpenAI Whisper, multi-user authentication with role-based access, automated monthly email reports with PDF export, and a smart cash flow forecasting widget based on historical averages.

---

## Tech Stack

| Layer         | Technology                                      |
|---------------|-------------------------------------------------|
| Frontend      | Flutter Web (Dart)                              |
| State Mgmt    | Riverpod 2.x (with AsyncNotifier)              |
| Navigation    | go_router 14.x (deep linking, ShellRoute)      |
| Database      | Supabase (PostgreSQL + RLS + Realtime)         |
| Charts        | fl_chart 0.68                                   |
| Typography    | Google Fonts (Inter)                            |
| API Client    | dio 5.x + Supabase client                      |

---

## Project Architecture (Feature-First Clean Architecture)

```
lib/
├── main.dart
├── core/
│   ├── constants/         # AppConstants (breakpoints, durations)
│   ├── providers/         # Global Riverpod providers (repos)
│   ├── routing/           # app_router.dart (go_router config)
│   ├── services/          # SupabaseService singleton
│   ├── theme/             # AppColors, AppTheme, ThemeExtensions
│   ├── utils/             # CurrencyFormatter, DateFormatter
│   └── widgets/           # DashboardLayout, Sidebar, TopBar, EmptyState
└── features/
    ├── overview/
    │   ├── presentation/  # OverviewPage, MetricCard, QuickAddForm
    │   ├── domain/        # FinancialSummary entity, DateRange
    │   └── application/   # financialSummaryProvider, selectedPeriodProvider
    ├── transactions/
    │   ├── presentation/  # TransactionsPage (list, filters, edit/delete)
    │   ├── domain/        # Transaction entity, TransactionSource enum
    │   ├── application/   # TransactionsNotifier, transactionsFilterProvider
    │   └── data/          # TransactionModel, TransactionsRepository
    ├── analytics/
    │   └── presentation/  # AnalyticsPage (line chart, pie charts)
    └── categories/
        ├── presentation/  # CategoriesPage (CRUD, color picker)
        ├── domain/        # Category entity, TransactionType enum
        ├── application/   # CategoriesNotifier
        └── data/          # CategoryModel, CategoriesRepository
```

---

## Setup Instructions

### Prerequisites
- Flutter SDK >= 3.19 ([install guide](https://flutter.dev/docs/get-started/install))
- Chrome browser (for web)
- Git

### 1. Clone the repository

```bash
git clone <your-repo-url>
cd business_finance_manager
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Environment

The Supabase credentials are already embedded in `lib/main.dart` for demo purposes:
- **URL:** `https://blcfkkuqxtjwtzgcyohy.supabase.co`
- **Anon Key:** (embedded in main.dart)

> For production, move these to `.env` file and use `--dart-define`.

### 4. Run the web dashboard

```bash
flutter run -d chrome
```

Or build a production bundle:

```bash
flutter build web --release
```

Serve the `build/web/` folder with any static hosting (Vercel, Netlify, Firebase Hosting).

### 5. (Optional) Run code generation

If you modify data models or add new Riverpod notifiers:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Database Schema

Managed via Supabase migrations. Tables:

| Table | Purpose |
|-------|---------|
| `categories` | Income & expense categories (system defaults + user-created) |
| `transactions` | Every financial transaction (supports both bot and dashboard sources) |
| `budget_goals` | Monthly spending targets per category |

Row Level Security (RLS) is enabled on all tables. For this single-tenant demo, both `anon` and `authenticated` roles have access. In production, restrict to `authenticated` with per-user isolation.

---

## Pages

| Route | Page | Features |
|-------|------|---------|
| `/overview` | Overview | 4 metric cards, period comparison %, quick-add form, recent activity feed, health score badge, onboarding banner |
| `/transactions` | Transactions | Full list, type/category/date filters, hover-reveal edit + delete with confirmation dialog |
| `/analytics` | Analytics | Monthly cashflow line chart, income/expense pie charts with % breakdown, savings rate progress bar, month navigator |
| `/categories` | Categories | Split income/expense panels, color-coded items, add dialog with color picker, delete with guard |

---

## Design Decisions

- **Dark theme only** — B2B SaaS tools for finance benefit from dark UI (reduces eye strain during long sessions, makes data pop).
- **Slate color palette** — Professional, trustworthy, not a generic blue-purple SaaS template.
- **Emerald green accent** — Positive connotation for income/growth.
- **Collapsible sidebar** — Maximizes content area on smaller screens without losing navigation.
- **Uzbek UI language** — All labels, categories, and error messages are in Uzbek to match the target user.
- **Default categories** — Pre-seeded with categories relevant to a small Uzbek business (logistics, rent, salaries, sales, services).

---

## Telegram Bot

> Bot username: `@FinanceIQ_bot` (to be deployed)

The bot (Python + aiogram + OpenAI Whisper) handles:
- Voice messages → transcription → intent extraction
- Text commands: "50000 so'm kirim savdo", "Bu oy xarajatlar necha?"
- Confirms every logged transaction in readable format
- Asks follow-up for ambiguous input
- Writes directly to the same Supabase database — dashboard updates in real-time

---

## License

MIT
