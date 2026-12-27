# AWS Terraform Jenkins CI/CD

A push to GitHub triggers Jenkins to provision a new AWS server using Terraform, deploy a status dashboard using Docker Compose, and verify that everything works. A single typed word safely destroys the infrastructure.

## 🚀 What It Does

1. Push code to this GitHub repository.
2. A GitHub webhook triggers a Jenkins pipeline.
3. Jenkins runs Terraform on a dedicated deploy agent and generates an execution plan.
4. I review and approve the Terraform plan.
5. Terraform provisions a Security Group and a `t3.micro` EC2 instance in London (`eu-west-2`).
6. The EC2 instance automatically installs Docker during its first boot.
7. Jenkins connects over SSH, copies the dashboard application, and starts it using Docker Compose.
8. Jenkins performs a health check to verify that the dashboard is responding.

## 🏗️ Architecture

```text
                  GitHub
                     |
                  Webhook
                     |
                     v
              Jenkins Controller
                     |
                     v
                Deploy Agent
              (Runs Terraform)
                     |
                     v
              AWS EC2 App Server
                 (Docker)
                     |
              -----------------
              |               |
              v               v
          Flask App       PostgreSQL 16
              |
              v
        Status Dashboard

Health Monitoring:
  Jenkins Controller <--- Dashboard
  Deploy Agent       <--- Dashboard
```

All infrastructure runs inside a single VPC and communicates using private IP addresses.

## ⚙️ Pipeline Stages

| Stage | Description |
|---|---|
| **Init** | Initializes the Terraform working directory. |
| **Validate** | Checks Terraform configuration for errors. |
| **Plan** | Generates and displays the infrastructure changes. |
| **Apply** | Waits for manual approval before provisioning AWS resources. |
| **Deploy** | Connects through SSH, copies the application, and starts Docker Compose. |
| **Health Check** | Verifies that the dashboard is responding correctly. |
| **Destroy** | Deletes the infrastructure only after typed confirmation. |

## 📊 The Status Dashboard

The project includes a Flask application backed by PostgreSQL 16.

It monitors two services every 30 seconds:

| Service | Check Method | Expected Response |
|---|---|---|
| Jenkins Controller | HTTP request to login page | HTTP 200 |
| Deploy Agent | SSH connection on port 22 | Response starting with `SSH-` |

### Health Check Improvement

The initial version marked a server as UP whenever a connection was established, even if the server returned an error.

I fixed this by validating the actual response rather than checking connectivity alone.

**Test performed:**
- Stopped the Jenkins service.
- Verified that the dashboard displayed Jenkins as DOWN.
- Restarted Jenkins.
- Verified that the dashboard displayed Jenkins as UP again.

## 🔐 Security and Safety

Security and controlled infrastructure management were important design considerations.

- **No hardcoded secrets:** SSH keys and database passwords are stored in Jenkins Credentials.
- **IAM roles:** Terraform uses an EC2 IAM role with permissions restricted to resources tagged `Project=capstone` in `eu-west-2`.
- **No AWS access keys:** Uses IAM role-based authentication.
- **Restricted SSH:** The application server accepts SSH connections only from the deploy agent.
- **Private access:** The dashboard is accessible only from within the VPC.
- **Protected destruction:** Infrastructure deletion requires the exact confirmation word `DESTROY`.
- **Invalid confirmation:** Entering an incorrect word prevents deletion.
- **Build concurrency:** Only one pipeline build can run at a time.
- **Terraform state protection:** State is stored on the deploy agent and excluded from GitHub.

## 🛠️ How to Use

### Deploy Infrastructure

1. Push your changes to the `main` branch.
2. Wait for the Jenkins pipeline to start.
3. Review the Terraform execution plan.
4. Approve the Apply stage.
5. Wait for deployment and health checks to complete.
6. Verify that the dashboard reports both services as UP.

### Destroy Infrastructure

1. Open the Jenkins job.
2. Select **Build with Parameters**.
3. Set
