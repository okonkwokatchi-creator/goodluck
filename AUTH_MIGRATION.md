# 🔐 Authentication Migration Guide

## Overview
Your app currently uses **Replit Auth (OpenID Connect)**. This guide explains how to migrate to standard authentication methods that work on any host.

---

## 🔄 Current Setup vs. New Setup

### Old Setup (Replit-only)
```
User → Replit Auth → SessionStore (PostgreSQL) → App
```
- Tightly coupled to Replit
- Uses OpenID Connect issuer: `replit.com/oidc`
- User info built into Replit accounts

### New Setup (Host-agnostic)
```
User → OAuth Provider (Google/GitHub) → SessionStore (PostgreSQL) → App
```
- Works on any host
- Industry-standard OAuth 2.0
- More user control over data

---

## ✅ Recommended: Google OAuth

**Why Google?**
- Highest user adoption
- Free tier
- Reliable
- Built-in 2FA support

### Setup Steps:

#### 1. Create Google OAuth Application
1. Go to [Google Cloud Console](https://console.cloud.google.com/apis/dashboard)
2. Create new project: "Business Suite"
3. Enable APIs:
   - Google+ API
   - Google Identity Services
4. Create OAuth 2.0 credentials:
   - Type: **Web Application**
   - Name: **Business Suite App**
   - Authorized JavaScript origins:
     ```
     http://localhost:3000
     https://yourdomain.com
     ```
   - Authorized redirect URIs:
     ```
     http://localhost:3000/auth/google/callback
     https://yourdomain.com/auth/google/callback
     ```
5. Copy **Client ID** and **Client Secret**

#### 2. Install Dependencies
```bash
npm install passport-google-oauth20 @types/passport-google-oauth20
```

#### 3. Create New Auth File
Create `server/auth/google-auth.ts`:

```typescript
import passport from "passport";
import { Strategy as GoogleStrategy } from "passport-google-oauth20";
import { db } from "../db";
import { users } from "@shared/schema";
import { eq } from "drizzle-orm";

const GOOGLE_CLIENT_ID = process.env.GOOGLE_CLIENT_ID!;
const GOOGLE_CLIENT_SECRET = process.env.GOOGLE_CLIENT_SECRET!;
const CALLBACK_URL = `${process.env.APP_URL}/auth/google/callback`;

passport.use(
  new GoogleStrategy(
    {
      clientID: GOOGLE_CLIENT_ID,
      clientSecret: GOOGLE_CLIENT_SECRET,
      callbackURL: CALLBACK_URL,
    },
    async (accessToken, refreshToken, profile, done) => {
      try {
        const email = profile.emails?.[0]?.value;
        if (!email) {
          return done(new Error("No email provided"));
        }

        // Find or create user
        let user = await db
          .select()
          .from(users)
          .where(eq(users.email, email))
          .then((rows) => rows[0]);

        if (!user) {
          // Create new user
          const result = await db
            .insert(users)
            .values({
              email,
              name: profile.displayName || email,
              googleId: profile.id,
              // Add other fields as needed
            })
            .returning();
          user = result[0];
        }

        return done(null, user);
      } catch (error) {
        return done(error);
      }
    }
  )
);

passport.serializeUser((user: any, done) => {
  done(null, user.id);
});

passport.deserializeUser(async (id: string, done) => {
  try {
    const user = await db
      .select()
      .from(users)
      .where(eq(users.id, id))
      .then((rows) => rows[0]);
    done(null, user);
  } catch (error) {
    done(error);
  }
});

export { passport };
```

#### 4. Add Routes
Create `server/auth/routes.ts`:

```typescript
import { Router, type Request, Response } from "express";
import { passport } from "./google-auth";

const router = Router();

// Google OAuth login
router.get(
  "/google",
  passport.authenticate("google", { scope: ["profile", "email"] })
);

// Google OAuth callback
router.get(
  "/google/callback",
  passport.authenticate("google", { failureRedirect: "/login" }),
  (req: Request, res: Response) => {
    res.redirect("/dashboard");
  }
);

// Logout
router.get("/logout", (req: Request, res: Response, next) => {
  req.logout((err) => {
    if (err) return next(err);
    res.redirect("/");
  });
});

export { router as authRoutes };
```

#### 5. Update Main Server File
In `server/index.ts`, replace Replit auth with new auth:

```typescript
// Replace this:
// import { setupAuth, registerAuthRoutes } from "./replit_integrations/auth";

// With this:
import session from "express-session";
import pgSimple from "connect-pg-simple";
import { passport } from "./auth/google-auth";
import { pool } from "./db";
import { authRoutes } from "./auth/routes";

const PgStore = pgSimple(session);

app.use(
  session({
    store: new PgStore({
      pool,
      tableName: "session",
    }),
    secret: process.env.SESSION_SECRET!,
    resave: false,
    saveUninitialized: false,
    cookie: { secure: process.env.NODE_ENV === "production", httpOnly: true },
  })
);

app.use(passport.initialize());
app.use(passport.session());

// Register auth routes
app.use("/auth", authRoutes);
```

#### 6. Add Session Table to Database
Add to `shared/schema.ts`:

```typescript
export const session = pgTable("session", {
  sid: text("sid").primaryKey(),
  sess: jsonb("sess").notNull(),
  expire: timestamp("expire").notNull(),
});
```

Run migration:
```bash
npm run db:push
```

#### 7. Update User Schema
Ensure `users` table has Google fields:

```typescript
export const users = pgTable("users", {
  id: text("id").primaryKey(),
  email: text("email").notNull().unique(),
  name: text("name"),
  googleId: text("google_id"),
  createdAt: timestamp("created_at").defaultNow(),
});
```

#### 8. Set Environment Variables
Add to `.env`:
```
GOOGLE_CLIENT_ID=xxx.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=xxx
SESSION_SECRET=generate-long-random-string-32-chars-minimum
APP_URL=http://localhost:3000
```

---

## Alternative: GitHub OAuth

Similar to Google but with [GitHub OAuth Apps](https://github.com/settings/developers):

```bash
npm install passport-github2 @types/passport-github2
```

Use `passport-github2` strategy instead.

---

## Alternative: Magic Link (Email-based)

No third-party OAuth needed. Users get login links via email.

```bash
npm install nodemailer jsonwebtoken
npm install -D @types/nodemailer
```

See `server/auth/magic-link.ts` example in extended docs.

---

## Migration Checklist

- [ ] Choose authentication method (Google recommended)
- [ ] Create OAuth application on provider
- [ ] Install new passport strategy
- [ ] Create new auth files in `server/auth/`
- [ ] Update server routes and middleware
- [ ] Add new schema tables (session, googleId fields)
- [ ] Run database migrations
- [ ] Update environment variables
- [ ] Test locally
- [ ] Deploy
- [ ] Update login/signup components in `client/src/components/`

---

## Updating Frontend

Your login components in `client/src/` should be updated to use new auth:

Replace Replit auth button with:
```tsx
<a href="/auth/google" className="btn btn-primary">
  Sign in with Google
</a>
```

Update logout:
```tsx
<a href="/auth/logout" className="btn btn-ghost">
  Logout
</a>
```

---

## Testing Locally

1. Install PostgreSQL locally
2. Create `.env.local` with test credentials
3. Run `npm run dev`
4. Click login button
5. Verify redirect to Google/GitHub
6. Check if user created in database

---

## Remote Debugging

After deployment, check:
- Google Console: OAuth authorized URLs correct?
- Database: New users being created?
- Logs: Any authentication errors?

---

## Security Notes

✅ **Good Practices:**
- Always use `httpOnly` cookies
- Use `secure` flag in production
- Verify `state` param in OAuth callback
- Don't expose client secrets in frontend
- Rotate session secrets regularly

❌ **Avoid:**
- Storing auth tokens in localStorage
- Hardcoding credentials
- Mixed HTTP/HTTPS redirects

---

## Need Help?

- [Passport.js Docs](http://www.passportjs.org/docs/)
- [OAuth 2.0 Spec](https://oauth.net/2/)
- [Google Sign-In Setup](https://developers.google.com/identity/protocols/oauth2)
