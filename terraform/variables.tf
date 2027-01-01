variable "scaleway_project_id" {
  type = string
}

variable "scaleway_region" {
  type    = string
  default = "nl-ams"
}

variable "scaleway_zone" {
  type    = string
  default = "nl-ams-1"
}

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

variable "function_name" {
  type    = string
  default = "discord-date-decider"
}

variable "function_namespace_name" {
  type    = string
  default = "discord-date-decider"
}

variable "function_memory_limit" {
  type    = number
  default = 256
}

variable "function_timeout" {
  type    = number
  default = 30
}

variable "start_poll_message" {
  type    = string
  default = "@here :wave: Huhu! Ich habe gerade eine neue **Umfrage** für die nächste **WAN-Party** im **%s** gepostet :calendar:. Schaut mal rein und stimmt ab! :eyes:"
}

variable "start_poll_schedules" {
  type = map(object({
    name                = string
    schedule_expression = string
    duration_hours      = number
    additional_days     = list(number)
    excluded_days       = list(number)
  }))
  default = {
    months_31 = {
      name                = "start-poll-31-day-months"
      schedule_expression = "0 17 15 1,3,5,7,8,10,12 *"
      duration_hours      = 384
      additional_days     = []
      excluded_days       = []
    }
    months_30 = {
      name                = "start-poll-30-day-months"
      schedule_expression = "0 17 15 4,6,9 *"
      duration_hours      = 360
      additional_days     = []
      excluded_days       = []
    }
    february = {
      name                = "start-poll-february"
      schedule_expression = "0 17 15 2 *"
      duration_hours      = 312
      additional_days     = []
      excluded_days       = []
    }
    november = {
      name                = "start-poll-november"
      schedule_expression = "0 17 15 11 *"
      duration_hours      = 360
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
  default = "@here Der Termin steht fest: Die **nächste WAN-Party** findet am <t:%d:F> statt :calendar:. Bis dahin!"
}

variable "end_poll_schedules" {
  type = map(object({
    name                = string
    schedule_expression = string
  }))
  default = {
    months_31 = {
      name                = "end-poll-31-day-months"
      schedule_expression = "15 17 31 1,3,5,7,8,10,12 *"
    }
    months_30 = {
      name                = "end-poll-30-day-months"
      schedule_expression = "15 17 30 4,6,9 *"
    }
    february = {
      name                = "end-poll-february"
      schedule_expression = "15 17 28 2 *"
    }
    november = {
      name                = "end-poll-november"
      schedule_expression = "15 17 30 11 *"
    }
  }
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
