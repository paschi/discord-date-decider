variable "discord_announcement_channel" {
  type = string
}

variable "discord_poll_channel" {
  type = string
}

variable "discord_token" {
  type      = string
  sensitive = true
}

variable "lambda_function_name" {
  type    = string
  default = "discord-date-decider"
}

variable "start_poll_duration_hours" {
  type    = number
  default = 312
}

variable "start_poll_message" {
  type    = string
  default = "@here :wave: Huhu! Ich habe gerade eine neue **Umfrage** für die nächste **WAN-Party** im **%s** gepostet :calendar:. Schaut mal rein und stimmt ab! :eyes:"
}

variable "start_poll_schedule_flexible_time_window_mode" {
  type    = string
  default = "FLEXIBLE"
}

variable "start_poll_schedule_flexible_time_window_in_minutes" {
  type    = number
  default = 30
}

variable "start_poll_schedules" {
  type = map(object({
    name                = string
    schedule_expression = string
    additional_days     = list(number)
    excluded_days       = list(number)
  }))
  default = {
    regular = {
      name                = "discord-date-decider-start-poll"
      schedule_expression = "cron(0 18 15 1,2,3,4,5,6,7,8,9,10,12 ? *)"
      additional_days     = []
      excluded_days       = []
    }
    december = {
      name                = "discord-date-decider-start-poll-december"
      schedule_expression = "cron(0 18 15 11 ? *)"
      additional_days     = [26, 27, 28, 29, 30]
      excluded_days       = [23, 24, 25, 31]
    }
  }
}

variable "start_poll_title" {
  type    = string
  default = "WAN-Party %s %d"
}

variable "end_poll_message" {
  type    = string
  default = "@here Wir haben einen Gewinner :trophy:! Die nächste **WAN-Party** findet am <t:%d:F> statt :calendar:. Bis dahin!"
}

variable "end_poll_schedule_expression" {
  type    = string
  default = "cron(0 20 28 * * *)"
}

variable "end_poll_schedule_flexible_time_window_mode" {
  type    = string
  default = "FLEXIBLE"
}

variable "end_poll_schedule_flexible_time_window_in_minutes" {
  type    = number
  default = 30
}

variable "end_poll_schedule_name" {
  type    = string
  default = "discord-date-decider-end-poll"
}

variable "end_poll_title" {
  type    = string
  default = "WAN-Party %s %d"
}

variable "locale" {
  type    = string
  default = "de_DE"
}

variable "time_zone" {
  type    = string
  default = "Europe/Berlin"
}
