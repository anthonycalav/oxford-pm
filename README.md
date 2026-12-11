# Oxford PM

Project management software for Oxford Electrical Group. It brings together the Oxford Reporting App, the Invoice Approvals app and the Progress Claims app into one app, with each piece of information entered once.

## Stages

1. **Foundation** (done): projects, menu, Overview, Project details (with contract notices checklist), Variations.
2. **Money in** (claim done): progress claim overview with building picture, claim schedule, unit tick sheets, App vs PayApps check, claim history and approvals. Still to come: cash flow, team & users, the other workings screens.
3. **Money out**: purchase orders and MOSD, one invoice inbox with admin and PM approval, price list, subcontractors, procurement, cost to complete.
4. **Site**: site diary and hours, progress, labour & tasks, ITPs, drawings, programme, notes.

## How it is built

A single `index.html` page (plain HTML, CSS and JavaScript, no build step).

Data is stored as documents:

- `projects/{id}`: project details and contract figures
- `projects/{id}/variations/{id}`: variation register
- `projects/{id}/claim/meta`: claim no., date, assessor, retention, approved variations, claim history, last PayApps import
- `projects/{id}/claim/workings`: tick sheets and site workings
- `projects/{id}/claimsecs/{id}`: claim sections and their lines

`model.js` is the claim engine from the Progress Claims app (anthonycalav/progress-claim-viewer), used unchanged.

Hosted on GitHub Pages, the app saves to Supabase (one `docs` table, set up with `supabase-setup.sql`) and asks people to sign in. Only users added under Supabase → Authentication → Users can sign in and see data. The publishable key in `index.html` is meant to be public; never put the secret / service_role key in this repo.

Inside the Claude preview the same code uses the preview's built-in database instead.
