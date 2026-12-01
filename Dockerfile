# Build & test cwb-ccc from the local working copy:
#   docker build -t cwb-ccc .
#   docker run --rm -it cwb-ccc
FROM ubuntu:26.04

# CWB is built from SVN trunk (3.5.1, PCRE2), pinned to this revision;
# keep in sync with .github/actions/install-cwb/action.yml
ARG CWB_REVISION=1895
ENV DEBIAN_FRONTEND=noninteractive

##################################
# OS DEPENDENCIES & CWB
##################################
RUN apt-get update && \
    apt-get install --no-install-recommends -y \
      ca-certificates \
      git \
      less \
      make \
      python3 \
      python3-dev \
      python3-venv \
      subversion && \
    svn checkout -q -r "${CWB_REVISION}" https://svn.code.sf.net/p/cwb/code/cwb/trunk /tmp/cwb && \
    cd /tmp/cwb && \
    ./install-scripts/install-linux && \
    ldconfig && \
    cd / && rm -rf /tmp/cwb && \
    rm -rf /var/lib/apt/lists/* && \
    cwb-config -v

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
