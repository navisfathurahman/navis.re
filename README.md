# RENAVIS

> Build your future, one decision at a time.

A private, single-user Personal Career Operating System: opportunities, skills, knowledge and long-term strategy, connected.

## Run it

```bash
npm install
npm run dev        # http://localhost:3000
npm run build && npm start   # production
```

No credentials are needed. Data is stored in your browser (`localStorage`, keys prefixed `renavis:v1:`; data from the earlier FIELDNOTES prefix is copied over once).
Use **Export / Import** in the profile menu (top right) to back up or move your data.

## Status

| Stage | Scope | State |
|---|---|---|
| 1 | Setup, design system, navigation, adaptive Home, mode persistence, quick capture, CV-based Skill Lab seed | **Done** |
| 1b | RENAVIS rebrand, blue theme, top tab bar, **job database with fit ranking** (role / salary / prestige, all editable) | **Done** |
| 1c | **Skill Lab** (you enter hard skills, soft skills and knowledge; nothing pre-filled), **Finance** savings-target table |   **Done** |
| 1d | **Skill journey** (per-skill diary calendar with "/" lists and file attachments), Skill Lab dashboard, add jobs by link, openings found, local-NGO and alternative-economics sources, quote of the day with photo slot, colour themes | **Done** |
| 3 | Skill Lab alignment, alignment algorithm, opportunity ↔ skill match | Planned |
| 4 | Knowledge Library, Finance & Venture, My Profile | **Done** |
| 5 | Cross-module links, responsive polish, CRUD/persistence test pass, Supabase adapter + auth | Planned |

## Architecture

```
src/
  app/                 routes (Home + 6 module pages)
  components/
    ui/                design-system primitives (button, form controls, dialog, popover/switch, card/badge)
    layout/            app shell, sidebar, mobile drawer, backup controls
    home/              home sections + mode control
    capture/           quick-capture dialog + 4 forms (React Hook Form + Zod)
  hooks/use-home-mode  mode / auto-switch rules
  lib/
    domain/            constants, Zod schemas, selectors, seed skills, date helpers
    data/              StorageAdapter interface, localStorage adapter, DataProvider (CRUD + validation)
supabase/migrations/   0001_core.sql — relational schema, FKs, indexes, RLS, updated_at triggers
                       0002_job_fit.sql — pay, prestige, role-family columns
```

**Data flow:** UI → `useData()` (validates with Zod, optimistic state) → `StorageAdapter`. Swapping local storage for Supabase means adding one adapter; the UI does not change.

**Supabase:** the schema in `supabase/migrations/0001_core.sql` is syntax-checked but has not been run against a live project. The Supabase adapter and auth are planned for Stage 5; until then the app always uses the local adapter.

## Home

- Top of Home: **Top 3 opportunities**, the three open jobs with the best fit score under your own priorities (set in Fit preferences).
- Then reminders, quick add (job, skill, resource), a **This week** ribbon with deadlines and follow-ups, the application pipeline, upcoming deadlines, recent jobs, follow-ups, skills in progress and recent library items.
- Tasks are no longer part of the app. Old task data is kept in browser storage and backups but is not shown.

## Stage 4: Library, Finance & Venture, My Profile

Everything here is typed in by you. Nothing is pre-filled and nothing is estimated except sums of your own numbers.

- **Library:** search (every word must match title, author, topic, shelf, tags, summary or notes), filters for type, reading status, shelf and topic, resources grouped by *shelf* (collection), and per resource: a summary and notes in your own words, tags, status, and links to the skills and jobs it helps. Links are stored on the resource (`skillIds`, `opportunityIds`).
- **Finance & Venture** (three tabs):
  - *Savings & emergency fund:* the savings table, plus an emergency fund block. Target = your monthly expenses x the months you choose (3 to 24). The fund is the one savings row marked "emergency"; the block shows how many months it covers.
  - *Income & expenses:* recurring lines per month or per year (yearly amounts count as one twelfth a month), left over each month, share kept, expenses by category.
  - *Ventures:* idea, stage, capital needed (items and amounts), partners, a target date, notes, and savings linked to the venture. The gap = capital needed minus what the linked savings hold. Deleting a venture keeps its savings.
