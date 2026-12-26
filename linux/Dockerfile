# glibc 2.36
#
# debian:bookworm-20260112-slim
FROM debian@sha256:56ff6d36d4eb3db13a741b342ec466f121480b5edded42e4b7ee850ce7a418ee

# Packages come from a fixed date: a newer libc6-dev is enough to change the hash of the binary.
# The signatures are still checked, only the expiry date of the package lists is ignored.
RUN set -eu; \
    snapshot="20260716T000000Z"; \
    rm -f /etc/apt/sources.list.d/*; \
    for suite in "debian/${snapshot} bookworm" "debian/${snapshot} bookworm-updates" "debian-security/${snapshot} bookworm-security"; do \
        echo "deb [check-valid-until=no] http://snapshot.debian.org/archive/${suite} main"; \
    done >/etc/apt/sources.list; \
    apt-get -o Acquire::Retries=5 update \
        && apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            automake \
            ca-certificates \
            g++ \
            git \
            libcap-ng-dev \
            libselinux1-dev \
            make \
            pkgconf \
        && rm -rf /var/lib/apt/lists/*

ADD ./fetch-src.sh ./build-src.sh /scripts/
