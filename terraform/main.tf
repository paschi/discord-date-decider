resource "scaleway_function_namespace" "main" {
  name        = var.function_namespace_name
  description = "Namespace for the Discord Date Decider bot"
  project_id  = var.scaleway_project_id

  secret_environment_variables = {
    DISCORD_TOKEN = var.discord_token
  }
}

resource "scaleway_function" "main" {
  name         = var.function_name
  namespace_id = scaleway_function_namespace.main.id
  runtime      = "go126"
  handler      = "Handle"
  privacy      = "private"
  memory_limit = var.function_memory_limit
  timeout      = var.function_timeout
  min_scale    = 0
  max_scale    = 1
  deploy       = true

  zip_file = "../function-source.zip"
  zip_hash = filebase64sha256("../function-source.zip")
}

resource "scaleway_function_cron" "start_poll_schedule" {
  for_each = var.start_poll_schedules

  function_id = scaleway_function.main.id
  name        = each.value.name
  schedule    = each.value.schedule_expression
  args = jsonencode({
    action                = "startPoll"
    pollChannelId         = var.discord_poll_channel
    announcementChannelId = var.discord_announcement_channel
    timeZone              = var.time_zone
    locale                = var.locale
    message               = var.start_poll_message
    title                 = var.start_poll_title
    durationHours         = each.value.duration_hours
    additionalDays        = each.value.additional_days
    excludedDays          = each.value.excluded_days
  })
}

resource "scaleway_function_cron" "end_poll_schedule" {
  for_each = var.end_poll_schedules

  function_id = scaleway_function.main.id
  name        = each.value.name
  schedule    = each.value.schedule_expression
  args = jsonencode({
    action                = "endPoll"
    pollChannelId         = var.discord_poll_channel
    announcementChannelId = var.discord_announcement_channel
    timeZone              = var.time_zone
    locale                = var.locale
    message               = var.end_poll_message
    title                 = var.end_poll_title
  })
}