- **My Profile** (five tabs): career vision and career phase (moved here from the Home control), age-banded roadmap (needs your date of birth only to mark the band you are in; overlapping bands are allowed, the later start counts), milestones with dates and overdue marking, professional profile (name, headline, about, links, copy as text), and the existing Stories.
- Logic lives in `src/lib/domain/finance.ts`, `roadmap.ts`, `library.ts` and is covered by `npm run check:engine`.
- Database: run `supabase/migrations/0009_stage4.sql` after 0001 to 0008 (new tables `cashflows`, `ventures`, `roadmap`, `milestones`; new columns on resources, savings and user_settings).

## Skill Lab, Finance

- **Skill Lab:** starts empty. You add each skill yourself under *Hard skills*, *Soft skills* or *Knowledge*, and optionally set where you are with it (have / strengthening / want to learn) and your own level. The earlier CV-based starter list was removed (once, automatically).
- **Skill journey:** every skill has a journey calendar. One entry per day: free writing with a "/" menu (text, heading, bulleted, numbered, to-do and toggle lists; markdown shortcuts `- `, `1. `, `[] `, `> `, `# ` also work), minutes spent, and attached files (10 MB each). Entries save by themselves. Deleting a skill deletes its entries and files.
- **Skill Lab dashboard:** what you did today, this week, streak, last 14 days, balance across hard / soft / knowledge over 30 days, and skills with no entry for 14 days.
- **Quotes:** six built-in personal-growth quotes (Dweck, Clear, Frankl, Duckworth, Brown, Ki Hajar Dewantara), each under 15 words and with its source (see `src/lib/domain/quotes.ts`); add your own. The photo is whatever you upload for that person. Nothing is downloaded from the web.
- **Files and photos live in the browser (IndexedDB), not in the JSON backup.** Back them up by hand. Moving them to Supabase Storage is a later step.
- **Colours:** Carnival (default; Sunshine, Cream, Crisp Carrot, Forest Green, Tomato Burst, Kiwi), Ultraviolet, Lagoon, Raspberry, Classic blue, from the profile menu. Five accent tones (`--t1…--t5`) are spread over pages, cards and nav; each theme defines its own five.
- **Deleting and backups** use in-page dialogs, because hosted pages block the browser's own confirm box and file downloads. Backup is copy/paste text, with a file download as an extra.
- **Savings:** a table of savings goals (what, target, saved, remaining, progress, target date). Cells edit in place; amounts accept `5000000`, `5.000.000`, `5jt`, `500rb`.

## Job fit (role, salary, prestige)

Add a job from **Add Job** (Home or Opportunities). You can paste a posting and press *Read posting*: this is plain pattern matching, not AI, so check every field it fills in.

- **Score** = role × w₁ + salary × w₂ + prestige × w₃ + experience × w₄, with the weights normalised.
- **Experience (new priority: under 3 years):** each job can store the minimum years the posting asks for (`minYears`; the paste reader picks up phrases like “minimum 3 years”). A job asking for up to your limit (default 2) scores 100, then 60 / 35 / 15 / 0 for each extra year. Unstated years get a neutral score and are marked. Filter and sort by it on Opportunities; the limit and weight are on /preferences.
- **Role:** the title is matched to a role family by keyword; each family has a priority you set. Best match wins.
- **Salary:** monthly IDR against your floor / target / stretch. Other currencies use your rates. Unstated pay gets a neutral score and is marked as such.
- **Prestige:** tier 1–5 from the organisation list, or set on the job. Unlisted organisations get your default tier.
- Grants, scholarships, conferences and programs are stored but not scored.
- Everything above is edited at **/preferences**. The shipped values are starting guesses, not facts.

`npm run check:engine` runs assertions on the scoring, the posting parser, the quick-add parser and the date helpers.

The *Openings found for you* list is hand-checked: each entry was read from its posting, with the deadline and (when stated) the years asked. Entries titled Junior or stating ≤ the limit sort first. Postings change daily, so confirm on the page.

Migrations: `0005_tasks_experience.sql` adds `estimate_min`, `subtasks`, goal `steps` and `min_years` (not run; Supabase is not connected).

RENAVIS does not scrape job sites. Open a source from the Opportunities page, copy a posting, and paste it in; or bulk-import a JSON list.

