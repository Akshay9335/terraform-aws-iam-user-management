# Terraform AWS IAM User Management

A small Terraform project I built while learning Infrastructure as Code. It creates AWS IAM users from a YAML file and attaches AWS managed policies to them automatically, instead of creating every user manually from the AWS Console.

## What this project does

- Reads users and their policies from `user.yaml`
- Creates IAM users using Terraform
- Creates a login profile for each user
- Attaches the required AWS managed policies to each user

To add a new user, I only need to update `user.yaml` and run Terraform again.

## Example users in this project

| User | Policies attached |
|---|---|
| ram | AmazonEC2FullAccess, AmazonS3FullAccess |
| shyam | AdministratorAccess |
| rishi | AmazonDynamoDBFullAccess, AmazonS3FullAccess |

These are test users created for learning. In a real environment, policies should follow the principle of least privilege, and MFA should be enabled for console access.

## Terraform concepts used

- `yamldecode()` and `file()` to read the YAML file
- `locals` to store processed data
- `for_each` to create multiple users and policy attachments
- `flatten()` and for expressions to convert user-policy data into user-role pairs
- `aws_iam_user` resource
- `aws_iam_user_login_profile` resource
- `aws_iam_user_policy_attachment` resource
- AWS provider configured for `ap-south-1` region

## How it works

1. `user.yaml` contains the list of users and the policies for each user.
2. Terraform reads the YAML file using `yamldecode(file("./user.yaml"))`.
3. The user and policy data is converted into user-role pairs using `flatten()` and for expressions.
4. Terraform creates each IAM user and login profile.
5. Terraform attaches each policy to the correct user.

## Project files

```text
.
├── main.tf
├── user.yaml
├── .gitignore
└── images/
```

## How to run

> Make sure AWS CLI is configured with your own credentials before running this. Never commit AWS access keys, `.env` files, or Terraform state files to GitHub.

```bash
terraform init
terraform plan
terraform apply
```

To remove the test users and policies created by this project:

```bash
terraform destroy
```

## Screenshots

### user.yaml

![user.yaml](images/1-user-yaml.jpg)

### Reading YAML data in Terraform

![Terraform locals](images/2-main-tf-locals.jpg)

### IAM user and policy resources

![Terraform IAM resources](images/3-main-tf-resources.jpg)

### Terraform apply output

![Terraform apply output](images/4-terraform-apply.jpg)

### IAM users created in AWS

![IAM users](images/5-iam-users.jpg)

### Policies attached to a user

![IAM user permissions](images/6-ram-permissions.jpg)

## What I learned

This project helped me understand how Terraform can automate repetitive AWS tasks. Instead of doing the same steps again and again in the console, I can define users in one file and let Terraform create and manage them.

I am still learning Terraform step by step and building small projects to practise.
