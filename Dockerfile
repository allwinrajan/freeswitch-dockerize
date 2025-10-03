# ------------------------------
# Stage 1: Build FreeSWITCH
# ------------------------------
FROM debian:12 AS builder

RUN apt-get update && apt-get install -y \
    git wget build-essential autoconf automake libtool \
    pkg-config libncurses5-dev libjpeg-dev zlib1g-dev \
    libssl-dev libcurl4-openssl-dev libpcre3-dev libspeexdsp-dev \
    libsqlite3-dev libedit-dev libldns-dev libopus-dev \
    libsndfile-dev libvlc-dev libvlccore-dev libavformat-dev \
    libswscale-dev libavresample-dev liblua5.2-dev

# Download source (or COPY . if locally available)
WORKDIR /usr/src
RUN git clone https://github.com/signalwire/freeswitch.git
WORKDIR /usr/src/freeswitch

# Configure only required modules
RUN ./bootstrap.sh -j
RUN ./configure --enable-core-pgsql-support

RUN make && make install

# ------------------------------
# Stage 2: Final lightweight image
# ------------------------------
FROM debian:12

# Necessary runtime deps
RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev libssl-dev libsqlite3-0 libopus0 \
    libspeexdsp1 libedit2 && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/local /usr/local

# Create necessary FS directories
RUN mkdir -p /etc/freeswitch /var/log/freeswitch /usr/local/freeswitch
VOLUME ["/etc/freeswitch","/var/log/freeswitch"]

EXPOSE 5060/udp 5080/udp 8021/tcp 5060/tcp

CMD ["/usr/local/bin/freeswitch", "-nc", "-nf"]
