pipeline {
  agent any
  environment {
    DOCKERHUB_USERNAME = 'niranjanamohan180'
    DEV_IMAGE  = "${DOCKERHUB_USERNAME}/devops-build-dev"
    PROD_IMAGE = "${DOCKERHUB_USERNAME}/devops-build-prod"
  }
  stages {
    stage('Checkout') {
      steps { checkout scm }
    }

    stage('Build Image') {
      steps {
        sh 'chmod +x build.sh deploy.sh'
        script {
          if (env.BRANCH_NAME == 'dev') {
            sh "DOCKERHUB_USERNAME=${DOCKERHUB_USERNAME} ./build.sh dev ${BUILD_NUMBER}"
          } else if (env.BRANCH_NAME == 'main' || env.BRANCH_NAME == 'master') {
            sh "DOCKERHUB_USERNAME=${DOCKERHUB_USERNAME} ./build.sh prod ${BUILD_NUMBER}"
          }
        }
      }
    }

    stage('Push to Docker Hub') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DHU', passwordVariable: 'DHP')]) {
          sh 'echo "$DHP" | docker login -u "$DHU" --password-stdin'
          script {
            if (env.BRANCH_NAME == 'dev') {
              sh "docker push ${DEV_IMAGE}:${BUILD_NUMBER}"
              sh "docker push ${DEV_IMAGE}:latest"
            } else if (env.BRANCH_NAME == 'main' || env.BRANCH_NAME == 'master') {
              sh "docker push ${PROD_IMAGE}:${BUILD_NUMBER}"
              sh "docker push ${PROD_IMAGE}:latest"
            }
          }
        }
      }
    }

    stage('Deploy') {
      steps {
        script {
          def image = (env.BRANCH_NAME == 'main' || env.BRANCH_NAME == 'master') ? "${PROD_IMAGE}:latest" : "${DEV_IMAGE}:latest"
          sh "./deploy.sh ${image}"
        }
      }
    }
  }
}