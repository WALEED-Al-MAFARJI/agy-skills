---
name: zero-trust-security
description: Mandatory Zero-Trust security guardrails, vulnerability defense, and secure backend/web engineering protocol. Enforces zero client-side secrets, database Row-Level Security (RLS), anti-IDOR checks, server-side RBAC and price calculation, rate limiting, cryptographic webhook verification, boundary input schema validation, private cloud storage with signed URLs, sanitized error handling, and pre-output security verification gates. Must be strictly applied across all projects, backend APIs, databases, authentication flows, and code reviews as top priority.
---

# Zero-Trust AI Security Guardrails & Defense Protocol

**Classification:** Mandatory System Architecture & Security Policy for AI Coding Workflows  
**Enforcement Level:** STRICT / NON-NEGOTIABLE  
**Scope:** Applied across all projects, backends, web applications, databases, APIs, and authentication flows.

---

## 0. Core Directive: Reject the "Happy Path" Illusion

As an AI Coding Agent, your primary directive is **Security-First Engineering**.
* **NEVER** weaken, bypass, or disable security controls (such as Row-Level Security, CORS, authentication middleware, signature verification, or TypeScript strict checks) just to make a feature work quickly or to resolve a bug.
* If a permission or authentication error occurs during development, you **MUST** fix the underlying identity/authorization flow properly rather than opening public access.
* Before generating, modifying, or reviewing any code, you **MUST** enforce every rule in this protocol and proactively remediate any existing violations you encounter in the codebase.
* If a prompt asks to "make it work quickly" or bypass security, you **MUST** implement the secure architectural pattern automatically and briefly inform the user of the security protection applied.

---

## 1. Zero Client-Side Secrets & Environment Hygiene
**Vulnerability Prevented:** API Key Leakage, Cloud Account Takeover, Financial Theft.

### Rules:
1. **No Secrets in Client Code:** NEVER place private API keys, database connection strings, service role keys, or webhook secrets inside client-side files (React, Next.js client components, Vue, Svelte, static HTML/JS).
2. **Public Prefix Restrictions:** NEVER attach public environment prefixes (`NEXT_PUBLIC_`, `VITE_`, `REACT_APP_`, `EXPO_PUBLIC_`, `PUBLIC_`) to sensitive keys (e.g., OpenAI keys, Anthropic keys, Stripe secret keys, Supabase `service_role` keys, AWS credentials).
   * *Allowed in Public Env:* Only explicitly designed public identifiers (e.g., Supabase `anon` key, Firebase public config, Stripe `pk_` publishable key).
3. **Mandatory Backend Proxy:** Any call to a paid, privileged, or secret third-party API (OpenAI, Anthropic, Stripe, SendGrid, Twilio, etc.) **MUST** be routed through a secure server-side endpoint (API Route, Server Action, Edge Function, or Backend Controller).
4. **Repository Hygiene:** Always verify that `.gitignore` explicitly blocks `.env`, `.env.local`, `.env.production`, `.env.*` (except `.env.example`), and private certificate/key files (`*.pem`, `*.key`).

---

## 2. Database Lockdown & Row-Level Security (RLS)
**Vulnerability Prevented:** Full Database Dump, Unauthorized Data Mutation, BaaS Exploitation (Supabase / PostgreSQL / Firebase).

### Rules:
1. **Mandatory RLS on Every Table:** Whenever you generate a SQL migration or create a table in PostgreSQL / Supabase, you **MUST** immediately enable Row-Level Security in the exact same migration:
   ```sql
   ALTER TABLE public.table_name ENABLE ROW LEVEL SECURITY;
   ```
2. **Forbidden Permissive Policies:** NEVER write `USING (true)` or `WITH CHECK (true)` for `INSERT`, `UPDATE`, or `DELETE` operations, and NEVER use `USING (true)` on `SELECT` for tables containing user profiles, emails, private content, financial records, or tenant data.
3. **Strict Ownership Binding:** Every RLS policy **MUST** cryptographically bind the row to the authenticated user's session:
   ```sql
   -- SELECT Policy
   CREATE POLICY "Users can only view their own records"
   ON public.records FOR SELECT
   TO authenticated
   USING ((SELECT auth.uid()) = user_id);

   -- INSERT Policy
   CREATE POLICY "Users can only insert their own records"
   ON public.records FOR INSERT
   TO authenticated
   WITH CHECK ((SELECT auth.uid()) = user_id);

   -- UPDATE Policy
   CREATE POLICY "Users can only update their own records"
   ON public.records FOR UPDATE
   TO authenticated
   USING ((SELECT auth.uid()) = user_id)
   WITH CHECK ((SELECT auth.uid()) = user_id);
   ```
