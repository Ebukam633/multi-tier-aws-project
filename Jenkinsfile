pipeline {
    agent any

    environment {
        BACKEND_IMAGE   = "ebukam/multi-tier-backend"
        FRONTEND_IMAGE  = "ebukam/multi-tier-frontend"
        BUILD_TAG       = "${BUILD_NUMBER}"
        DOCKERHUB_CREDS = credentials("dockerhub-creds")
        KUBECONFIG      = credentials("kubeconfig")
        AWS_REGION      = "us-east-1"
    }

    stages {

        stage("Checkout") {
            steps {
                checkout scm
                echo "Code checked out from GitHub ✓"
            }
        }

        stage("Build Images") {
            parallel {
                stage("Build Backend") {
                    steps {
                        sh "docker build -t ${BACKEND_IMAGE}:${BUILD_TAG} ./backend"
                        echo "Backend image built ✓"
                    }
                }
                stage("Build Frontend") {
                    steps {
                        sh "docker build -t ${FRONTEND_IMAGE}:${BUILD_TAG} ./frontend"
                        echo "Frontend image built ✓"
                    }
                }
            }
        }

        stage("Security Scan") {
            parallel {
                stage("Scan Backend") {
                    steps {
                        sh """
                            docker run --rm \
                                -v /var/run/docker.sock:/var/run/docker.sock \
                                aquasec/trivy image \
                                --exit-code 1 \
                                --severity HIGH,CRITICAL \
                                --ignore-unfixed \
                                ${BACKEND_IMAGE}:${BUILD_TAG}
                        """
                        echo "Backend security scan passed ✓"
                    }
                }
                stage("Scan Frontend") {
                    steps {
                        sh """
                            docker run --rm \
                                -v /var/run/docker.sock:/var/run/docker.sock \
                                aquasec/trivy image \
                                --exit-code 1 \
                                --severity HIGH,CRITICAL \
                                --ignore-unfixed \
                                ${FRONTEND_IMAGE}:${BUILD_TAG}
                        """
                        echo "Frontend security scan passed ✓"
                    }
                }
            }
        }

        stage("Push Images") {
            steps {
                sh """
                    echo ${DOCKERHUB_CREDS_PSW} | docker login -u ${DOCKERHUB_CREDS_USR} --password-stdin
                    docker push ${BACKEND_IMAGE}:${BUILD_TAG}
                    docker tag  ${BACKEND_IMAGE}:${BUILD_TAG} ${BACKEND_IMAGE}:latest
                    docker push ${BACKEND_IMAGE}:latest
                    docker push ${FRONTEND_IMAGE}:${BUILD_TAG}
                    docker tag  ${FRONTEND_IMAGE}:${BUILD_TAG} ${FRONTEND_IMAGE}:latest
                    docker push ${FRONTEND_IMAGE}:latest
                """
                echo "Images pushed to Docker Hub ✓"
            }
        }

        stage("Deploy to EKS") {
            steps {
                sh """
                    sed -i 's|BACKEND_TAG|${BUILD_TAG}|g'  kubernetes/backend.yaml
                    sed -i 's|FRONTEND_TAG|${BUILD_TAG}|g' kubernetes/frontend.yaml

                    kubectl apply --validate=false -f kubernetes/backend.yaml
                    kubectl apply --validate=false -f kubernetes/frontend.yaml

                    kubectl rollout status deployment/backend  --timeout=180s
                    kubectl rollout status deployment/frontend --timeout=180s

                    echo "Getting Load Balancer URL..."
                    kubectl get service frontend-service
                """
                echo "Deployed to EKS ✓"
            }
        }
    }

    post {
        success {
            echo "Pipeline succeeded — build ${BUILD_NUMBER} is live on AWS EKS!"
        }
        failure {
            echo "Pipeline failed — check the logs above."
        }
    }
}
