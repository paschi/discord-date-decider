<div align="center">

# Discord Date Decider 📅 🤖

[![Build & Test](https://img.shields.io/github/actions/workflow/status/paschi/discord-date-decider/build.yml?style=for-the-badge)](https://github.com/paschi/discord-date-decider/actions/workflows/build.yml)
[![Go Report Card](https://img.shields.io/badge/Go%20Report-A+-brightgreen?style=for-the-badge&logo=go)](https://goreportcard.com/report/github.com/paschi/discord-date-decider)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)
[![Go Version](https://img.shields.io/github/go-mod/go-version/paschi/discord-date-decider?style=for-the-badge&logo=go)](https://go.dev/)

_A serverless Discord bot that helps communities decide on dates for events by automatically creating and managing polls._
</div>

## ✨ Features

- 🤖 Serverless Discord bot running on Scaleway Serverless Functions
- 📊 Creates polls automatically
- 📌 Automatically pins polls to keep them visible
- 📢 Sends announcements when new polls are created
- ⏰ Runs on a schedule using Scaleway CRON triggers
- 🔄 Fully automated deployment with OpenTofu

## 🚀 Getting Started

### Prerequisites

- Go 1.24+
- Scaleway Account
- Discord Bot Token
- OpenTofu (for deployment)

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/paschi/discord-date-decider.git
   cd discord-date-decider
   ```

2. Install dependencies:
   ```bash
   go mod download
   ```

3. Create a deployment package (zip of Go source files):
   ```bash
   zip -r function-source.zip go.mod go.sum handler.go internal/ \
     -x "*_test.go" \
        "internal/*/*_test.go"
   ```

## 🔧 Configuration

### Discord Bot Setup

1. Create a Discord application at the [Discord Developer Portal](https://discord.com/developers/applications)
2. Create a bot for your application
3. Enable the necessary intents for your bot
4. Copy your bot token for use in deployment

### Scaleway Setup

1. Create a Scaleway account at [scaleway.com](https://www.scaleway.com)
2. Create a new project and note the Project ID
3. Generate API credentials (Access Key and Secret Key) from the Scaleway Console
4. Create an Object Storage bucket for Terraform state

### OpenTofu Deployment

1. Navigate to the terraform directory:
   ```bash
   cd terraform
   ```

2. Create a `terraform.tfvars` file with your configuration:
   ```hcl
   scaleway_project_id = "your-scaleway-project-id"
   discord_token = "your-discord-bot-token"
   discord_poll_channel = "your-poll-channel-id"
   discord_announcement_channel = "your-announcement-channel-id"
   ```

3. Initialize OpenTofu with the Scaleway Object Storage backend:
   ```bash
   tofu init \
     -backend-config="bucket=your-tf-state-bucket" \
     -backend-config="region=nl-ams" \
     -backend-config="access_key=your-scw-access-key" \
     -backend-config="secret_key=your-scw-secret-key"
   ```

4. Apply the OpenTofu configuration:
   ```bash
   tofu apply
   ```

## 🧪 Testing

Run the test suite:

```bash
go test -v ./...
```

## 📖 Usage

Once deployed, the bot will:

1. Run automatically according to the CRON schedules configured in OpenTofu
2. Create a poll in the configured poll channel on the 15th of each month
3. Pin the poll to the configured poll channel
4. Send an announcement to the configured announcement channel
5. Close the poll on the last day of the month (poll duration depends on the month length, see below) and announce the winning date 15 minutes later

The function is private and can only be triggered by the configured CRON schedules. You can also manually invoke it through the Scaleway Console.

### Schedule Configuration

Scaleway CRON triggers use standard UNIX cron format (`minute hour day-of-month month day-of-week`) in **UTC**. The default schedules are:

| Schedule | Expression | Description |
|----------|-----------|-------------|
| Start poll (31-day months) | `0 17 15 1,3,5,7,8,10,12 *` | 15th of each 31-day month at 17:00 UTC, poll runs 384h until the 31st |
| Start poll (30-day months) | `0 17 15 4,6,9 *` | 15th of each 30-day month at 17:00 UTC, poll runs 360h until the 30th |
| Start poll (February) | `0 17 15 2 *` | February 15th at 17:00 UTC, poll runs 312h until the 28th (leap years ignored) |
| Start poll (November) | `0 17 15 11 *` | November 15th at 17:00 UTC, creates the December poll with special days, poll runs 360h until November 30th |
| End poll (31-day months) | `15 17 31 1,3,5,7,8,10,12 *` | 31st at 17:15 UTC, 15 min after the poll has closed |
| End poll (30-day months) | `15 17 30 4,6,9 *` | 30th at 17:15 UTC, 15 min after the poll has closed |
| End poll (February) | `15 17 28 2 *` | February 28th at 17:15 UTC, 15 min after the poll has closed |
| End poll (November) | `15 17 30 11 *` | November 30th at 17:15 UTC, 15 min after the poll started on November 15th has closed |

The start poll schedules are defined as a map in the `start_poll_schedules` variable, with each entry carrying its own `name`, `schedule_expression`, `duration_hours`, `additional_days` and `excluded_days`. The end poll schedules are defined analogously in the `end_poll_schedules` map (without `duration_hours`, `additional_days` and `excluded_days`). Each schedule's `name` is set on the Scaleway CRON trigger so it can be identified in the Scaleway Console. All schedules are named after the month the CRON trigger fires in (not the month the poll is about); the november entry is special because it creates the December poll with its `additional_days`/`excluded_days`.

> **Note:** Scaleway CRON schedules run in UTC and do not support timezone-aware scheduling. The default expressions target 18:00/18:15 Europe/Berlin in winter (CET); during summer (CEST) fires happen one hour later in local time. Poll durations and the 15-minute buffer before the end poll are unaffected since both schedules use the same UTC basis. The poll always starts on the 15th at 17:00 UTC and runs until the last day of that month at 17:00 UTC (384h for 31-day months, 360h for 30-day months, 312h for February); the end poll fires 15 minutes later. If you change a `duration_hours` value, adjust the matching `end_poll_schedules` entry to match.

## 🛠️ Development

### Project Structure

- `handler.go` - Scaleway Function handler (HTTP entry point)
- `handler_test.go` - Tests for the bot logic
- `internal/discord/` - Discord API integration
- `internal/message/` - Message handling
- `internal/poll/` - Poll creation and management
- `terraform/` - Infrastructure as code (OpenTofu)

### Local Development

The function handler uses the standard Go HTTP handler pattern (`func Handle(w http.ResponseWriter, r *http.Request)`) in a named package (`package bot`), matching Scaleway's official Go examples. Scaleway compiles and runs the source code directly — no `func main()` and no external runtime library needed. `go build ./...` and `go test ./...` work locally.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
