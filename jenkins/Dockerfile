# Jenkins controller that can run this project's pipeline on its own:
# it ships Node.js (for lint/build) and the Docker CLI (talks to the host
# Docker engine through the mounted /var/run/docker.sock).
# Pinned: the 2.580.3 lts-jdk21 image fails to start ("unable to find user jenkins").
# Bump this deliberately once a newer LTS image is verified.
FROM jenkins/jenkins:2.580.2-lts-jdk21

USER root

# Node.js 22 (matches the node:22 base images used by the app Dockerfiles)
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl gnupg \
 && curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
 && apt-get install -y --no-install-recommends nodejs \
 && rm -rf /var/lib/apt/lists/*

# Docker CLI + buildx plugin only (the engine is the host's)
RUN install -m 0755 -d /etc/apt/keyrings \
 && curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo $VERSION_CODENAME) stable" \
      > /etc/apt/sources.list.d/docker.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends docker-ce-cli docker-buildx-plugin \
 && rm -rf /var/lib/apt/lists/*

USER jenkins

# Plugins the Jenkinsfile needs, so the setup wizard can be skipped
RUN jenkins-plugin-cli --plugins \
    workflow-aggregator \
    git \
    timestamper \
    ws-cleanup \
    credentials-binding
RUN jenkins-plugin-cli --plugins \
    configuration-as-code \
    job-dsl

# Skip the setup wizard; casc.yaml creates the admin user and the pipeline job.
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false"
ENV CASC_JENKINS_CONFIG=/usr/share/jenkins/ref/casc.yaml
COPY --chown=jenkins:jenkins casc.yaml /usr/share/jenkins/ref/casc.yaml
