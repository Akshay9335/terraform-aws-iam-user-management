terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "ap-south-1"
}

locals {
  data = yamldecode(file("./user.yaml")).users

  user_role_pair = flatten([for user in local.data : [for role in user.roles : {
    name  = user.name
    roles = role
  }]])
}

output "output" {
  value = local.user_role_pair
}

// creating user
resource "aws_iam_user" "iam_user" {
  for_each = toset(local.data[*].name)
  name     = each.value
}

resource "aws_iam_user_login_profile" "login_profile" {
  for_each        = aws_iam_user.iam_user
  user            = each.value.name
  password_length = 15

  lifecycle {
    ignore_changes = [
      password_length,
      password_reset_required,
      pgp_key,
    ]
  }
}

// attaching policies
resource "aws_iam_user_policy_attachment" "user_policy_attachment" {
  for_each = { for pair in local.user_role_pair : "${pair.name}-${pair.roles}" => pair }

  user       = aws_iam_user.iam_user[each.value.name].name
  policy_arn = "arn:aws:iam::aws:policy/${each.value.roles}"
}
