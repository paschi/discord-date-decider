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
5. Close the poll after `start_poll_duration_hours` hours (default 312 = 13 days) and announce the winning date

The function is private and can only be triggered by the configured CRON schedules. You can also manually invoke it through the Scaleway Console.

### Schedule Configuration

Scaleway CRON triggers use standard UNIX cron format (`minute hour day-of-month month day-of-week`) in **UTC**. The default schedules are:

| Schedule | Expression | Description |
|----------|-----------|-------------|
| Start poll (regular) | `0 17 15 1,2,3,4,5,6,7,8,9,10,12 *` | 15th of each month except November, at 17:00 UTC |
| Start poll (December) | `0 17 15 11 *` | November 15th at 17:00 UTC (for December planning with special days) |
| End poll | `0 19 28 * *` | 28th of each month at 19:00 UTC, after the poll has closed |

The start poll schedules are defined as a map in the `start_poll_schedules` variable, with each entry carrying its own `schedule_expression`, `additional_days` and `excluded_days`.

> **Note:** Scaleway CRON schedules run in UTC and do not support timezone-aware scheduling. The default expressions target 18:00/20:00 Europe/Berlin in winter (CET); during summer (CEST) fires happen one hour later in local time. The 13-day poll duration and the 2-hour buffer before the end poll are unaffected since both schedules use the same UTC basis. If you change `start_poll_duration_hours`, adjust `end_poll_schedule_expression` to match.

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
