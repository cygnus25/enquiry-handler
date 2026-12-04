# Process Documentation: Automated Customer Enquiry Handler

## 1. Purpose
Reduce manual admin time spent reading, sorting, logging, and drafting replies for incoming customer enquiries—while keeping a **human approval gate** before any email is sent.

## 2. How the Workflow Works
1. **Enquiry Intake:** A customer enquiry arrives via web form/webhook (or Gmail/Outlook trigger).
2. **AI Triage & Draft Reply:** The AI step classifies the enquiry (`Quote Request`, `Complaint`, `General Question`, or `Other`), assigns an urgency level (`High`, `Medium`, `Low`), extracts contact details, and writes a 1-sentence summary plus a polite draft reply.
3. **CRM & Tracker Logging:** The contact is automatically created/updated in **HubSpot Free CRM**, and the full record (with `Status = Pending Approval`) is appended to the **Enquiries** Google Sheet.
4. **Human Approval Gate:** A staff member reviews the AI summary and draft reply, adjusts any pricing/dates if needed, sends the reply, and updates `Status` to `Replied`.
5. **Friday Weekly Summary:** Every Friday at 4:00 PM, an automated job reads the past 7 days of enquiries and generates a summary of total volume, breakdown by category, and any enquiries still `Pending Approval`.

## 3. What Manual Work It Replaces
- **Before (Manual):** Reading each email, deciding priority, copying name/company/email into a CRM or spreadsheet, and writing a reply from scratch.
- **After (Automated):** Instant classification, structured CRM/sheet entry, and a ready-to-edit draft reply—leaving only quick review and approval to the staff member.

## 4. What a Human Still Checks (Guardrails)
- **Accuracy & Commitments:** AI is instructed never to invent pricing, timelines, or policy exceptions; staff verify all quotes and dates before sending.
- **Complaints & High-Urgency Items:** Flagged `High` urgency for immediate human review rather than automated response.
- **Unanswered Follow-ups:** Highlighted in the Friday 4:00 PM summary so nothing slips through the cracks.

## 5. Microsoft 365 Equivalent Architecture
This workflow is built on `n8n` + HubSpot + Google Sheets for zero-cost portability and maps 1:1 to a Microsoft 365 environment:
- **Intake:** Webhook / Gmail → **Microsoft Forms / Outlook**
- **Orchestration:** `n8n` → **Power Automate**
- **AI Triage & Drafting:** OpenAI-compatible API → **Microsoft Copilot / AI Builder**
- **CRM & Tracking:** HubSpot + Google Sheets → **SharePoint List / Dynamics / Excel**
- **Approval & Friday Digest:** Status tracker → **Microsoft Teams Adaptive Card**
