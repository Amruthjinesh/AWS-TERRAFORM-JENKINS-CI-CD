# AWS Terraform Jenkins CI/CD

A GitHub push triggers Jenkins to provision AWS infrastructure using Terraform, deploy my Flask-based Status Dashboard using Docker Compose, and verify that the services are working. Infrastructure creation requires manual approval, and destruction requires a typed confirmation word.

## 🚀 What It Does

1. Push code to the GitHub repository.
2. A GitHub webhook triggers the Jenkins pipeline.
3. Jenkins runs Terraform on a dedicated deploy agent.
4. Terraform initializes, validates, and saves an execution plan (tfplan).
5. I review and approve the plan.
6. Terraform applies that exact saved plan: a Security Group and a `t3.micro` EC2 instance in London (`eu-west-2`).
7. The EC2 instance installs Docker automatically on first boot (user_data).
8. Jenkins connects over SSH, copies the dashboard app, and starts it with Docker Compose.
9. Jenkins checks that the dashboard answers, and fails the build if it does not.

## 🏗 Architecture

    GitHub --webhook--> Jenkins Controller --> Deploy Agent (runs Terraform)
                                                    |
                                                    v
                                          AWS EC2 (Docker Compose)
                                           |                |
                                       Flask app      PostgreSQL 16
                                           |
                                    Status Dashboard (port 5000)

The controller, the deploy agent and the app server are in one VPC and talk over private IPs. The dashboard itself is public on port 5000 (see Security and Safety).

## ⚙ Jenkins Pipeline Stages

| Stage | Description |
|---|---|
| **Init** | Downloads the Terraform providers. Runs for apply and destroy. |
| **Validate** | Checks the Terraform code. Runs for apply and destroy. |
| **Plan** | Shows the changes and saves them to a file called tfplan. |
| **Apply** | Waits for approval, then runs the saved tfplan, so only what I reviewed is built. |
| **Deploy** | Waits for SSH and for first-boot setup, copies the app, writes the settings file, starts Docker Compose. |
| **Health Check** | Tries the dashboard up to 30 times, five seconds apart. Fails the build if it never answers. |
| **Destroy** | Deletes the infrastructure, only when ACTION is destroy and the typed word is exactly DESTROY. |

A `when` condition on each stage skips it when it does not belong to the chosen action. A push from GitHub uses the default action, apply, so a push can never destroy anything.

## 📊 Status Dashboard

The pipeline deploys my separate Flask-based Status Dashboard project (branch `capstone-branch`).

It uses Python 3.12, Flask, PostgreSQL 16, Docker, and Docker Compose.

The dashboard checks two services every 30 seconds:

| Service | Check Method | Counts as UP when |
|---|---|---|
| Jenkins Controller | HTTP request to the login page | HTTP 200 |
| Deploy Agent | SSH connection on port 22 | Reply starts with `SSH-` |

### Dashboard Features

- Live UP/DOWN status with green and red indicators.
- PostgreSQL database that stores the results.
- History table of the last 10 checks.
- Page refresh every 30 seconds.
- Separate app and database services in Docker Compose.
- Database data kept in a Docker volume.
- PostgreSQL health check with `pg_isready`; the app starts only after the database is healthy.

### Health Check Improvement

The first version marked a server as UP even when it answered with an error (the code caught HTTP errors and still returned UP). I changed it so only HTTP 200 counts as UP.

**Testing performed:**

1. Stopped the Jenkins service.
2. Verified that the dashboard showed Jenkins as DOWN.
3. Restarted Jenkins.
4. Verified that the dashboard showed Jenkins as UP again.

## 🔐 Security and Safety

- **No secrets in GitHub:** the SSH key and the database password are Jenkins Credentials. The Jenkinsfile holds only their names.
- **Password handling:** during Deploy the password is written over SSH to a settings file on the new server, readable only by its owner (`umask 077`). Command printing is switched off (`set +x`) so it stays out of the logs.
- **IAM role, no access keys:** Terraform uses an IAM role on the deploy agent. Changes and deletes are limited to resources tagged `Project=capstone` in `eu-west-2`.
- **Restricted SSH:** the app server accepts SSH only from the deploy agent.
- **Public dashboard, by choice:** port 5000 is open to the internet so the dashboard can be shown to others. It displays only UP/DOWN status and shows no secrets. The database is not exposed.
- **Protected destruction:** destroy needs ACTION set to destroy and the exact word `DESTROY`. A wrong word deletes nothing.
- **One build at a time:** concurrent builds are disabled.
- **Terraform state:** kept on the deploy agent and excluded from GitHub.

## 🛠 How to Use

### Deploy Infrastructure

1. Push changes to the `main` branch.
2. Wait for the Jenkins pipeline to start.
3. Review the Terraform plan.
4. Press Approve in the Apply stage.
5. Wait for Deploy and Health Check to finish.
6. Open `http://<public-ip>:5000` and check that both services are UP.

### Destroy Infrastructure

1. Open the Jenkins job and select **Build with Parameters**.
2. Set `ACTION` to `destroy`.
3. Type `DESTROY` in the confirmation box.
4. Start the build.

## 📸 Project Screenshots

### Terraform apply complete

![Terraform apply complete](screenshots/apply-complete.png)

### EC2 instances running

![EC2 instances running](screenshots/ec2-running.png)

### Dashboard: Jenkins and Deploy Agent UP

![Dashboard: Jenkins and Deploy Agent UP](screenshots/dashboard-both-up.png)

### Dashboard: public access from my browser

![Dashboard opened on the public IP](screenshots/dashboard-public.png)

### Dashboard: DOWN detected, then UP again

![Dashboard: DOWN detected, then UP again](screenshots/dashboard-down.png)

### Safety check: wrong word, nothing deleted

![Safety check: wrong word, nothing deleted](screenshots/wrong-word.png)

### Destroy complete

![Destroy complete](screenshots/destroy-complete.png)

## 📚 What I Learned

- How Terraform plan, apply and state fit together, and why apply runs a saved plan.
- Building AWS infrastructure with Terraform and an IAM role.
- Connecting GitHub webhooks to Jenkins pipelines.
- Deploying over SSH and Docker Compose, including waiting for first-boot setup.
- Keeping secrets in Jenkins Credentials instead of code.
- Writing health checks that test the real response, not just a connection.
- Using `when` conditions so one Jenkinsfile can both build and destroy.
- Debugging: the Jenkins Approve button failed because a private IP was saved in the Jenkins URL setting.

## 🔧 Known Limitations and Future Improvements

- Port `8080` on the Jenkins controller is open on purpose for this study project; I would restrict it to my own IP in real use.
- Port `5000` on the app server is open to the internet for demos; I would restrict it or put Nginx in front for real use.
- The Jenkins URL and the webhook must be updated when the controller's public IP changes.
- SSH host key checking is turned off during Deploy.
- Planned: a clean address with no port (app on port 80, or Nginx as a reverse proxy).
- Planned: phone notifications for approval requests.
- Planned: Kubernetes version of the deployment.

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
| Networking | SSH, HTTP, Private and Public IP Networking |
