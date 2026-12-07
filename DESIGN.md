# RENAVIS design direction

Design Read: a private career journal for one person (the owner), in a warm editorial notebook style. Dial: ENERGY 2 / RHYTHM 3 / MOTION 1.
Direction chosen by the owner on 4 Dec 2026: "editorial warm, journal pribadi", fewer boxes, boxes only where they have a job.

## Decisions, one line each (R-31)
- **Paper, not panels.** Sections are separated by a heavy ink rule and hairlines between rows, because a journal is read down a page, not across tiles.
- **Boxes only for real objects:** inputs, dialogs, kanban columns (things you drag into), and the one featured item on a page. Everything else is a row, a column or a paragraph.
- **Serif for voice, sans for work.** Newsreader carries titles, numbers and the story text; Inter carries controls and dense lists. Reason: the app is part diary, part tool.
- **One accent per page.** The page's tone (page colours setting) shows only in: the short tab on each section rule, the eyebrow text, the nav underline, checkboxes and progress. No left stripes, no top bars on cards, no tinted tiles.
- **Numbers sit in the text.** Stats are large serif numerals on the page with a caption, never four equal tiles.
- **Compositions change per page (RHYTHM 3):** Home is a main column plus a narrow margin column; Tasks is the owner's sketch (wide left, narrow right); Scholarships are a ledger with the status in the margin; Stories are an index with one lead; Skill Lab is three columns split by vertical hairlines.
- **Contrast is measured.** Muted text is at least 4.5:1 on paper and on the sunken tone, input borders at least 3:1 (see tokens in globals.css).
- **Motion is minimal:** hover and focus states plus a short fade on first paint. Nothing loops. Reduced motion turns it off.
- **Icons carry meaning only** (priority dot, clock for time, steps, repeat). No decorative icons beside headings.


## Status after the remake
All pages follow this design. Measured contrast: body, muted text and tone ink at least 4.5:1, control borders at least 3:1, in light themes and dark Carnival. Click-through suites e2e3 to e2e9 pass (30, 41, 26, 46, 38, 48, 43 checks).

## Update: varied boxes, asymmetric rows (5 Dec 2026)
The all-open look read as unfinished, so boxes came back, each shape tied to what it holds:
- `open` (rule on top): dense lists. `paper`: a sheet you write on (hard offset shadow, no blur). `plate`: a place to start (tone-soft, one cut corner). `folder`: a record, with a tab carrying the title. `pinned`: a note you only read (tape, 1 degree tilt, never holds a form). `slot`: a place for one-off things (dashed).
- Pages use a 12-column grid cut differently per row (8/4, 5/7, 7/5, 4/8) with offsets, so nothing lines up in two even columns. Reading order in the DOM stays left to right, top to bottom.
- On tinted plates, status colours (rust, clay, ocean, ochre) are mixed toward ink to keep 4.5:1; checked in all 5 themes and dark Carnival.

## Update: Home gets visual, from real data only (5 Dec 2026)
- `This week` ribbon at the top of Home: 7 day cards, each a link to the planner. Marks: filled square = open task, hollow square = finished task, diamond = deadline, circle = follow-up. Today is raised and tinted. Empty days stay empty and a note says so.
- `Application pipeline` becomes a track of 7 stops. Stop size grows with the count (square root, so one job is still visible); a count of 0 is a hollow ring.
- `Upcoming deadlines` carries a 30-day line with a diamond per deadline. Overdue ones are rust.
- `Today` shows a ring of finished tasks; the ring is dashed when nothing is planned. `Skills in progress` shows 5 level dots (current filled, target outlined).
- Every empty state has a small hand-drawn sketch (ink line, tone wash). Sketches are art, not data, and are hidden on narrow screens.
- No invented numbers: every mark is computed from stored rows. Meaning is never carried by colour alone (shape plus text and aria-label).
- Text on the navy Best fit card is solid white, because translucent white failed 4.5:1 in Lagoon, Raspberry and Violet.

## Update: Tasks removed, Top 3 on top (5 Dec 2026)
- The owner no longer uses RENAVIS for tasks, so the Tasks tab and page, the Task mode of Home, the Add Task button, the Today and Ongoing projects sections and the "Make a task" button on reminders are gone. Old rows stay in browser storage and in backups (nothing is deleted), they are just not shown.
- Home now starts with "Top 3 opportunities": three banners, ranked by the fit engine from the owner's own priorities. Rank 1 is the navy banner with a cut corner, rank 2 a tinted plate pulled in from the right, rank 3 a white paper pushed in from the left. Fewer than three open jobs: real ones first, then dashed "This place is open" slots. No jobs: one invitation banner.
- The "This week" ribbon now shows only application deadlines and follow-ups and links to Opportunities.

## Update 5 Dec 2026: stage 4 pages

- Library: each shelf is a `folder` block (the unshelved ones an open block), alternating side margins so the page is not a single column. Rows are plain lists, the open row expands in place.
- Finance: tabs. Emergency fund is a `plate`, the savings table stays `paper`, income (`paper`) and expenses (`plate`) sit side by side with an offset. Ventures alternate `folder` and `paper`; adding a venture is a dashed `slot`.
- Profile: vision is `paper`, "Right now" a `plate` set lower. The roadmap draws one bar per age band on a shared age line (a plain gantt, so overlaps stay readable); the current band is solid navy and its card a plate.
- No chart library: bars are CSS widths from the user's own numbers. Empty states are plain sentences, never sample data.

