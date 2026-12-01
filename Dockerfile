# Build & test cwb-ccc from the local working copy:
#   docker build -t cwb-ccc .
#   docker run --rm -it cwb-ccc
FROM ubuntu:24.04

ARG CWB_VERSION=3.5.0
ENV DEBIAN_FRONTEND=noninteractive

##################################
# OS DEPENDENCIES & CWB (.deb)
##################################
# runtime libraries (glib, pcre2, ncurses, readline) are pulled in as dependencies of the CWB packages
RUN apt-get update && \
    apt-get install --no-install-recommends -y \
      ca-certificates \
      gcc \
      git \
      less \
      libc6-dev \
      libglib2.0-dev \
      libncurses-dev \
      libpcre2-dev \
      libreadline-dev \
      make \
      pkg-config \
      python3 \
      python3-dev \
      python3-venv \
      wget && \
    CWB_SERIES="${CWB_VERSION%.*}" && \
    BASE="https://sourceforge.net/projects/cwb/files/cwb/cwb-${CWB_SERIES}/deb" && \
    wget -q "${BASE}/cwb_${CWB_VERSION}-1_amd64.deb" "${BASE}/cwb-dev_${CWB_VERSION}-1_amd64.deb" && \
    apt-get install --no-install-recommends -y ./cwb_${CWB_VERSION}-1_amd64.deb ./cwb-dev_${CWB_VERSION}-1_amd64.deb && \
    rm -f ./cwb*.deb && \
    rm -rf /var/lib/apt/lists/*

#####################
# BUILD & TEST
#####################
WORKDIR /cwb-ccc
COPY . .
RUN make clean && \
    make install && \
    make compile && \
    make build && \
    make test

CMD ["bash"]
