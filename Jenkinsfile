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

                    MACHINE_NAME="$MACHINE"

                    echo "Machine: $MACHINE_NAME"
                    echo "Build directory: $BUILD_DIR"

                    # Copy application source files
                    cp -r src/* "$YOCTO_DIR/$RECIPE_FILES_DIR/"

                    cd "$YOCTO_DIR"

                    export EULA=1
                    export FSL_EULA_FILE="$YOCTO_DIR/sources/meta-imx/LICENSE.txt"
                    export DISTRO=fsl-imx-xwayland
                    export MACHINE="$MACHINE_NAME"

                    if [ -d "$BUILD_DIR" ]; then
                        echo "Existing build directory found. Reusing it."
                    else
                        echo "Build directory not found. Creating it."
                    fi

                    # Configure Yocto environment
                    source ./setup-environment "$BUILD_DIR"

                    echo "=================================="
                    echo "Yocto Environment Configured"
                    echo "Build directory: $PWD"
                    echo "Machine: $MACHINE_NAME"
                    echo "=================================="

                    # Build application and image
                    bitbake hello-telematics
                    bitbake "$IMAGE_NAME"

                    DEPLOY_DIR="$YOCTO_DIR/$BUILD_DIR/tmp/deploy/images/$MACHINE_NAME"

                    if [ ! -d "$DEPLOY_DIR" ]; then
                        echo "ERROR: Image deployment directory not found."
                        exit 1
                    fi

                    # Target only the single latest rootfs archive (dereferencing symlink)
                    LATEST_IMAGE="$DEPLOY_DIR/${IMAGE_NAME}-${MACHINE_NAME}.rootfs.tar.zst"

                    if [ ! -f "$LATEST_IMAGE" ]; then
                        echo "ERROR: Latest rootfs image not found at $LATEST_IMAGE"
                        ls -lh "$DEPLOY_DIR"
                        exit 1
                    fi

                    # Clean previous output directory so only ONE file is stashed
                    rm -rf "$WORKSPACE/output"
                    mkdir -p "$WORKSPACE/output"
                    cp -L "$LATEST_IMAGE" "$WORKSPACE/output/"

                    echo "=================================="
                    echo "Generated image copied successfully."
                    echo "=================================="

                    ls -lh "$WORKSPACE/output/"
                '''

                //stash name: 'yocto-firmware',
                     //includes: 'output/*.tar.zst'
            }
        }

        stage('Validate Device') {
            agent {
                label 'imx93-device'
            }

            steps {
                input message: 'Please flash the firmware and boot the i.MX93 DUT. Continue with validation?'

                sh '''#!/bin/bash
                    set -e
                    chmod +x test/validate_imx93.sh
                    ./test/validate_imx93.sh
                '''
            }

            post {
                always {
                    // Automatically remove the 440 MB image from the i.MX93 target after validation
                    sh 'rm -rf output/*.tar.zst'
                }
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
