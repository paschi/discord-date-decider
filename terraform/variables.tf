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

variable "start_poll_duration_hours" {
  type    = number
  default = 312
}

variable "start_poll_message" {
  type    = string
  default = "@here :wave: Huhu! Ich habe gerade eine neue **Umfrage** für die nächste **WAN-Party** im **%s** gepostet :calendar:. Schaut mal rein und stimmt ab! :eyes:"
}

variable "start_poll_schedules" {
  type = map(object({
    schedule_expression = string
    additional_days     = list(number)
    excluded_days       = list(number)
  }))
  default = {
    regular = {
      schedule_expression = "0 17 15 1,2,3,4,5,6,7,8,9,10,12 *"
      additional_days     = []
      excluded_days       = []
    }
    december = {
      schedule_expression = "0 17 15 11 *"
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

variable "end_poll_schedule_expression" {
  type    = string
  default = "0 19 28 * *"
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
