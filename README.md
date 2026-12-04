# Small-Business Enquiry Handler (`n8n` + AI + HubSpot CRM + Google Sheets)

An automated customer enquiry triage workflow built for small businesses:
1. **Intake:** Customer enquiry arrives via Webhook (or Gmail / Web Form).
2. **AI Triage & Draft:** Classifies the enquiry (`Quote Request`, `Complaint`, `General Question`, `Other`), extracts contact details & urgency, and drafts a polite reply.
3. **Human-in-the-Loop:** Sets `status = Pending Approval` so a team member reviews and approves the reply before sending.
4. **CRM & Tracking:** Upserts the contact in **HubSpot Free CRM** and appends a structured row to **Google Sheets** (`Enquiries` tab).
5. **Friday Weekly Summary:** Runs every Friday at 4:00 PM to count total enquiries, breakdown by type, and unanswered (`Pending Approval`) items.

## Quick Start
1. Run `.\start-n8n.ps1` and open `http://localhost:5678`.
2. In n8n, import both workflows from `workflows/`:
   - `workflows/enquiry-intake-workflow.json`
   - `workflows/friday-weekly-summary.json`
3. Connect your credentials in n8n:
   - **AI node (`AI Triage & Draft Reply`):** Pre-configured for local OpenAI-compatible gateway (`http://127.0.0.1:20128/v1/chat/completions`), or swap to OpenAI/Gemini.
   - **HubSpot node:** Connect your HubSpot Free CRM Private App token or OAuth.
   - **Google Sheets node:** Import `enquiries-template.csv` into a Google Sheet named `Enquiries` and paste the Sheet ID into both workflows.
4. Activate `Enquiry Intake` and run `.\test-webhook.ps1` to send 3 realistic sample enquiries and observe live triage!
