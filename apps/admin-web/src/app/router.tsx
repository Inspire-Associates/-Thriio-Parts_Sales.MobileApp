import {
  createRootRoute,
  createRoute,
  createRouter,
  redirect,
  Outlet,
} from "@tanstack/react-router";
import { canAccess, type SectionId } from "@/app/access";
import { sessionStore } from "@/core/auth/session";
import { AppLayout } from "@/app/layout/AppLayout";
import {
  ForgotPasswordPage,
  ResetPasswordPage,
  SignInPage,
} from "@/features/auth";
import { OverviewPage } from "@/features/overview";
import {
  ProfileChangesPage,
  SellerReviewPage,
  SellersPage,
} from "@/features/sellers";
import { BuyersPage } from "@/features/buyers";
import { ModerationPage } from "@/features/moderation";
import { OrdersPage } from "@/features/orders";
import { CataloguePage } from "@/features/catalogue";
import { SupportPage } from "@/features/support";
import { PayoutsPage } from "@/features/payouts";
import { ReportsPage } from "@/features/reports";
import { PromotionsPage } from "@/features/promotions";
import { IntegrationsPage } from "@/features/integrations";
import { SettingsPage } from "@/features/settings";
import { AuditPage } from "@/features/audit";

const rootRoute = createRootRoute({ component: Outlet });

const signIn = createRoute({
  getParentRoute: () => rootRoute,
  path: "/sign-in",
  component: SignInPage,
});

// "Forgot password?" and the emailed link's page: no session needed.
const forgotPassword = createRoute({
  getParentRoute: () => rootRoute,
  path: "/forgot-password",
  component: ForgotPasswordPage,
});

const resetPassword = createRoute({
  getParentRoute: () => rootRoute,
  path: "/reset-password",
  validateSearch: (search: Record<string, unknown>): { token?: string } =>
    typeof search.token === "string" ? { token: search.token } : {},
  component: ResetPasswordPage,
});

// Everything below needs a session; each section also needs its role permission (see access.ts).
const shell = createRoute({
  getParentRoute: () => rootRoute,
  id: "shell",
  component: AppLayout,
  beforeLoad: () => {
    if (!sessionStore.get()) throw redirect({ to: "/sign-in" });
  },
});

// Generic over the path so typed <Link to> and navigate() know every route.
const section = <P extends string>(
  id: SectionId,
  path: P,
  component: () => JSX.Element,
) =>
  createRoute({
    getParentRoute: () => shell,
    path,
    component,
    beforeLoad: () => {
      if (!canAccess(sessionStore.get()?.role, id)) throw redirect({ to: "/" });
    },
  });

const routeTree = rootRoute.addChildren([
  signIn,
  forgotPassword,
  resetPassword,
  shell.addChildren([
    section("overview", "/", OverviewPage),
    section("sellers", "/sellers", SellersPage),
    section("sellers", "/sellers/$sellerId", SellerReviewPage),
    section("sellers", "/profile-changes", ProfileChangesPage),
    section("buyers", "/buyers", BuyersPage),
    section("moderation", "/moderation", ModerationPage),
    section("orders", "/orders", OrdersPage),
    section("catalogue", "/catalogue", CataloguePage),
    section("support", "/support", SupportPage),
    section("payouts", "/payouts", PayoutsPage),
    section("reports", "/reports", ReportsPage),
    section("promotions", "/promotions", PromotionsPage),
    section("integrations", "/integrations", IntegrationsPage),
    section("settings", "/settings", SettingsPage),
    section("audit", "/audit", AuditPage),
  ]),
]);

export const router = createRouter({ routeTree });

declare module "@tanstack/react-router" {
  interface Register {
    router: typeof router;
  }
}
