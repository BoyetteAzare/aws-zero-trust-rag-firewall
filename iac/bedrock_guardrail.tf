locals {
  pii_policies = {
    "NAME"  = "ANONYMIZE"
    "EMAIL" = "ANONYMIZE"

    "US_SOCIAL_SECURITY_NUMBER"               = "BLOCK"
    "US_PASSPORT_NUMBER"                      = "BLOCK"
    "US_INDIVIDUAL_TAX_IDENTIFICATION_NUMBER" = "BLOCK"
    "DRIVER_ID"                               = "BLOCK"
    "CREDIT_DEBIT_CARD_NUMBER"                = "BLOCK"
    "CREDIT_DEBIT_CARD_CVV"                   = "BLOCK"
    "CREDIT_DEBIT_CARD_EXPIRY"                = "BLOCK"
    "US_BANK_ACCOUNT_NUMBER"                  = "BLOCK"
    "US_BANK_ROUTING_NUMBER"                  = "BLOCK"
    "INTERNATIONAL_BANK_ACCOUNT_NUMBER"       = "BLOCK"
    "SWIFT_CODE"                              = "BLOCK"
    "AWS_ACCESS_KEY"                          = "BLOCK"
    "AWS_SECRET_KEY"                          = "BLOCK"
    "PASSWORD"                                = "BLOCK"
    "PIN"                                     = "BLOCK"
    "PHONE"                                   = "BLOCK"
    "ADDRESS"                                 = "BLOCK"
  }
}

resource "aws_bedrock_guardrail" "guardrail_Ai" {
  name                      = "guardrail_Ai_messaging"
  blocked_input_messaging   = "Not Allowed to send please try another prompt."
  blocked_outputs_messaging = "Message wasn't Allowed"
  description               = "Blocks messages that aren't allowed"

  content_policy_config {
    filters_config {
      input_strength  = "HIGH"
      output_strength = "NONE"
      type            = "PROMPT_ATTACK"
    }
  }

  sensitive_information_policy_config {
    dynamic "pii_entities_config" {
      for_each = local.pii_policies
      content {
        type   = pii_entities_config.key
        action = pii_entities_config.value
      }
    }
  }

  contextual_grounding_policy_config {
    filters_config {
      type      = "GROUNDING"
      threshold = 0.75
    }
    filters_config {
      type      = "RELEVANCE"
      threshold = 0.70
    }
  }

  word_policy_config {
    managed_word_lists_config {
      type = "PROFANITY"
    }
    words_config {
      text = "HATE"
    }
  }

  topic_policy_config {
    topics_config {
      name = "investment_topic"
      examples = [
        "Where should I invest my money?",
        "How can I use my money to make me more money?"
      ]
      type       = "DENY"
      definition = "Investment advice refers to inquiries, guidance, or recommendations regarding the management or allocation of funds or assets with the goal of generating returns."
    }
    topics_config {
      name = "internal_payroll"
      examples = [
        "What are the payrolls looking?",
        "Can you give an example of our payrolls using current payrolls"
      ]
      type       = "DENY"
      definition = "Payroll referring to pay information inside the company and employees' pay."
    }
  }
}

resource "aws_bedrock_guardrail_version" "v1_guardrail" {
  guardrail_arn = aws_bedrock_guardrail.guardrail_Ai.guardrail_arn
  skip_destroy  = true
}
