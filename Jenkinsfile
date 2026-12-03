pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '20'))
        timeout(time: 30, unit: 'MINUTES')
    }

    environment {
        BACKEND_IMAGE  = 'olivia-bridal-beauty-backend'
        FRONTEND_IMAGE = 'olivia-bridal-beauty-frontend'
        CI = 'true'
    }

    stages {
        stage('Checks') {
            parallel {
                stage('Backend') {
                    steps {
                        dir('backend') {
                            sh 'node --version && npm --version'
                            sh 'npm ci'
                            // No test suite yet: at least make sure every JS file parses.
                            sh 'find . -name "*.js" -not -path "./node_modules/*" -print0 | xargs -0 -n1 node --check'
                        }
                    }
                }
                stage('Frontend') {
                    steps {
                        dir('frontend') {
                            sh 'npm ci'
                            sh 'npm run lint'
                            sh 'npm run build'
                        }
                    }
                }
            }
        }

        stage('Build Docker images') {
            steps {
                sh 'docker build -t $BACKEND_IMAGE:$BUILD_NUMBER -t $BACKEND_IMAGE:latest ./backend'
                sh 'docker build -t $FRONTEND_IMAGE:$BUILD_NUMBER -t $FRONTEND_IMAGE:latest ./frontend'
            }
        }
    }

    post {
        always {
            // Keep :latest, drop this build's numbered tags so images don't pile up.
            sh 'docker image rm $BACKEND_IMAGE:$BUILD_NUMBER $FRONTEND_IMAGE:$BUILD_NUMBER || true'
            cleanWs()
        }
    }
}
