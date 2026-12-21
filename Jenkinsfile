
pipeline {
    agent none

    environment {
        YOCTO_DIR = "/media/SAHANA_YOCTO/Yocto_6.0/PRGVT-Yocto/iwg50m-osm-release-bsp"
        RECIPE_FILES_DIR = "sources/meta-iwave/recipes-apps/hello-telematics/files"
        MACHINE = "imx93-iwg50m-osm"
        BUILD_DIR = "build_cross-1gb"
        IMAGE_NAME = "core-image-minimal"
        LANG = "en_US.UTF-8"
        LC_ALL = "en_US.UTF-8"
    }

    stages {

        stage('Build Yocto Image') {
            agent {
                label 'yocto-builder'
            }

            steps {
                sh '''
                    #!/bin/bash
                    set -e
                    echo "=================================="
                    echo "Starting Yocto Build"
                    echo "=================================="

                    cp -r src/* "$YOCTO_DIR/$RECIPE_FILES_DIR/"

                    cd "$YOCTO_DIR"

                    #EULA=1 DISTRO=fsl-imx-xwayland \
                    #MACHINE="$MACHINE" \
                    #source imx-setup-release.sh -b "$BUILD_DIR"

                    export EULA=1
                    export FSL_EULA_FILE="$YOCTO_DIR/sources/meta-imx/LICENSE.txt"
                    export DISTRO=fsl-imx-xwayland
                    export MACHINE=$MACHINE

                    # Check whether the build directory exists
                    if [ -d "$YOCTO_DIR/$BUILD_DIR" ]; then
                        echo "Existing build directory found."
                        echo "Reusing: $BUILD_DIR"
                    else
                        echo "Build directory does not exist."
                        echo "Creating new build directory: $BUILD_DIR"
                    fi

                    # Configure the existing directory or create a new one
                    source ./setup-environment "$BUILD_DIR"
                    
                    echo "=================================="
                    echo "Yocto Environment Configured"
                    echo "Build directory: $PWD"
                    echo "=================================="

                    bitbake hello-telematics
                    bitbake "$IMAGE_NAME"

                    mkdir -p "$WORKSPACE/output"

                    cp "$YOCTO_DIR/$BUILD_DIR/tmp/deploy/images/$MACHINE/${IMAGE_NAME}-${MACHINE}"*.wic.zst \
                       "$WORKSPACE/output/"
                    echo "Yocto image build completed."
                '''

                stash name: 'yocto-firmware',
                      includes: 'output/*.wic.zst'
            }
        }

        stage('Validate Device') {
            agent {
                label 'imx93-device'
            }

            steps {
                unstash 'yocto-firmware'

                input message: 'Please flash the firmware and boot the i.MX93 DUT. Continue with validation?'

                sh '''
                    #!/bin/bash
                    set -e
                    chmod +x test/validate_imx93.sh
                    ./test/validate_imx93.sh
                '''
            }
        }
    }

    post {
        always {
            echo 'Jenkins pipeline execution completed.'
        }

        success {
            echo 'Yocto build and device validation completed successfully.'
        }

        failure {
            echo 'CI/CD pipeline failed. Check the Jenkins console output.'
        }
    }
}