## Pipeline, reminders and CV tracker

- **Opportunities → Pipeline**: jobs as columns (Saved → Offer). Drag a card, or use the select on the card (works on a phone). Moving to Applied, Interview or Assessment sets a follow-up date a week out unless one exists. Closed statuses sit in a strip under the board.
- **Reminders** (`src/lib/domain/reminders.ts`): jobs not yet applied to with a deadline in the next 3 days, and waiting jobs whose follow-up date is due. Shown on Home and Opportunities, with a count on the Opportunities tab. In-app only: no push, email or phone notifications.
- **CV & Portfolio** page: keep versions (CV, portfolio, cover letter), optional file (browser storage only, not in JSON backups), and link the version sent in each job. Counts per version come from linked jobs only.
- Migration `0006_cv_versions.sql` adds `cv_versions` and `opportunities.cv_version_id`.

## Week view, review, looks, CV generator, backup

- **Looks**: profile menu has Light/Dark (dark is for Carnival only). Profile page → *Page colours* picks one of the five colours per page (tab dot and bar above the title). Quote card has a topic filter; your own quotes can carry a topic.
- **CV & Portfolio → Content / Generate**: enter your real CV as entries (contact, summary, jobs, projects, education, skills). *Generate* picks and orders the entries and lines that match a job's title, skills and notes, never rewrites them, lists skills the job asks for that are nowhere in your CV, and can save the result as a version linked to the job. Download is a plain HTML page (open in Word, or print to PDF).
- **Backup**: the dialog can include uploaded files and photos. Home shows a reminder when data exists and there was no backup for 14 days. A hosted page cannot write files on its own, so a fully automatic backup is not possible; this is the closest version.
- Migrations: `0006_cv_versions.sql` (also quote topic), `0007_cv_entries.sql`.

## Gallery goals, special moments, skill icons, scholarships, stories

- **Tasks → Special moments**: a project for one occasion (for example "Project V Kuadrat" for the year you turn 25): name, the moment, a date with a day countdown, what done looks like, an emoji and steps. Shown as a gallery.
- **Skill Lab icons**: each skill can have an emoji (about 350, searchable, in groups) or your own picture (shrunk to 240px, stored in the browser like other files, carried by backups).
- **Scholarships tab**: LPDP, Chevening, Australia Awards, Fulbright, DAAD, Erasmus Mundus, Manaaki. Every date was read from a real page on the date shown, with its basis (provider, reported, or last year's pattern). Nothing is guessed as a date. *Track it* adds the scholarship to Opportunities with its real closing date while one is open. Data lives in `src/lib/domain/scholarships.ts`; refresh it by hand and change `SCHOLARSHIPS_CHECKED`.
- **Profile → Stories**: success stories of people who resemble you (ENTP + 7w8 first, then Minang, ADHD, ENTP, 7w8 and fictional characters), in our own words with source links, plus one "story of the day". ENTP and 7w8 are community guesses and are labelled so; ADHD is shown only for people who said it about themselves. Data lives in `src/lib/domain/stories.ts`.
- **Job sources / leads**: BLESS added (Creative Coordinator lead needs at least 3 years, no closing date on the page).
- Migration: `0008_specials_skill_icons.sql` (specials table, skill icon and image). Not run against Supabase yet.


## Visual design (editorial remake, Dec 2026)

The interface was remade as a warm personal journal. The full reasoning is in `DESIGN.md`.

- Paper, not panels: sections are a heavy rule with a short tab in the page colour, a serif title and rows separated by hairlines. Boxes remain only for inputs, dialogs, kanban columns and the one featured job on Home.
- Each page has one accent colour (set once on the shell, changeable under Profile, Page colours).
- Numbers sit in the text as large serif numerals instead of tiles.
- Muted text and control borders use derived tokens (`--ink-faint`, `--control`) so they pass WCAG AA in all five themes and in dark Carnival.
- Tab switches use `TabBar` (`src/components/ui/tab-bar.tsx`), an underlined text tab.


> Update 5 Dec 2026: the Tasks module was removed from the interface (see DESIGN.md). The older lines about Tasks in earlier stages describe what was once built.

> Update 5 Dec 2026 (stage 4): Library, Finance & Venture and My Profile are built; see the Stage 4 section.
