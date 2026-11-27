#!/bin/bash

cd "$(dirname "$0")" || exit 1

CONFIG="project.conf"


if [[ ! -f "$CONFIG" ]]; then
    cat > "$CONFIG" << EOF
NAME="$(basename "$PWD")"
BUILD_DIR="build"
BUILD_TYPE="Debug"
CXX_STANDARD=23
ENABLE_TESTS=ON
EOF
fi

source "$CONFIG"

setup() {
 for TYPE in Debug Release; do
        echo "Configuring $NAME ($TYPE)..."

        cmake -S . -B "$BUILD_DIR/$TYPE" \
            -DPROJECT_NAME="$NAME" \
            -DCXX_STANDARD="$CXX_STANDARD" \
            -DENABLE_TESTS="$ENABLE_TESTS" \
            -DCMAKE_BUILD_TYPE="$TYPE" || return 1
    done
ln -sf "$BUILD_DIR/Debug/compile_commands.json" compile_commands.json
}

configure() {
    echo ""
}

build() {
    if [[ "${1}" != "Debug" && "${1}" != "Release" ]]; then
        echo "invalid build type: ${1}"
        return 1
    fi
    if [[ ! -d "${BUILD_DIR}/${1}" ]]; then
        mkdir -p "${BUILD_DIR}/${1}"
    fi
    cmake -S . -B "$BUILD_DIR/${1}" \
        -DPROJECT_NAME="$NAME" \
        -DCXX_STANDARD="$CXX_STANDARD" \
        -DENABLE_TESTS="$ENABLE_TESTS" \
        -DCMAKE_BUILD_TYPE="${1}" &&
    ln -sf "$BUILD_DIR/${1}/compile_commands.json" compile_commands.json &&
    cmake --build "$BUILD_DIR/${1}" -j"$(nproc)"
}

run() {
    if [[ -x "${BUILD_DIR}/${1}/${NAME}" ]]; then
        "${BUILD_DIR}/${1}/${NAME}"
    else
        echo "Missing Execution | build"
        return 1
    fi
}

clean() {
    if [[ "${1}" != "Debug" && "${1}" != "Release" ]]; then
        echo "invalid build type: ${1}"
        return 1
    fi
    cmake --build "${BUILD_DIR}/${1}" --target clean
}

case "${1:-help}" in
    setup)
        setup
        ;;
    build)
        build "${2:-$BUILD_TYPE}"
        ;;
    run)
        run "${2:-$BUILD_TYPE}"
        ;;
    clean)
        clean "${2:-$BUILD_TYPE}"
        ;;
    help|--help|-h)
        echo "help"
        ;;
    *)
        echo "Missing Command: $1"
        exit 1
        ;;
esac

case "$2" in
    -f)
        echo "force"
        ;;
    *)
        ;;
esac
