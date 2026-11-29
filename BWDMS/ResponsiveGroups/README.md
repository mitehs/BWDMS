# Responsive code — one file per commit

The working project already contains the **final** code. This folder holds one
file per commit so you can commit one file at a time. Copy the file from each
numbered folder to the matching project path (it is already there), stage
**only that file**, and commit.

> **Order matters:** commit `07-SiteResponsive.css` before the master pages that
> link to it (`08`, `09`).

## Admin responsive — original 6 commits

| Commit | File in project | Commit message |
| --- | --- | --- |
| 1 | `Content/Dashboard.css` | `fix(admin): make shared tables and layout responsive` |
| 2 | `Content/AdminResponsive.css` *(new)* | `feat(admin): add phone and tablet responsive layout rules` |
| 3 | `Master/DashboardMaster.master` | `chore(admin): load responsive stylesheet in master page` |
| 4 | `Scripts/Dashboard.js` | `fix(admin): wire dashboard topbar toggle to mobile drawer` |
| 5 | `Admin/AddVariant.aspx` | `fix(admin): make variant matrix scroll on phones` |
| 6 | `Account/CreateAdmin.aspx` | `fix(admin): add viewport meta to create-admin page` |

## Site-wide responsive — next 8 commits

| Commit | File in project | What it fixes | Commit message |
| --- | --- | --- | --- |
| 7 | `Content/SiteResponsive.css` *(new)* | Global phone/tablet overrides for Dealer, Salesman, Account and standalone pages | `feat(site): add site-wide responsive overrides` |
| 8 | `Master/DashboardMaster.master` | Links `SiteResponsive.css` for Dealer pages, Change Password, and Salesman Collection/OfflineQueue | `chore(site): load responsive overrides in dashboard master` |
| 9 | `Master/SalesmanMaster.master` | Links `SiteResponsive.css` and narrows the drawer on tablets | `chore(site): load responsive overrides in salesman master` |
| 10 | `Salesman/Bill.aspx` | Wraps the totals table for horizontal scroll and links the responsive CSS | `fix(salesman): make bill totals and layout responsive` |
| 11 | `Account/Login.aspx` | Fixes `login.css` → `Login.css` casing and links responsive CSS | `fix(account): fix login stylesheet casing and responsive link` |
| 12 | `Account/ForgotPassword.aspx` | Links responsive CSS for step indicators and long emails | `fix(account): make forgot-password flow responsive` |
| 13 | `Dealer/SalesmanDetails.aspx` | Fixes invalid `@@media` so the grid stacks on small screens | `fix(dealer): repair broken media query on salesman details` |
| 14 | `Salesman/VehicleStock.aspx` | Fixes `Salesmanmaster.master` → `SalesmanMaster.master` casing | `fix(salesman): correct master page filename casing` |

## Runtime error fixes — last 4 commits

| Commit | File in project | What it fixes | Commit message |
| --- | --- | --- | --- |
| 15 | `SQL/CreateCollectionsTable.sql` | Adds missing `GO` batches and makes it idempotent; running it creates the `Collections` table the dealer dashboard queries | `fix(db): repair collections creation script` |
| 16 | `Dealer/Dashboard.aspx.cs` | Removes assignment to `lblTodayDispatched` — that label does not exist in the markup (caused `NullReferenceException`) | `fix(dealer): drop dead dispatched label assignment` |
| 17 | `Dealer/Dashboard.aspx.designer.cs` | Removes the stale `lblTodayDispatched` field declaration | `chore(dealer): remove stale designer field` |
| 18 | `BWDMS.csproj` | Adds `AdminResponsive.css` and `SiteResponsive.css` as project content | `chore: include new stylesheets in project` |

## Commit commands for the new updates (git example)

```bash
git add Content/SiteResponsive.css
git commit -m "feat(site): add site-wide responsive overrides"

git add Master/DashboardMaster.master
git commit -m "chore(site): load responsive overrides in dashboard master"

git add Master/SalesmanMaster.master
git commit -m "chore(site): load responsive overrides in salesman master"

git add Salesman/Bill.aspx
git commit -m "fix(salesman): make bill totals and layout responsive"

git add Account/Login.aspx
git commit -m "fix(account): fix login stylesheet casing and responsive link"

git add Account/ForgotPassword.aspx
git commit -m "fix(account): make forgot-password flow responsive"

git add Dealer/SalesmanDetails.aspx
git commit -m "fix(dealer): repair broken media query on salesman details"

git add Salesman/VehicleStock.aspx
git commit -m "fix(salesman): correct master page filename casing"

git add SQL/CreateCollectionsTable.sql
git commit -m "fix(db): repair collections creation script"

git add Dealer/Dashboard.aspx.cs
git commit -m "fix(dealer): drop dead dispatched label assignment"

git add Dealer/Dashboard.aspx.designer.cs
git commit -m "chore(dealer): remove stale designer field"

git add BWDMS.csproj
git commit -m "chore: include new stylesheets in project"
```

This project folder is not currently a git repo, so if you use another version
control system, stage the same **single file** listed in each row.

## Quick check

Open pages at about 375px wide:

- No horizontal page scrollbar; wide tables scroll inside their card.
- Fixed two-column detail layouts stack into one column.
- Header buttons, filters and action groups wrap.
- Sidebar opens from the hamburger and closes via the backdrop / Esc.

Desktop layout is unchanged.
