// Sanitized fixture pipeline. No live staging connection by default.
pipeline {
    agent { label 'linux-agent-example' }
    options {
        timestamps()
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
    }
    parameters {
        booleanParam(name: 'DEPLOY_TO_ISOLATED_DEMO', defaultValue: false,
                     description: 'Only enable after authorized isolated staging setup and review')
    }
    stages {
        stage('Checkout') {
            steps { deleteDir(); checkout scm }
        }
        stage('Validate') {
            steps {
                sh '''
                    cd examples
                    test -s site/index.html
                    test -s site/styles.css
                    test -s site/app.js
                    sha256sum -c SHA256SUMS
                '''
            }
        }
        stage('Test') {
            steps { sh 'node --version && node --check examples/site/app.js' }
        }
        stage('Package') {
            steps { sh 'bash scripts/package.sh' }
        }
        stage('Archive') {
            steps {
                archiveArtifacts artifacts: 'dist/*.tar.gz,dist/*.sha256', fingerprint: true
            }
        }
        stage('Deploy to Staging') {
            when { expression { params.DEPLOY_TO_ISOLATED_DEMO } }
            steps {
                timeout(time: 3, unit: 'MINUTES') {
                    withCredentials([sshUserPrivateKey(credentialsId: 'demo-staging-ssh',
                        keyFileVariable: 'DEPLOY_KEY', usernameVariable: 'DEPLOY_USER')]) {
                        sh 'bash scripts/staging-transport.sh'
                    }
                }
            }
        }
    }
}
