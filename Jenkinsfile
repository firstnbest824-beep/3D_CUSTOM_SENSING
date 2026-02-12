pipeline {
    agent any
    stages {
        stage('Build') {
            steps {
                sh 'flutter build'
            }
        }
        stage('Test') {
            steps {
                sh 'flutter test'
            }
        }
        stage('Stress Test') {
            steps {
                sh 'python stress_test.py'
            }
        }
        stage('Deploy') {
            steps {
                sh 'flutter deploy'
            }
        }
    }
    post {
        success {
            echo 'Deployment successful'
        }
        failure {
            echo 'Deployment failed'
        }
    }
}