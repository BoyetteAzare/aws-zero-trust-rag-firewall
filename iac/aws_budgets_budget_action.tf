resource "aws_iam_role" "lambda_exec" {
  name = "Lab-RAG-Lambda-ExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "budget_deny_lambda" {
  name        = "budget_action_policy"
  description = "Explicitly denies Bedrock actions on the Lambda role when spend hits $5"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyWhenOverBudget"
        Effect   = "Deny"
        Action   = ["bedrock:*"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role" "budgets_action_role" {
  name = "Budgets-Action-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "budgets.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "budgets_action_perms" {
  name = "AllowAttachDenyToLambdaOnly"
  role = aws_iam_role.budgets_action_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy"
        ]
        Resource = aws_iam_role.lambda_exec.arn
      }
    ]
  })
}



resource "aws_budgets_budget" "lab_five_dollar_cap" {
  name         = "Lab-5-Dollar-Cap"
  budget_type  = "COST"
  limit_amount = "5"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"
}




resource "aws_budgets_budget_action" "five_bucks_cap" {
  budget_name        =  aws_budgets_budget.lab_five_dollar_cap.name
  action_type        = "APPLY_IAM_POLICY"
  approval_model     = "AUTOMATIC"
  notification_type  = "ACTUAL"
  execution_role_arn = aws_iam_role.budgets_action_role.arn

  action_threshold {
    action_threshold_type  = "ABSOLUTE_VALUE"
    action_threshold_value = 5
  }

  definition {
    iam_action_definition {
      policy_arn = aws_iam_policy.budget_deny_lambda.arn
      roles      = [aws_iam_role.lambda_exec.name]
    }
  }

  subscriber {
    address           = var.budget_alert_email
    subscription_type = "EMAIL"
  }
}
