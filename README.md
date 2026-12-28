# AWS Terraform Jenkins CI/CD

A GitHub push triggers Jenkins to provision AWS infrastructure using Terraform, deploy my Flask-based Status Dashboard using Docker Compose, and verify that the services are working. Infrastructure creation requires manual approval, and destruction requires a typed confirmation word.

## 🚀 What It Does

1. Push code to the GitHub repository.
2. A GitHub webhook triggers the Jenkins pipeline.
3. Jenkins runs Terraform on a dedicated deploy agent.
4. Terraform initializes, validates, and generates an execution plan.
5. I review and approve the plan.
6. Terraform creates a Security Group and a `t3.micro` EC2 instance in London (`eu-west-2`).
7. The EC2 instance automatically installs Docker during its first boot.
8. Jenkins connects through SSH, copies the dashboard application, and starts it using Docker Compose.
9. Jenkins verifies that the dashboard responds successfully.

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
                 AWS EC2 Server
                     (Docker)
                        |
                 Docker Compose
                        |
                -----------------
                |               |
                v               v
             Flask App      PostgreSQL 16
                |
                v
          Status Dashboard

          Health Monitoring
          -----------------
          Jenkins Controller
          Deploy Agent
```

All infrastructure runs inside a single VPC and communicates using private IP addresses.

## ⚙️ Jenkins Pipeline Stages

| Stage | Description |
|---|---|
| **Init** | Initializes the Terraform working directory. |
| **Validate** | Validates Terraform configuration. |
| **Plan** | Generates and displays infrastructure changes. |
| **Apply** | Waits for manual approval before creating AWS resources. |
| **Deploy** | Connects through SSH, copies the application, and starts Docker Compose. |
| **Health Check** | Checks whether the dashboard is responding correctly. |
| **Destroy** | Deletes infrastructure only after typed confirmation. |

## 📊 Status Dashboard

The pipeline deploys my separate Flask-based Status Dashboard project.

It uses Python 3.12, Flask, PostgreSQL 16, Docker, and Docker Compose.

The dashboard monitors two services every 30 seconds:

| Service | Check Method | Expected Response |
|---|---|---|
| Jenkins Controller | HTTP request to login page | HTTP 200 |
| Deploy Agent | SSH connection on port 22 | Response starting with `SSH-` |

### Dashboard Features

- Live UP/DOWN status for monitored services.
- Green and red status indicators.
- PostgreSQL database to store monitoring results.
- History table showing the last 10 checks.
- Automatic page refresh every 30 seconds.
- Docker Compose with separate application and database services.
- Persistent PostgreSQL storage using a Docker volume.
- PostgreSQL health check using `pg_isready`.
- Application startup waits until PostgreSQL is healthy.

### Health Check Improvement

The initial version marked a server as UP whenever a connection was established, even if the server returned an error.

I improved the health-check logic to validate the actual response.

**Testing performed:**

1. Stopped the Jenkins service.
2. Verified that the dashboard displayed Jenkins as DOWN.
3. Restarted Jenkins.
4. Verified that the dashboard displayed Jenkins as UP again.

## 🔐 Security and Safety

- **No hardcoded secrets:** SSH keys and database passwords are stored in Jenkins Credentials.
- **IAM role:** Terraform uses an EC2 IAM role. Changes and deletes are limited to resources tagged `Project=capstone` in `eu-west-2`.
- **No AWS access keys:** Uses IAM role-based authentication.
- **Restricted SSH:** The application server accepts SSH connections only from the deploy agent.
- **Private networking:** The dashboard is accessible only from inside the VPC.
- **Protected destruction:** Infrastructure deletion requires the exact confirmation word `DESTROY`.
- **Invalid confirmation:** An incorrect confirmation prevents deletion.
- **Build concurrency:** Only one pipeline build can run at a time.
- **Terraform state:** Stored on the deploy agent and excluded from GitHub.

## 🛠️ How to Use

### Deploy Infrastructure

1. Push changes to the `main` branch.
2. Wait for the Jenkins pipeline to start.
3. Review the Terraform execution plan.
4. Approve the Apply stage.
5. Wait for deployment and health checks to complete.
6. Verify that the dashboard reports both services as UP.

### Destroy Infrastructure

1. Open the Jenkins job.
2. Select **Build with Parameters**.
3. Set `ACTION` to `destroy`.
4. Enter `DESTROY` in the confirmation parameter.
5. Start the build.

The pipeline deletes infrastructure only when the confirmation matches.

## 📸 Project Screenshots

### Terraform apply complete

![Terraform apply complete](screenshots/apply-complete.png)

### EC2 instances running

![EC2 instances running](screenshots/ec2-running.png)

### Dashboard: Jenkins and Deploy Agent UP

![Dashboard: Jenkins and Deploy Agent UP](screenshots/dashboard-both-up.png)

### Dashboard: Jenkins UP

![Dashboard: Jenkins UP](screenshots/dashboard-up.png)

### Dashboard: DOWN detected, then UP again

![Dashboard: DOWN detected, then UP again](screenshots/dashboard-down.png)

### Safety check: wrong word, nothing deleted

![Safety check: wrong word, nothing deleted](screenshots/wrong-word.png)

### Destroy complete

![Destroy complete](screenshots/destroy-complete.png)

## 📚 What I Learned

- Understanding Terraform Plan, Apply, and State.
- Provisioning AWS infrastructure using Terraform and IAM roles.
- Integrating GitHub webhooks with Jenkins pipelines.
- Automating deployments using SSH and Docker Compose.
- Deploying Flask applications with PostgreSQL.
- Implementing health checks that validate actual service responses.
- Managing infrastructure creation and destruction through CI/CD.
- Troubleshooting Jenkins builds and workspace folder locks.

## 🔧 Known Limitations and Future Improvements

- The Jenkins console approval button does not respond in my browser, so I currently approve through the Script Console.
- Port `8080` on the Jenkins controller still needs to be restricted.
- The webhook URL must be updated when the Jenkins public IP changes.
- SSH host key checking is turned off during deploy.
- Add phone notifications for approval requests.
- Explore Kubernetes integration in a future version.
- trial

## 🧰 Technologies Used

| Category | Technologies |
|---|---|
| Cloud | AWS EC2, VPC, IAM, Security Groups |
| Infrastructure as Code | Terraform |
| CI/CD | Jenkins |
| Version Control | Git, GitHub |
| Containers | Docker, Docker Compose |
| Application | Python 3.12, Flask |
| Database | PostgreSQL 16 |
| Operating System | Ubuntu Linux |
| Networking | SSH, HTTP, Private IP Networking |
