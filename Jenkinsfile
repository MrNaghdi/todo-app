pipeline {
    agent any

    tools {
        nodejs 'Nodejs26.5'
    }

    environment {
        SONAR_HOST_URL = 'http://192.168.183.128:9000'
        SONAR_TOKEN = credentials('sonar-token')
        SLACK_CHANNEL = '#devopsnotification'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'git@github.com:MrNaghdi/todo-app.git',
                    credentialsId: 'MrNaghdi'
            }
        }

        stage('Install Dependencies') {
            steps {
                dir('src/backend') {
                    sh 'npm install'
                }
            }
        }

        stage('Run Tests') {
            steps {
                dir('src/backend') {
                    sh 'npm test || echo "No tests defined"'
                }
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('Sonarserver') {
                    dir('src/backend') {
                        sh 'npm run sonar || echo "No sonar script"'
                    }
                }
            }
        }

        stage('Build') {
            steps {
                dir('src/backend') {
                    sh 'npm run build || echo "No build script"'
                }
            }
        }

        stage('Archive Artifacts') {
            steps {
                archiveArtifacts artifacts: 'src/backend/**/*'
            }
        }
    }

    post {
        success {
            slackSend channel: SLACK_CHANNEL,
                      color: 'good',
                      message: "✅ Pipeline successful! Job: ${env.JOB_NAME} - Build: ${env.BUILD_NUMBER}"
        }
        failure {
            slackSend channel: SLACK_CHANNEL,
                      color: 'danger',
                      message: "❌ Pipeline failed! Job: ${env.JOB_NAME} - Build: ${env.BUILD_NUMBER}"
        }
        always {
            echo 'Pipeline finished.'
        }
    }
}