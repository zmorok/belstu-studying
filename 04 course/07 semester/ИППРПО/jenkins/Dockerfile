FROM jenkins/jenkins:jdk25

USER root

RUN apt-get update && apt-get install -y maven && rm -rf /var/lib/apt/lists/*

USER jenkins