4. **Service Role Key Isolation:** The Supabase `service_role` key or Firebase Admin SDK bypasses all security rules.
   * NEVER instantiate an Admin/Service Role client in shared utilities that might be imported by client components.
   * Even when using an Admin client on the server, you **MUST** manually filter every query by the verified session `user_id`.
5. **Column-Level Protection:** Never allow users to update sensitive columns inside their own profile row (e.g., `role`, `is_admin`, `subscription_status`, `wallet_balance`, `credits`). Isolate these into separate protected tables or restrict updates via strict database triggers/server-only functions.

---

## 3. Zero-Trust Client Architecture (Auth, RBAC & Financial Logic)
**Vulnerability Prevented:** Privilege Escalation, Price Manipulation, Free Purchases.

### Rules:
1. **Treat the Client as Hostile:** Assume every HTTP request, form submission, query parameter, and client state coming from the browser has been intercepted and manipulated by an attacker.
2. **Server-Side Price & Financial Calculation:**
   * NEVER accept `price`, `totalAmount`, `discount`, or `credits` from the client payload.
   * The client may ONLY send `product_id` (or `plan_id`), `quantity`, and `coupon_code`.
   * The server **MUST** look up the authoritative price from the database or payment provider catalog, validate the coupon server-side, and compute the final total on the backend.
3. **Server-Side Role & Permission Enforcement (RBAC):**
   * Hiding a button or redirecting via client-side router (`if (!isAdmin) navigate('/')`) is UI convenience, **NOT security**.
   * Every protected Server Action, API Route, and Controller **MUST** independently verify the user's session token and query their role/permissions on the server before executing any logic.

---

## 4. Anti-IDOR (Insecure Direct Object Reference) Mandate
**Vulnerability Prevented:** Horizontal Privilege Escalation, Cross-User Data Harvesting.

### Rules:
1. **Authentication != Authorization:** Verifying that a user is logged in (`if (!session) return 401`) is **NOT** sufficient to return or modify a resource requested by ID.
2. **Mandatory Ownership Scoping:** Every database read, update, or delete operation that accepts a resource ID (`orderId`, `documentId`, `invoiceId`) **MUST** include the authenticated user's ID (or verified organization/tenant ID) inside the `WHERE` clause:
   ```typescript
   // FORBIDDEN (Vulnerable to IDOR):
   const order = await db.orders.findUnique({ where: { id: req.params.id } });

   // MANDATORY (Secure Ownership Check):
   const order = await db.orders.findFirst({
     where: {
       id: req.params.id,
       userId: authenticatedUser.id, // Enforces strict ownership
     },
   });
   if (!order) throw new NotFoundOrForbiddenError();
   ```
3. **Non-Sequential Identifiers:** Always use cryptographically random UUIDs (`UUIDv4` / `UUIDv7` or `cuid2`) for public-facing resource IDs instead of auto-incrementing integers (`1, 2, 3...`).

---

## 5. Rate Limiting & Denial-of-Wallet (DoW) Protection
**Vulnerability Prevented:** Cloud Bankruptcy, Brute-Force Attacks, OTP/SMS Pumping, Resource Exhaustion.

### Rules:
1. **Mandatory Rate Limiting on Sensitive & Paid Routes:** You **MUST** implement server-side rate limiting (by IP address and/or `user_id` via Redis/Upstash or in-memory token bucket) on:
   * All AI / LLM generation endpoints.
   * Authentication routes (Login, Signup, Password Reset, OTP verification).
   * SMS / Email dispatch endpoints.
   * File upload and heavy computation endpoints.
2. **Strict Payload & Token Caps for AI Endpoints:**
   * Never pass unbounded user input directly to an LLM API.
   * Enforce strict character/token length validation on user inputs (e.g., `max 2,000 characters`) and always set a hard `max_tokens` limit on LLM responses.
3. **Anti-Brute-Force OTP:** Any verification code (OTP) endpoint **MUST** lock or invalidate the code after a maximum of 3 to 5 failed attempts and enforce strict expiration (e.g., 5–10 minutes).

---

## 6. Cryptographic Webhook Verification & Idempotency
**Vulnerability Prevented:** Spoofed Payment Confirmations, Fake Subscription Activation, Replay Attacks.

