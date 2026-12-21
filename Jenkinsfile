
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
                sh '''#!/bin/bash
                    set -e
                    echo "=================================="
                    echo "Starting Yocto Build"
                    echo "=================================="

                    cp -r src/* "$YOCTO_DIR/$RECIPE_FILES_DIR/"

                    export EULA=1
                    export FSL_EULA_FILE="$YOCTO_DIR/sources/meta-imx/LICENSE.txt"
                    export DISTRO=fsl-imx-xwayland
                    export MACHINE=$MACHINE

                    cd "$YOCTO_DIR"
                    # Check whether the build directory exists
                    if [ -d "$BUILD_DIR" ]; then
                        echo "Existing build directory found. Reusing it."
                    else
                        echo "Build directory not found. Creating it."
                    fi

                    # Configure the existing directory or create a new one
                    source ./setup-environment "$BUILD_DIR"
                    
                    echo "=================================="
                    echo "Yocto Environment Configured"
                    echo "Build directory: $PWD"
                    echo "=================================="

                    bitbake hello-telematics
                    bitbake "$IMAGE_NAME"

                    DEPLOY_DIR="$YOCTO_DIR/$BUILD_DIR/tmp/deploy/images/$MACHINE_NAME"

                    echo "Checking deployment directory: $DEPLOY_DIR"
                    
                    if [ ! -d "$DEPLOY_DIR" ]; then
                        echo "ERROR: Image deployment directory not found."
                        exit 1
                    fi
                    
                    echo "Available generated images:"
                    ls -lh "$DEPLOY_DIR"

                    echo "Searching for generated image..."

                    # Search for available image formats
                    find "$DEPLOY_DIR" -maxdepth 1 -type f \
                        -name "${IMAGE_NAME}-${MACHINE_NAME}*" -print
                    
                    mkdir -p "$WORKSPACE/output"
                    
                    # Copy generated WIC image
                    shopt -s nullglob
                    IMAGE_FILES=( "$DEPLOY_DIR/${IMAGE_NAME}-${MACHINE_NAME}"*.wic.zst )
                    echo "IMAGE_FILES directory : $DEPLOY_DIR/${IMAGE_NAME}-${MACHINE_NAME}"
                    
                    if [ ${#IMAGE_FILES[@]} -gt 0 ]; then
                        cp "${IMAGE_FILES[@]}" "$WORKSPACE/output/"
                        echo "WIC image copied successfully."
                    else
                        echo "No compressed WIC image found."
                        echo "Check the available image formats listed above."
                        exit 1
                    fi
                    
                    ls -lh "$WORKSPACE/output/"                    
                    cp "${IMAGE_FILES[@]}" "$WORKSPACE/output/"
                    
                    echo "Generated image copied successfully."
                    ls -lh "$WORKSPACE/output/"
                    
                    #mkdir -p "$WORKSPACE/output"

                    #cp "$YOCTO_DIR/$BUILD_DIR/tmp/deploy/images/$MACHINE/${IMAGE_NAME}-${MACHINE}"*.wic.zst \
                    #   "$WORKSPACE/output/"
                    #echo "Yocto image build completed."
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
