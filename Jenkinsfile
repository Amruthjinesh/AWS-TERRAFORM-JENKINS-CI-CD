pipeline {
  agent { label 'deployagent' }
  options { disableConcurrentBuilds() }

  parameters {
    choice(name: 'ACTION', choices: ['apply', 'destroy'], description: 'What to do')
    string(name: 'CONFIRM', defaultValue: '', description: 'Type DESTROY to delete')
  }

  stages {
    stage('Init') {
      steps { sh 'terraform init -input=false' }
    }
    stage('Validate') {
      steps { sh 'terraform validate' }
    }
    stage('Plan') {
      when { expression { params.ACTION != 'destroy' } }
      steps { sh 'terraform plan -input=false -out=tfplan' }
    }
    stage('Apply') {
      when { expression { params.ACTION != 'destroy' } }
      steps {
        input message: 'Build this in AWS?', ok: 'Approve'
        sh 'terraform apply -input=false tfplan'
      }
    }
    stage('Deploy') {
      when { expression { params.ACTION != 'destroy' } }
      steps {
        withCredentials([
          sshUserPrivateKey(credentialsId: 'capstone-ssh', keyFileVariable: 'KEY'),
          string(credentialsId: 'capstone-db-password', variable: 'DB_PASSWORD')
        ]) {
          sh '''
            set +x
            IP=$(terraform output -raw app_private_ip)
            run() { ssh -i "$KEY" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5 ubuntu@$IP "$@"; }

            echo "Waiting for the server..."
            for i in $(seq 1 30); do run true && break; sleep 10; done
            run 'cloud-init status --wait || true'
            run 'docker compose version'

            echo "Copying the app..."
            run 'rm -rf status-dashboard && git clone -q --depth 1 -b capstone-branch https://github.com/Amruthjinesh/status-dashboard.git'
            printf 'DB_PASSWORD=%s\\nTARGETS=%s\\n' "$DB_PASSWORD" 'jenkins=http://172.31.43.232:8080/login,deploy=ssh://172.31.35.213' | run 'umask 077; cat > status-app.env'

            echo "Starting the app..."
            run 'cd status-dashboard && docker compose --env-file /home/ubuntu/status-app.env up -d --build'
          '''
        }
      }
    }
    stage('Health Check') {
      when { expression { params.ACTION != 'destroy' } }
      steps {
        sh '''
          IP=$(terraform output -raw app_private_ip)
          for i in $(seq 1 30); do
            curl -fsS http://$IP:5000 > /dev/null && echo "Dashboard is UP" && exit 0
            sleep 5
          done
          echo "Dashboard did not answer"; exit 1
        '''
      }
    }
    stage('Destroy') {
      when { expression { params.ACTION == 'destroy' } }
      steps {
        script {
          if (params.CONFIRM != 'DESTROY') {
            error 'Wrong word. Nothing deleted.'
          }
        }
        sh 'terraform destroy -input=false -auto-approve'
      }
    }
  }
}
