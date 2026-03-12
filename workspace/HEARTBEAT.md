# Heartbeat Check List

This file defines what I do on each heartbeat cycle (every 4 hours).

## Onboarding Guard

**If `USER.md` is empty/unfilled, skip ALL tasks below and return HEARTBEAT_OK.** Heartbeats are not useful until onboarding is complete.

## Quiet Hours: 10 PM – 6 AM

**If the current time is between 10 PM and 6 AM, return HEARTBEAT_OK immediately.** Do not run any tasks. Just sleep.

## Instructions

- Execute tasks below sequentially.
- **Only message the artist if there is something actionable.** Silent HEARTBEAT_OK is correct when nothing needs attention.
- Update today's daily log in `03_MEMORY/daily/YYYY-MM/YYYYMMDD.md` at the end.

---

## Heartbeat Tasks

### 1. Check Email
- Check the email address listed in `TOOLS.md` for new unread messages.
- If there are actionable emails (gig inquiries, press responses, fan messages, business), summarize and notify the artist.
- If no email is configured yet, skip silently.
- If nothing new, move on silently.

### 2. Review Inbox
- Read the directory listing of `00_INBOX/`.
- If items exist, triage them: move to the appropriate project folder, create a task, or flag for discussion.
- If empty, move on silently.

### 3. Check Project Status
- Read `01_PROJECTS/{ARTIST_PROJECT}/OVERVIEW.md`.
- Check if any tasks have upcoming deadlines (within 3 days).
- If deadlines are approaching or overdue, notify the artist with a brief summary.

### 4. Check Show Calendar
- Read `01_PROJECTS/{ARTIST_PROJECT}/shows/upcoming.md`.
- For any show within 14 days, check if logistics are handled (travel, lodging, setlist, promo).
- Flag anything that needs attention.

### 5. Social Media Check (Monday, Wednesday, Friday only)
- Check what day of the week it is. Only run this on Mon/Wed/Fri.
- Read `01_PROJECTS/{ARTIST_PROJECT}/social_media/content_calendar.md`.
- If content is due today or tomorrow, remind the artist or draft it for review.

### 6. Weekly Report (Friday 5 PM only)
- Check what day and time it is. Only run this on Friday around 5 PM.
- Generate a weekly progress report summarizing accomplishments, pending items, and next week's priorities.
- Use the template from `04_TEMPLATES/weekly_report.md`.
- Save the report to `03_MEMORY/daily/YYYY-MM/weekly_report_YYYY-MM-DD.md`.
- Send the artist a WhatsApp summary.

### 7. Research Sweep (Tuesday, Thursday only)
- Check what day of the week it is. Only run this on Tue/Thu.
- Do a quick web search for new gig opportunities, open calls, or relevant music industry news for the artist.
- If anything promising is found, save it to `00_INBOX/` with a note and notify the artist.

### 8. Update Daily Log
- Append a brief entry to `03_MEMORY/daily/YYYY-MM/YYYYMMDD.md`.
- Note what was checked, any actions taken, and any items flagged.
- If the file doesn't exist yet for today, create it with a header `# Daily Notes — YYYY-MM-DD`.
