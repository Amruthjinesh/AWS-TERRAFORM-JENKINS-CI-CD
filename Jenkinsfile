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
