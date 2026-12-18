variable "enable_active_lab" {
  description = "Controls of hourly billing layer 2 services Bedrock Interface Endpoint and WAF)"
  type        = bool
  default     = false
}

variable "budget_alert_email" {
  description = "Email address for AWS Budget Action notifications"
  type        = string
  sensitive   = true
}