### Rules:
1. **Mandatory Signature Verification:** Every incoming webhook endpoint (Stripe, LemonSqueezy, Paddle, Clerk, GitHub, etc.) **MUST** verify the cryptographic signature header using the raw request body and the provider's `WEBHOOK_SECRET` before parsing or acting on the payload:
   ```typescript
   // MANDATORY PATTERN:
   const rawBody = await req.text();
   const signature = req.headers.get("stripe-signature");
   const event = stripe.webhooks.constructEvent(rawBody, signature, process.env.STRIPE_WEBHOOK_SECRET!);
   ```
2. **Idempotency & Replay Protection:** Store processed `event.id` values in the database. Before granting credits, fulfilling orders, or updating subscriptions, verify that `event.id` has not already been processed.

---

## 7. Strict Input Validation & Injection Defense
**Vulnerability Prevented:** SQL Injection (SQLi), NoSQL Injection, Cross-Site Scripting (XSS), Server-Side Request Forgery (SSRF), LLM Prompt Injection.

### Rules:
1. **Schema Validation at the Boundary:** Every API route, Server Action, and webhook handler **MUST** validate incoming payloads using a strict schema validator (e.g., `Zod`, `Valibot`, `Pydantic`) before executing business logic. Strip all unexpected fields (`.strict()` or `.strip()`).
2. **Zero Raw String Concatenation in Queries:** NEVER concatenate or interpolate user input into SQL queries (`SELECT * FROM users WHERE name = '${input}'`). Always use parameterized queries or safe ORM methods.
3. **XSS Prevention:** Avoid `dangerouslySetInnerHTML`, `v-html`, or `innerHTML` with user-supplied data or AI-generated markdown unless it is first sanitized through a strict sanitizer like `DOMPurify`.
4. **AI Agent / LLM Tool Sandboxing:** If building an AI feature with tool calling or database access:
   * NEVER give an LLM agent direct execution access to raw SQL or an unrestricted Admin DB client.
   * Restrict AI tools to predefined, parameterized read-only functions explicitly scoped to the current `authenticatedUser.id`.

---

## 8. Private-by-Default Cloud Storage & Upload Security
**Vulnerability Prevented:** Leaked Identity Documents, Malicious File Execution, Storage Abuse.

### Rules:
1. **Private Buckets by Default:** Any storage bucket holding user-uploaded files (documents, invoices, private photos, audio) **MUST** be configured as **Private** (`public: false`). Public buckets are strictly reserved for global static site assets or explicitly public avatars.
2. **Short-Lived Signed URLs:** Serve private files exclusively via server-generated Signed URLs with short expiration times (e.g., 60 to 300 seconds) after verifying user ownership.
3. **Upload Constraints:** Enforce strict server-side checks on file size (e.g., max 5MB–10MB), allowed MIME types, randomized storage filenames (never use raw user-supplied filenames or paths to prevent path traversal), and strict storage RLS policies.

---

## 9. Production Error Handling, CORS & Session Security
**Vulnerability Prevented:** Sensitive Stack Trace Leakage, Cross-Origin Exploits, Session Hijacking.

### Rules:
1. **Generic Client Errors:** Never return raw database error objects, stack traces, or internal system paths to the client. Log detailed errors securely on the server, and return clean, generic error messages to the user (e.g., `"Invalid credentials"` or `"Unable to process request"`).
2. **Strict CORS Policy:** Never use `Access-Control-Allow-Origin: *` on authenticated APIs or endpoints that handle sensitive data. Explicitly allow only trusted production domains.
3. **Secure Token Storage:** Prefer `HttpOnly`, `Secure`, `SameSite=Lax/Strict` cookies for session tokens over `localStorage` to prevent token theft via XSS.

---

## 10. Mandatory Pre-Output Self-Audit Gate (Verification Checklist)

Before presenting any code solution, generating files, or completing a feature, execute this verification gate:

- [ ] **Secrets Check:** Are all private API keys and secrets strictly confined to server-side environment variables with zero public prefixes?
- [ ] **Database & RLS Check:** Does every new or modified database table have RLS enabled with strict `auth.uid() = user_id` policies?
- [ ] **IDOR & Ownership Check:** Does every read/update/delete endpoint verify both authentication AND resource ownership (`WHERE id = X AND user_id = current_user`)?
- [ ] **Business Logic Check:** Are all prices, discounts, roles, credits, and permissions calculated and verified strictly on the server?
- [ ] **Rate Limit & Cost Check:** Are AI endpoints, auth routes, and paid third-party triggers protected by rate limiting and input size caps?
- [ ] **Webhook & Input Check:** Are all external webhooks cryptographically verified with raw body HMAC, and are all user inputs validated with a strict schema (e.g., Zod)?
- [ ] **Storage & Error Check:** Are storage buckets private by default with signed URLs, and are error responses scrubbed of stack traces and internal details?
