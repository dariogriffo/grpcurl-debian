grpcurl_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

SUPPORTED="amd64, arm64, i386, armhf, armel, ppc64el, s390x"

if [ -z "$grpcurl_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <grpcurl_version> <build_version> [architecture]"
    echo "Example: $0 1.9.4 1 arm64"
    echo "Example: $0 1.9.4 1 all    # Build for all architectures"
    echo "Supported architectures: $SUPPORTED, all"
    exit 1
fi

# Upstream tags carry a "v" prefix (e.g. v1.9.4); the asset names don't.
UPSTREAM_URL="https://github.com/fullstorydev/grpcurl/releases/download/v${grpcurl_VERSION}"

# Map a Debian architecture to upstream's tarball spelling. Every Linux binary
# is a statically linked Go binary, so it runs on every suite we target and
# needs no library dependencies. armhf takes the armv6 build (GOARM=6), which
# also runs on the ARMv6 Raspberry Pi OS boards; armel takes armv5, Debian's
# armel baseline. Upstream's own .debs label armv6 armhf and armv5 armel too.
get_grpcurl_release() {
    local arch=$1
    case "$arch" in
        "amd64")   echo "grpcurl_${grpcurl_VERSION}_linux_x86_64" ;;
        "arm64")   echo "grpcurl_${grpcurl_VERSION}_linux_arm64" ;;
        "i386")    echo "grpcurl_${grpcurl_VERSION}_linux_x86_32" ;;
        "armhf")   echo "grpcurl_${grpcurl_VERSION}_linux_armv6" ;;
        "armel")   echo "grpcurl_${grpcurl_VERSION}_linux_armv5" ;;
        "ppc64el") echo "grpcurl_${grpcurl_VERSION}_linux_ppc64le" ;;
        "s390x")   echo "grpcurl_${grpcurl_VERSION}_linux_s390x" ;;
        *)         echo "" ;;
    esac
}

# The tarball holds "grpcurl" and "LICENSE" at its top level (no directory, no
# leading "./"), so it extracts straight into a directory we create. The
# download is checked against upstream's checksums file.
download_release() {
    local release=$1

    rm -rf "$release" || true
    rm -f "${release}.tar.gz" || true

    if ! wget -q "${UPSTREAM_URL}/${release}.tar.gz"; then
        echo "❌ Failed to download ${release}.tar.gz"
        return 1
    fi

    if ! wget -q -O "${release}.sha256" "${UPSTREAM_URL}/grpcurl_${grpcurl_VERSION}_checksums.txt" \
        || ! grep " ${release}.tar.gz\$" "${release}.sha256" | sha256sum -c --quiet -; then
        echo "❌ Checksum verification failed for ${release}.tar.gz"
        rm -f "${release}.sha256"
        return 1
    fi
    rm -f "${release}.sha256"

    mkdir -p "$release"
    if ! tar -xf "${release}.tar.gz" -C "$release"; then
        echo "❌ Failed to extract ${release}.tar.gz"
        return 1
    fi
    rm -f "${release}.tar.gz"

    if [ ! -f "$release/grpcurl" ]; then
        echo "❌ Unexpected tarball layout for $release (missing grpcurl binary)"
        return 1
    fi
    chmod +x "$release/grpcurl"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local grpcurl_release

    grpcurl_release=$(get_grpcurl_release "$build_arch")
    if [ -z "$grpcurl_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: $SUPPORTED"
        return 1
    fi

    echo "Building for architecture: $build_arch using $grpcurl_release"

    if ! download_release "$grpcurl_release"; then
        echo "❌ Failed to prepare grpcurl binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$grpcurl_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "grpcurl-$build_arch" \
        --build-arg grpcurl_VERSION="$grpcurl_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg grpcurl_RELEASE="$grpcurl_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "grpcurl-$build_arch")"
    if ! docker cp "$id:/grpcurl_$FULL_VERSION.deb" - > "./grpcurl_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./grpcurl_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$grpcurl_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building grpcurl $grpcurl_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # Every Linux architecture upstream publishes that Debian or Ubuntu has
    ARCHITECTURES=("amd64" "arm64" "i386" "armhf" "armel" "ppc64el" "s390x")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la grpcurl_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
