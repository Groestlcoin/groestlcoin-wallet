#
# Reproducible reference build
#
# Usage:
#
# docker build --file build.Containerfile --output <outputdir> .
# or
# podman build --file build.Containerfile --output <outputdir> .
#
# For improved reproducibility, the project directory entries can be ordered
# like this:
#
# buildah build --cap-add sys_admin --device /dev/fuse --file build.Containerfile --output <outputdir> .
#
# In any case, the unsigned APKs are written to the specified output
# directory. Use `apksigner` to sign before installing via `adb install`.
#

FROM debian:bookworm-slim AS build-stage

# install debian packages
ENV DEBIAN_FRONTEND=noninteractive
RUN --mount=target=/var/lib/apt/lists,type=cache,sharing=locked \
    --mount=target=/var/cache/apt,type=cache,sharing=locked \
    /bin/rm -f /etc/apt/apt.conf.d/docker-clean && \
    /usr/bin/apt-get update && \
    /usr/bin/apt-get --yes --no-install-recommends install disorderfs openjdk-17-jdk-headless curl unzip ca-certificates tzdata && \
    /bin/ln -fs /usr/share/zoneinfo/CET /etc/localtime && \
    /usr/sbin/dpkg-reconfigure --frontend noninteractive tzdata && \
    /bin/ln -s /proc/self/mounts /etc/mtab && \
    /usr/sbin/adduser --disabled-login --gecos "" builder

# install pinned Gradle
ARG GRADLE_VERSION=7.5.1
ARG GRADLE_SHA256=f6b8596b10cce501591e92f229816aa4046424f3b24d771751b06779d58c8ec4
RUN /usr/bin/curl -fsSL -o /tmp/gradle.zip "https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip" && \
    echo "${GRADLE_SHA256}  /tmp/gradle.zip" | /usr/bin/sha256sum -c - && \
    /usr/bin/unzip -q /tmp/gradle.zip -d /opt && \
    /bin/ln -s "/opt/gradle-${GRADLE_VERSION}" /opt/gradle && \
    /bin/rm /tmp/gradle.zip

# install pinned Android command-line tools and SDK packages
ARG ANDROID_CMDLINE_TOOLS=commandlinetools-linux-11076708_latest.zip
ARG ANDROID_CMDLINE_TOOLS_SHA256=2d2d50857e4eb553af5a6dc3ad507a17adf43d115264b1afc116f95c92e5e258
ENV ANDROID_HOME=/home/builder/android-sdk
RUN /bin/mkdir -p "${ANDROID_HOME}/cmdline-tools" && \
    /usr/bin/curl -fsSL -o /tmp/cmdline-tools.zip "https://dl.google.com/android/repository/${ANDROID_CMDLINE_TOOLS}" && \
    echo "${ANDROID_CMDLINE_TOOLS_SHA256}  /tmp/cmdline-tools.zip" | /usr/bin/sha256sum -c - && \
    /usr/bin/unzip -q /tmp/cmdline-tools.zip -d "${ANDROID_HOME}/cmdline-tools" && \
    /bin/mv "${ANDROID_HOME}/cmdline-tools/cmdline-tools" "${ANDROID_HOME}/cmdline-tools/latest" && \
    /bin/rm /tmp/cmdline-tools.zip && \
    (yes | "${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager" --sdk_root="${ANDROID_HOME}" --licenses >/dev/null) && \
    "${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager" --sdk_root="${ANDROID_HOME}" \
        "platform-tools" "platforms;android-34" "build-tools;35.0.0" "ndk;23.1.7779620" "cmake;3.22.1" && \
    /bin/chown -R builder:builder /home/builder

# give up privileges
USER builder

# copy project source code
WORKDIR /home/builder
COPY --chown=builder / project/

# build project
RUN --mount=target=/home/builder/.gradle,type=cache,uid=1000,gid=1000,sharing=locked \
    if [ -e /dev/fuse ] ; \
      then /bin/mv project project.u && /bin/mkdir project && \
      /usr/bin/disorderfs --sort-dirents=yes --reverse-dirents=no project.u project ; \
    fi && \
    /opt/gradle/bin/gradle --project-dir project/ --no-build-cache --no-daemon --no-parallel clean :wallet:assembleRelease && \
    /bin/mkdir -p /home/builder/apk && \
    /bin/cp project/wallet/build/outputs/apk/*/release/groestlcoin-wallet-*-release-unsigned.apk /home/builder/apk/ && \
    /bin/chmod 644 /home/builder/apk/*.apk && \
    if [ -e /dev/fuse ] ; \
      then /bin/fusermount -u -z project || true ; /bin/sleep 1 ; /bin/rmdir project && /bin/mv project.u project ; \
    fi

# export build output
FROM scratch AS export-stage
COPY --from=build-stage /home/builder/apk/ /
