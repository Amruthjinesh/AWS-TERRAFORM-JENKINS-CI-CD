## AWS Terraform Jenkins CI/CD
# A push to GitHub makes Jenkins build a new AWS server with Terraform, deploy a status dashboard on it with Docker Compose, and check that it works. One typed word destroys it again.
# What it does
1.  I push code to this repo.
2.  A GitHub webhook starts a Jenkins job.
3.  Jenkins runs Terraform on a deploy agent and plans the change.
4.  I approve the plan.
5.  Terraform builds a security group and a t3.micro EC2 server in London (eu-west-2). The server installs Docker by itself on first start.
6.  Jenkins logs in over SSH, copies the dashboard app and starts it with Docker Compose.
7.  Jenkins checks that the dashboard answers.
Architecture
GitHub  --webhook-->  Jenkins controller
                           |
                           v
                      Deploy agent (runs Terraform)
                           |
                           v
                  New EC2 app server (Docker)
                  Flask dashboard + Postgres 16
                           ^
                           |
         checks Jenkins (login page) and deploy agent (SSH)
Everything runs in one VPC and talks over private IPs.
Pipeline stages
Stage	What it does
Init	Sets up Terraform
Validate	Checks the code is valid
Plan	Shows what will change
Apply	Waits for my approval, then builds the server
Deploy	Copies the app over SSH and runs Docker Compose
Health Check	Asks the dashboard if it answers
Destroy	Deletes everything, only if I type DESTROY
The dashboard
A small Flask app with a Postgres database. It checks two servers every 30 seconds:
• Jenkins: opens the login page and needs a 200 reply.
• Deploy agent: connects on port 22 and needs a reply that starts with SSH-.
The first version said a server was up even when it sent an error back. I fixed that, and tested it by stopping Jenkins. The dashboard showed it as down, then up again after the restart.
Safety choices
• No secrets in GitHub. The SSH key and database password are Jenkins credentials.
• Terraform uses an EC2 role limited to resources tagged Project=capstone in eu-west-2. No access keys.
• The server accepts SSH only from the deploy agent and the dashboard only from inside the VPC.
• Destroy needs a typed confirmation word. A wrong word deletes nothing.
• Only one build can run at a time.
• Terraform state stays on the deploy agent and is kept out of GitHub.
How to use it
Build: push to main, wait for the Approve step, approve, then watch the Health Check say the dashboard is up.
Destroy: open the job, click Build with Parameters, set ACTION to destroy, type DESTROY, then Build.
Screenshots
Add your pictures here:
• Jenkins log with Apply complete
• EC2 showing capstone-app running
• Dashboard with Jenkins and Deploy both up
• Dashboard showing a DOWN row
• The Wrong word, nothing deleted line
• Destroy complete
What I learned
• How Terraform plan, apply and state fit together.
• Why a health check must test the reply, not just the connection.
• How a pipeline can build and delete real servers safely.
• How to debug stuck builds and folder locks in Jenkins.
Known limits and next steps
• The Approve button in the Jenkins console does not respond in my browser, so I approve through the Script Console.
• Port 8080 on the Jenkins controller still needs to be restricted.
• A phone alert for approvals.
• Kubernetes as a later version.
