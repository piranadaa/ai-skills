---
name: gas-gmail-alias-sender
description: >-
  Configure Google Apps Script (GAS) web apps to send emails from another person's or shared mailbox address using Gmail "Send mail as" aliases and Reply-To without re-deploying under another account. Use when implementing configurable sender identity, GmailApp alias dispatch, Reply-To routing, Settings UI alias picker, or fixing GmailApp.getAliases() permission errors in GAS + Sheets apps such as IIB.
---

# GAS Multi-Sender Email Identity (Gmail Alias + Reply-To)

Enables a single-deployer GAS Web App (`"executeAs": "USER_DEPLOYING"`) to send all system emails from another verified Google Workspace address (colleague, shared mailbox, or group) configured via Settings UI — while keeping the deployer's own normal Gmail `default` untouched and allowing frequent single-owner updates.

---

## 1. Prerequisites (Deployer's Gmail Account)

1. Open **Gmail → Settings → See all settings → Accounts → Send mail as → Add another email address**.
2. Enter the target sender email, **uncheck `Treat as an alias`** (so replies go to that address instead of returning to the deployer), and complete verification with the target mailbox owner.
3. Keep the deployer's own primary email marked **`default`** so personal emails sent manually in Gmail still use the deployer's address.
4. Under **When replying to a message**, keep **Reply from the same address the message was sent to**.

---

## 2. Implementation Steps

### Step 1: OAuth Scopes (`appsscript.json`)
Add **both** Gmail scopes alongside `script.send_mail` (keep `script.send_mail` for `MailApp.getRemainingDailyQuota()` and safe fallback):

```json
"oauthScopes": [
  "https://www.googleapis.com/auth/spreadsheets",
  "https://www.googleapis.com/auth/drive",
  "https://www.googleapis.com/auth/script.send_mail",
  "https://www.googleapis.com/auth/gmail.send",
  "https://www.googleapis.com/auth/gmail.settings.basic",
  "https://www.googleapis.com/auth/script.scriptapp",
  "https://www.googleapis.com/auth/userinfo.email"
]
```

> **Critical Scope Rule:** `GmailApp.getAliases()` fails with `Specified permissions are not sufficient` if only `gmail.send` is present. Always include `gmail.settings.basic` (least-privilege — does not request inbox read access).

### Step 2: Config & Settings Store (`Constants.gs`, `SettingsService.gs`, `DatabaseMigrationService.gs`)
Add three runtime settings keys:
- `SENDER_FROM_EMAIL`: Verified Gmail "Send mail as" address (empty string `''` = deployer primary).
- `SENDER_DISPLAY_NAME`: Display name shown in recipient inboxes (e.g. app title).
- `REPLY_TO_EMAIL`: Optional explicit `Reply-To` address.

Implementation rules:
- Normalize `SENDER_FROM_EMAIL` and `REPLY_TO_EMAIL` with `.trim().toLowerCase()`.
- When loading the `Settings` sheet in `getAllSettings()`, allow an explicitly saved empty string `''` for `SENDER_FROM_EMAIL` and `REPLY_TO_EMAIL` to override non-empty code defaults so an admin can revert to the deployer account from the UI.

### Step 3: Centralized Mail Wrapper (`EmailService.gs` / `SharedUtilsService.gs`)
Locate every `MailApp.sendEmail` call in the codebase (in IIB, check `SharedUtilsService.gs` `safeSendEmail_` and `EmailService.gs`) and route all sends through one wrapper:

1. **`inspectSenderAliases_()`**: Calls `GmailApp.getAliases()` inside `try/catch`, returning `{ aliases: string[], error: string }` (lowercased, deduplicated).
2. **`resolveSenderConfig_(options)`**: Resolves `{ from, name, replyTo }` in priority order: `options` override -> `SettingsService` -> `CONFIG` default.
3. **Dispatch logic**:
   - Preserve the existing `MailApp.getRemainingDailyQuota() < 15` safety guard and `inlineImages` (`cid:...`) attachment logic.
   - If `senderCfg.from` is set:
     - Check if `senderCfg.from` is in `aliasProbe.aliases`, OR (`aliasProbe.error` is non-empty and `senderCfg.from !== deployerEmail`).
     - Send via **`GmailApp.sendEmail(to, subject, '', { from, name, replyTo, htmlBody, inlineImages })`** (`MailApp.sendEmail` ignores `from`).
     - If `GmailApp.sendEmail` throws while `aliasProbe.error` was non-empty, log a warning and fall back to `MailApp.sendEmail` so critical operational broadcasts never drop silently.
   - Otherwise, fall back to `MailApp.sendEmail(mailParams)` with `name` and optional `replyTo`.
4. **Diagnostics & Safe Self-Test**:
   - `getSenderEmailStatus()`: returns `{ deployerEmail, configuredFrom, configuredName, configuredReplyTo, aliases, aliasCheckError, isConfiguredFromVerified, activeMode }` where `activeMode` is `'GMAIL_ALIAS' | 'DEPLOYER_PRIMARY' | 'FALLBACK_ALIAS_NOT_VERIFIED'`.
   - `sendSenderIdentityTestEmail(recipientEmail)`: sends 1 test email strictly to the requesting Superadmin showing effective `From`, `Display Name`, `Reply-To`, and `Delivery Mode`.

### Step 4: Superadmin RPCs & Settings UI (`Code.gs`, `Settings.html`)
- Expose Superadmin-only RPCs: `apiGetSenderEmailStatus()` and `apiSendTestSenderEmail()`.
- In `Settings.html`, add an **Outbound Email Identity** card with inputs for `SENDER_FROM_EMAIL`, `SENDER_DISPLAY_NAME`, `REPLY_TO_EMAIL`, clickable verified-alias chips populated from `apiGetSenderEmailStatus()`, status badge, **Refresh Aliases**, and **Send Test Email to Me**.

### Step 5: Unit Tests (`Tests.gs`)
Add a suite mocking `GmailApp`, `MailApp`, `Session`, and `SettingsService` to assert:
- Verified alias dispatches via `GmailApp.sendEmail` with `{ from, name, replyTo }` and does not call `MailApp.sendEmail`.
- Unverified alias reports `FALLBACK_ALIAS_NOT_VERIFIED` and falls back to `MailApp.sendEmail` with `name` and `replyTo`.
- Blank `SENDER_FROM_EMAIL` reports `DEPLOYER_PRIMARY`.
- Email setting normalization trims and lowercases values.

---

## 3. Rollout Checklist (Apps Script Editor)

1. Push/copy all modified files including `appsscript.json` (enable **Project Settings → Show "appsscript.json" manifest file in editor** if hidden).
2. Select a top-level function (`runAllTests` or `apiGetSenderEmailStatus`) and click **Run** once to approve the new `gmail.send` and `gmail.settings.basic` OAuth scopes.
3. **Deploy → Manage deployments → Edit → New version → Deploy**.
4. Open `?settings=1`, confirm the green **`ACTIVE: GMAIL ALIAS (...)`** badge, and click **Send Test Email to Me** to verify the inbox `From` and `Reply-To` headers.

---

## 4. Known Constraints & When to Switch Architecture

- `GmailApp.getAliases()` never includes the deployer's own primary address — only verified "Send mail as" aliases.
- **Quota & Sent box:** Daily quota and `Sent` mail copies stay on the deployer's account. If emails must consume the *other* account's quota or appear in their `Sent` folder without giving them deployment steps, use an **Outbox Sheet + Thin Time-Triggered Worker** on that account instead.
