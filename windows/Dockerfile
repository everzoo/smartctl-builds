# debian:trixie-20261218-slim
FROM debian@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979

# Packages come from a fixed date: a compiler update would change the hash of the binary.
# The signatures are still checked, only the expiry date of the package lists is ignored.
RUN set -eu; \
    snapshot="20261222T000000Z"; \
    rm -f /etc/apt/sources.list.d/*; \
    for suite in "debian/${snapshot} trixie" "debian/${snapshot} trixie-updates" "debian-security/${snapshot} trixie-security"; do \
        echo "deb [check-valid-until=no] http://snapshot.debian.org/archive/${suite} main"; \
    done >/etc/apt/sources.list; \
    apt-get -o Acquire::Retries=5 update \
        && apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            autoconf \
            automake \
            ca-certificates \
            g++-mingw-w64-x86-64-posix \
            git \
            libtool \
            make \
            pkg-config \
        && rm -rf /var/lib/apt/lists/*

ADD ./fetch-src.sh ./build-src.sh /scripts/
