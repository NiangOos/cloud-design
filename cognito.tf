resource "aws_cognito_user_pool" "cloud_design_pool" {
  name = "cloud-design-user-pool"

  auto_verified_attributes = ["email"]

  username_attributes = ["email"]

  password_policy {
    minimum_length    = 8
    require_numbers   = true
    require_uppercase = true
    require_lowercase = true
    require_symbols   = false
  }

  account_recovery_setting {
    recovery_mechanism {
      priority = 1
      name     = "verified_email"
    }
  }

  verification_message_template {
    default_email_option = "CONFIRM_WITH_CODE"
    email_subject        = "Account Confirmation"
    email_message        = "Your confirmation code is {####}"
  }

  schema {
    attribute_data_type      = "String"
    developer_only_attribute = false
    mutable                  = true
    name                     = "email"
    # required                 = true

    string_attribute_constraints {
      min_length = 1
      max_length = 256
    }
  }
}

resource "aws_cognito_user_pool_client" "cloud_design_client" {
  name            = "cloud-design-client"
  user_pool_id    = aws_cognito_user_pool.cloud_design_pool.id
  generate_secret = false

  #   allowed_oauth_flows_user_pool_client = true
  #   allowed_oauth_flows                  = ["code"]
  #   allowed_oauth_scopes                 = ["openid", "email"]
  #   callback_urls                        = ["https://example.com/callback"]
  #   logout_urls                          = ["https://example.com/logout"]
  #   supported_identity_providers         = ["COGNITO"]

  refresh_token_validity        = 90
  prevent_user_existence_errors = "ENABLED"
  explicit_auth_flows = [
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_ADMIN_USER_PASSWORD_AUTH"
  ]
}

resource "aws_cognito_user_pool_domain" "cognito_domain" {
    domain      = "cloud-design-domain"
    user_pool_id = aws_cognito_user_pool.cloud_design_pool.id
}