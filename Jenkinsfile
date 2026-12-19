pipeline {
    agent any

    // Actions that change production (rotating keys, locking down the
    // network, deploying) only run when someone ticks the box for that build.
    // The old pipeline rotated keys and emailed a GDPR breach notification to
    // a regulator on every build, and referenced scripts that do not exist.
    parameters {
        booleanParam(name: 'ROTATE_KEYS', defaultValue: false, description: 'Regenerate the inactive Azure AI key (rotate-keys.sh key2)')
        booleanParam(name: 'WINDOWS_CHECKS', defaultValue: false, description: 'Run the PowerShell checks on a Windows agent')
        booleanParam(name: 'NETWORK_LOCKDOWN', defaultValue: false, description: 'Apply network-lockdown.ps1 (Windows agent)')
        booleanParam(name: 'DEPLOY', defaultValue: false, description: 'Apply the Kubernetes manifests (main branch only)')
    }

    environment {
        PIP_DISABLE_PIP_VERSION_CHECK = '1'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'python3 -m venv .venv && .venv/bin/pip install -r requirements-scripts.txt'
            }
        }

        stage('Read-only Security Checks') {
            parallel {
                stage('Compliance Check') {
                    steps {
                        sh '.venv/bin/python "Compliance Check Script/check-compliance.py"'
                    }
                }
                stage('Security Audit') {
                    steps {
                        sh '.venv/bin/python SecurityAudit.py'
                    }
                }
                stage('Access Monitor') {
                    steps {
                        sh 'bash "Access Monitor Script/check-access.sh"'
                    }
                }
                stage('Compliance Dashboard') {
                    steps {
                        sh 'bash "Compliance Dashboard Script/compliance-dashboard.sh"'
                    }
                }
            }
        }

        stage('Container Scan') {
            steps {
                sh 'bash ContainerScan.sh'
            }
        }

        stage('Windows Checks') {
            when { expression { params.WINDOWS_CHECKS } }
            agent { label 'windows' }
            steps {
                powershell '& "./HIPAA Compliance Check Script/check-hipaa.ps1"'
            }
        }

        stage('Rotate AI Keys') {
            when { expression { params.ROTATE_KEYS } }
            steps {
                sh 'bash "AI Key Rotation Script/rotate-keys.sh" key2'
            }
        }

        stage('Network Lockdown') {
            when { expression { params.NETWORK_LOCKDOWN } }
            agent { label 'windows' }
            steps {
                powershell '& "./Network Lockdown Script/network-lockdown.ps1"'
            }
        }

        stage('Deploy to Kubernetes') {
            when {
                allOf {
                    branch 'main'
                    expression { params.DEPLOY }
                }
            }
            steps {
                sh 'kubectl apply -f chatbot-deployment.yaml'
                sh 'kubectl apply -f network-policy.yaml'
            }
        }
    }

    post {
        always {
            archiveArtifacts artifacts: 'compliance-report.md', allowEmptyArchive: true
        }
        success {
            mail to: 'youremail@example.com',
                 subject: 'Build Successful',
                 body: 'The Jenkins build was successful.'
        }
        failure {
            mail to: 'youremail@example.com',
                 subject: 'Build Failed',
                 body: 'The Jenkins build failed. Please check the logs for details.'
        }
    }
}
