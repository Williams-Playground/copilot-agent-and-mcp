# Setup Steps (Option A)

- Enable GitHub Advanced Security and Code Scanning with the CodeQL extended queries:
  - Go to the `Settings` tab of your repository
  - Click on `Advanced Security` in the left menu
  - Enable `GitHub Advanced Security`
  - Click `Set up` CodeQL analysis
  - Choose `Default` configuration
  - In the popup, click on `Edit`
  - For the `Query suite`, select `Extended`
  - Click on `Enable CodeQL`
- Wait for the first CodeQL analysis to be completed and a vulnerability to be detected
- Create a Personal Access Token (fine-grained) with: `Read` access to `code`, `issues`, `metadata`, and `security events`.

# Setup Steps (Option B)
- https://learn.microsoft.com/en-us/azure/developer/azure-mcp-server/how-to/github-copilot-coding-agent

# Security Alert Remediation (Option A)

We'll use a security alert to demonstrate Copilot Cloud Agent's capabilities with MCP:

1. Go to your newly created repository on GitHub.com
2. Open Copilot Chat and ask

```prompt
Create an issue to fix the security alert:
- Title: `Fix alert <alert title>`
- Body: `Fix <link-to-the-vulnerability-found>`
```

# Azure Configuration (Option B)

```prompt
- Title: Add terraform configuration to deploy this to Azure
- Body:
## Description
- Use the Azure Verified Modules https://azure.github.io/Azure-Verified-Modules/indexes/terraform/tf-pattern-modules/ to write terraform to deploy the frontend and backend of this application
- You must also create separate github actions pipelines after creating the terraform

## Requirements
- Always prioritize official HashiCorp provider modules over personal forks.
- Always generate an explicit `required_providers` block with exact versions.
- Enforce backend definitions inside a `terraform` block.
- Must be in the eastus2 region
- Must use app services with private networking
- Keep the code consise and secure
- Make sure each configuration has tests written with terraform test and an automated pipeline is configured to run the tests
```

3. Assign the issue to Copilot.

# Facilitator Notes

1. Show the :eyes: emoji reaction to the issue.
2. Show the PR and the content of the body.
3. Open the Actions tab in the repository and find the workflow that was created.
4. Show the Copilot Cloud Agent timeline: you should be able to see a step where Copilot Agent is using the GitHub MCP server to get information about the security alert.
5. Explain the setup workflow.
6. Explain the custom instructions.
7. It can take some time (~10 minutes) for Copilot Agent to process the request and create the PR, so be patient. It could be a good time to ask participants if they have any questions.
8. Show the PR and the content of the body.
9. Show the Copilot Cloud Agent timeline.
10. Show the result of the PR.
11. Copilot might not give the correct answer the first time, so you can review the PR, add comments and ask Copilot to make changes. This will demonstrate how Copilot Agent can iterate on feedback and improve the solution.

