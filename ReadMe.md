## Step 1: Register GitHub as an OIDC Identity Provider in AWS

By registering GitHub as an Identity Provider, you tell AWS to trust tokens issued by GitHub Actions.

1. Log in to your **AWS Management Console**.
2. Search for and navigate to the **IAM (Identity and Access Management)** service.
3. In the left navigation pane, click **Identity providers**, then click **Add provider**.
4. Configure the provider details:
   - **Provider type**: Select **OpenID Connect**.
   - **Provider URL**: Enter `https://token.actions.githubusercontent.com` and click **Get thumbprint**.
   - **Audience**: Enter `sts.amazonaws.com`.
5. Click **Add provider**.

---

## Step 2: Create the IAM Role for GitHub Actions

Next, you will create an IAM Role that GitHub Actions can assume using the OIDC provider.

1. In the IAM console, click **Roles** in the left navigation pane, then click **Create role**.
2. Choose **Web identity** as the trusted entity type.
3. Configure the following:
   - **Identity provider**: Select `token.actions.githubusercontent.com`.
   - **Audience**: Select `sts.amazonaws.com`.
   - *(Optional)* Fill in your GitHub organization and repository names to auto-generate the trust policy, or proceed to click **Next** to customize it manually.
4. On the **Add permissions** page, select the following policies (required for Terraform to provision resources):
   - **AmazonEC2FullAccess** (needed to create EC2, Security Groups, Subnets, etc.)
   - **AmazonVPCFullAccess** (needed to create the Custom VPC, Internet Gateway, and Route Tables)
   - *Note: In production environments, we recommend a custom least-privilege IAM policy.*
5. Click **Next**.
6. Under **Role details**:
   - **Role name**: Enter `github-actions-ec2-deployer`.
   - **Description**: Enter `Role for GitHub Actions to deploy EC2 using Terraform`.
7. Click **Create role**.
8. After creation, click on your new role `github-actions-ec2-deployer` to view its details.
9. Go to the **Trust relationships** tab and click **Edit trust policy**.
10. Update the trust policy JSON, replacing `<YOUR_AWS_ACCOUNT_ID>`, `<YOUR_GITHUB_ORG_OR_USERNAME>`, and `<YOUR_GITHUB_REPO_NAME>` with your actual values:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::<YOUR_AWS_ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:<YOUR_GITHUB_ORG_OR_USERNAME>/<YOUR_GITHUB_REPO_NAME>:*"
        }
      }
    }
  ]
}
```
11. Click **Update policy**. Copy the **ARN** of this role (e.g., `arn:aws:iam::123456789012:role/github-actions-ec2-deployer`). You will need it for GitHub.


## Step 4: Configure GitHub Secrets

1. Create a new repository on GitHub (e.g., matching the `<YOUR_GITHUB_REPO_NAME>` you specified in the trust policy).
2. Navigate to your repository on GitHub.
3. Click **Settings** -> **Secrets and variables** -> **Actions**.
4. In the **Secrets** tab, click **New repository secret**:
   - **Name**: `AWS_ROLE_ARN`
   - **Value**: Enter the ARN of the IAM role you copied in Step 2 (e.g., `arn:aws:iam::123456789012:role/github-actions-ec2-deployer`).
5. In the **Variables** tab, click **New repository variable**:
   - **Name**: `AWS_REGION`
   - **Value**: Enter your target region (e.g., `us-east-1`).

---