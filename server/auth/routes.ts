import { Router, type Request, Response } from "express";
import { passport } from "./google-auth";

const router = Router();

// Google OAuth login - redirects to Google
router.get("/google", passport.authenticate("google", { scope: ["profile", "email"] }));

// Google OAuth callback
router.get(
  "/google/callback",
  passport.authenticate("google", { failureRedirect: "/login?error=auth_failed" }),
  (req: Request, res: Response) => {
    // Successful authentication
    res.redirect("/dashboard");
  }
);

// Get current user info
router.get("/me", (req: Request, res: Response) => {
  if (!req.user) {
    return res.status(401).json({ message: "Not authenticated" });
  }
  res.json(req.user);
});

// Logout
router.get("/logout", (req: Request, res: Response, next) => {
  req.logout((err) => {
    if (err) return next(err);
    res.redirect("/");
  });
});

// Check authentication status
router.get("/status", (req: Request, res: Response) => {
  res.json({
    authenticated: !!req.user,
    user: req.user || null,
  });
});

export { router as authRoutes };
