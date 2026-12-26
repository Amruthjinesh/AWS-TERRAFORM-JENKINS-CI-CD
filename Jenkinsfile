pipeline {
  agent { label 'deployagent' }

  stages {
    stage('Init') {
      steps { sh 'terraform init -input=false' }
    }
    stage('Validate') {
      steps { sh 'terraform validate' }
    }
    stage('Plan') {
      steps { sh 'terraform plan -input=false' }
    }
  }
}
