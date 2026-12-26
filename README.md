# Small-Business Enquiry Handler

An automated customer enquiry triage pipeline built on [n8n](https://n8n.io/), an OpenAI-compatible LLM, HubSpot Free CRM, and Google Sheets. It classifies incoming enquiries, extracts contact details, drafts a polite response, and holds every reply behind a `Pending Approval` human-in-the-loop gate before anything is sent.

![Small-Business Enquiry Handler: n8n AI triage workflow and Pending Approval HITL gate](assets/enquiry-handler-overview.svg)

## Architecture

```mermaid
flowchart LR
    A[Enquiry Webhook POST] --> B[AI Triage & Draft Reply]
    B --> C[Normalize & Set Pending Approval]
    C --> D[Upsert Contact in HubSpot CRM]
    C --> E[Append Row to Google Sheets]
    D --> F[Return Triage JSON]
    E --> F

    G[Schedule: Fridays 16:00] --> H[Read Enquiries Sheet]
    H --> I[Compute 7-Day Metrics & Pending Count]
```

1. **Intake & AI Triage:** `Enquiry Webhook` receives a JSON payload (`from_name`, `from_email`, `company`, `subject`, `body`) and calls an OpenAI-compatible chat completions endpoint (`gpt-4o-mini`, `temperature: 0.2`, JSON mode) to classify the message and draft a 3–5 sentence reply without inventing pricing or commitments.
2. **Normalization & Fallback:** `Normalize & Set Pending Approval` generates an `ENQ-` ID, timestamps the record, sets `status` to `Pending Approval`, and falls back to safe defaults if the model response fails JSON parsing.
3. **CRM & Sheet Logging:** Contact details are upserted in HubSpot CRM and the full record is appended to the `Enquiries` tab in Google Sheets (`continueOnFail: true` on both nodes so partial outages do not drop the webhook response).
4. **Weekly Digest:** Every Friday at 4:00 PM (`Pacific/Auckland` by default), `friday-weekly-summary.json` reads the last 7 days of rows from `Enquiries` and computes total volume, category breakdown, and remaining `Pending Approval` count.

> [!NOTE]
> See [PROCESS_DOC.md](PROCESS_DOC.md) for human review guardrails and a 1:1 mapping of this stack to Microsoft 365 (Outlook/Forms, Power Automate, Copilot/AI Builder, SharePoint/Dynamics, and Teams).

## Repository Layout

| Path | Description |
| :--- | :--- |
| `workflows/enquiry-intake-workflow.json` | Main n8n webhook workflow for AI triage, HubSpot upsert, and Google Sheets logging |
| `workflows/friday-weekly-summary.json` | Scheduled n8n workflow running Fridays at 16:00 to summarize the past 7 days |
| `docker-compose.yml` | Docker Compose service for `n8nio/n8n:latest` on port `5678` |
| `start-n8n.ps1` | PowerShell launcher (uses Docker Compose when running, otherwise falls back to `npx n8n`) |
| `test-webhook.ps1` | PowerShell test runner that posts each record in `sample-enquiries.json` to the webhook |
| `sample-enquiries.json` | Three sample enquiries covering `Quote Request`, `Complaint`, and `General Question` |
| `enquiries-template.csv` | Column header template for the Google Sheets `Enquiries` tab |
| `PROCESS_DOC.md` | Operational workflow documentation, review guardrails, and M365 equivalent architecture |

## Quick Start

### Prerequisites

- Docker Desktop (recommended) or Node.js (for `npx n8n` fallback)
- An OpenAI-compatible chat completions endpoint (default: local gateway on port `20128`, or swap to OpenAI/Gemini in n8n)
- HubSpot Free CRM account (Private App token or OAuth) and Google Sheets API credentials

### 1. Start n8n

```powershell
.\start-n8n.ps1
```

Open `http://localhost:5678` once the service is ready.

> [!IMPORTANT]
> `docker-compose.yml` references an `external: true` volume named `n8n_data`. If Docker is running and you have not created that volume yet, run `docker volume create n8n_data` before running `.\start-n8n.ps1`.

### 2. Import and Configure Workflows

Import both JSON files from `workflows/` in the n8n UI:

- `workflows/enquiry-intake-workflow.json`
- `workflows/friday-weekly-summary.json`

Then connect your integrations:

1. **Google Sheets:** Import `enquiries-template.csv` into a Google Sheet with a tab named `Enquiries`, connect your Google Sheets credential in n8n, and replace `REPLACE_WITH_GOOGLE_SHEET_ID` in both workflows with your Sheet ID.
2. **HubSpot CRM:** Attach your HubSpot credential to the `Log Contact in HubSpot CRM` node.
3. **LLM Endpoint:** `AI Triage & Draft Reply` targets `http://host.docker.internal:20128/v1/chat/completions` by default. Keep a local OpenAI-compatible gateway running on port `20128`, or update the URL/headers in that node to point to OpenAI or Gemini.

### 3. Activate and Test

Activate **Small-Business Enquiry Handler (Intake & Triage)** in n8n, copy its production webhook URL (configured with path `enquiry-intake`, i.e., `http://localhost:5678/webhook/enquiry-intake`), and send the sample batch:

```powershell
.\test-webhook.ps1 -WebhookUrl "http://localhost:5678/webhook/enquiry-intake"
```

> [!TIP]
> Running `.\test-webhook.ps1` without `-WebhookUrl` posts to its default URL (`http://localhost:5678/webhook/48fa9770-4224-460d-8c07-d7780433dfe8`). Pass `-WebhookUrl` to match the active webhook path in your n8n instance.

## Output Schema

Each processed enquiry produces a JSON object and corresponding Google Sheet row matching `enquiries-template.csv`:

| Field | Values / Format |
| :--- | :--- |
| `enquiry_id` | Generated ID (`ENQ-<6 digits>`) |
| `received_at` | ISO-8601 UTC timestamp |
| `customer_name`, `first_name`, `last_name`, `company`, `email`, `subject` | Extracted contact and message metadata |
| `category` | `Quote Request`, `Complaint`, `General Question`, or `Other` |
| `urgency` | `High`, `Medium`, or `Low` |
| `summary` | 1-sentence AI summary |
| `draft_reply` | 3–5 sentence draft awaiting human review |
| `status` | Initialized to `Pending Approval` |
