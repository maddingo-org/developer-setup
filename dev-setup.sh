#!/bin/bash -i
CURR_DIR=$(dirname $(readlink -f "$0"))

source $CURR_DIR/functions.sh
source $CURR_DIR/features.env

if [[ -z "${UPDATE_CHECKSUM}" && -z "${IN_DOCKER}" ]]; then
    sudo_config
    export SUDO_CMD=sudo
fi

if [ -z "${UPDATE_CHECKSUM}" ]; then

    export DEBIAN_FRONTEND="noninteractive"
    apt update
    apt install -y wget apt-utils git
    echo 'debconf debconf/frontend select Noninteractive' | debconf-set-selections
    
    # Git basic config
    if [ -z "$GIT_USER" -o -z "$GIT_EMAIL" ]; then
        echo "Specify GIT_USER and GIT_EMAIL"
    else
        git config --global user.name "${GIT_USER}"
        git config --global user.email "${GIT_EMAIL}"
    fi
fi

#Curl
apt_install "curl"


if [ -z "${IN_DOCKER}" ]; then
    # Snap
    apt_install "snap" "snapd"
else
    echo "Snap is not working properly in Docker"
fi


#Zip
apt_install "zip" "unzip"

if [ "${FEATURE_DOCKER}" = "y" ]; then
    #Docker buildx
    apt_install "docker-buildx"

    #Docker-clean
    apt_install "docker-clean"

    #Docker-compose-v2
    apt_install "docker-compose-v2"

    #Docker.io
    apt_install "docker.io"

    if [ -z "$IN_DOCKER" ] && [ -z "${UPDATE_CHECKSUM}" ]; then
        ${SUDO_CMD} groupadd -f docker
        ${SUDO_CMD} usermod -aG docker $USER
    fi
fi

# ssh client
apt_install "openssh-client"

# direnv
apt_install "direnv"

if [[ "${FEATURE_SSHSERVER}" = "y" && -z "${UPDATE_CHECKSUM}" ]]; then
    # ssh server
    apt_install "openssh-server"
    # Enable and make ssh possible
    ${SUDO_CMD} systemctl enable ssh
    ${SUDO_CMD} ufw allow ssh
fi

if [ "${FEATURE_ZSH}" = "y" ]; then
    # zsh
    apt_install "zsh"
    ${SUDO_CMD} chsh -s /usr/bin/zsh $USER

    # OhMyzsh
    install_remote_sh omz ~/.oh-my-zsh https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/3151c9c1a330cdea66dd7d1a24810fe805298711/tools/install.sh
fi

if [ "${FEATURE_JAVA}" = "y" ]; then
    # Jdk Versjon 11, 17, 21
    apt_install openjdk-11-jdk 
    apt_install openjdk-17-jdk 
    apt_install openjdk-21-jdk

    # SDK man
    install_remote_sh sdk ~/.sdkman https://get.sdkman.io

    # Maven
    sdk_install "maven"

fi

if [ "${FEATURE_JETBRAINS}" = "y" ]; then
    # libfuse2 necessary for jetbrains toolbox
    apt_install "libfuse2"

    # Jetbrains Toolbox
    jetbrains_toolbox_install "2.8.1.52155"
fi

# Chrome
google_install

# Visual studio code + dependencies
snap_install "code --classic"

# Slack
snap_install "slack"

# Azure Client
install_remote_sh az-cli /usr/bin/az https://aka.ms/InstallAzureCLIDeb ${SUDO_CMD}

# Github CLI
install_gh_apt

if [ "${FEATURE_P4MERGE}" = "y" ]; then
    # P4Merge
    install_p4merge "r25.1"
fi

if [ "${FEATURE_NVM}" = "y" ]; then
    # NVM
    install_remote_sh nvm ~/.nvm https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh
fi

if [ -z "${UPDATE_CHECKSUM}" ]; then

    # Display the installation summary
    display_summary

fi


