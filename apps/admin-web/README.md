# admin-web
React + TypeScript + Vite admin portal. It talks only to the Thriio API (`Thriio-Parts_Sales.WebAPI`).

## Run it
1. Start the API (see its README) on http://localhost:3000.
2. Create the admin account (Thriio has one) in the API folder:
   `node scripts/create-admin.mjs you@thriio.fr "Your Name"`
3. Here: `cp .env.example .env`, then `npm install` and `npm run dev`. Open http://localhost:5173 and sign in.

The token stays in memory only: reloading the page signs you out (tokens last 2 hours).

## Built so far
- Sign-in with email and password (`features/auth`).
- Seller verification (`features/sellers`): the review queue with search and status tabs; one application with its documents (viewed in the page, never a public link), accept or refuse each document with a reason, then approve the seller or reject the application with a reason the seller sees. The other sections are placeholders.

## Styling
Tailwind CSS 4 (Vite plugin), with the mobile app's theme as tokens in `src/styles/variables.css`. They are copied from `apps/mobile/lib/core/theme`: change both together.
- Colours (`AppColors`): `primary`, `secondary`, `accent`, `dark-navy`, `dark-purple`, `dark-teal`, `background`, `surface`, `lavender`, `mint`, `heading` (textPrimary), `ink` (textBody), `muted` (textSecondary), `inverse`, `border`, `success`, `warning`, `error`, `info`, `wave-purple`, `wave-teal`. Use them as `bg-primary`, `text-muted`, `border-border`, `bg-success/10`, ...
- Radius (`AppRadius`): `rounded-sm` 6, `rounded-md` 8, `rounded-lg` 12, `rounded-xl` 16, `rounded-2xl` 24.
- Spacing (`AppSpacing`) is Tailwind's 4px grid: `1` xs, `2` sm, `4` md, `6` lg, `8` xl, `12` xxl, `16` xxxl.
- Type (`AppTypography`): `font-heading` (Manrope), `font-sans` (Inter, the default), sizes `text-hero`, `text-page`, `text-section`, `text-card`, `text-supporting`. The font files are the app's own (`src/assets/fonts`).
- Shared pieces in `src/shared/components`: `ui/Button` (`primary` is the app's dark-teal button), `ui/Card`, `ui/Badge`, `ui/Input`, `ui/Tabs`, `modals/Modal`, `feedback/Alert`, `feedback/LoadingSpinner`, `ConfirmModal`. Build pages from these and utility classes; no other CSS files.

## Rules
- Test: `npm test`. Typecheck: `npm run typecheck`. Lint: `npm run lint`. Build: `npm run build`.
- Layers per feature: domain/ (pure TS) <- data/ (api, queries) <- ui/
- Roles: edit src/app/access.ts only. The API enforces the same rules (seller verification: `super_admin`, `trust_safety`).
- A feature imports another feature only through its index.ts.
