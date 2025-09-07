#!/usr/bin/env bash
# setup-polyglot-env.sh
# Fully plug-and-play Polyglot environment with Podman
# Java, Go, C++ containers with persistent host-mounted /workspace
# Sets up compile/run shell functions automatically

set -e

# ------------------- Workspace Setup ------------------- #
USER=$(whoami)
BASE_DIR="$HOME/polyglot-workspace"
JAVA_DIR="$BASE_DIR/java"
GO_DIR="$BASE_DIR/go"
CPP_DIR="$BASE_DIR/cpp"

for DIR in "$JAVA_DIR" "$GO_DIR" "$CPP_DIR"; do
    if [[ ! -d "$DIR" ]]; then
        mkdir -p "$DIR"
        echo "Created workspace: $DIR"
    fi
done

# ------------------- Pod Setup ------------------- #
POD_NAME="polyglot-pod"

# Check if pod exists
if ! podman pod exists "$POD_NAME"; then
    podman pod create --name "$POD_NAME"
    echo "Created Pod: $POD_NAME"
fi

# Container creation helper
run_container() {
    NAME=$1
    IMAGE=$2
    WORKDIR=$3
    HOST_DIR=$4

    if ! podman ps -a --format "{{.Names}}" | grep -q "^$NAME\$"; then
        podman run -d --name "$NAME" --pod "$POD_NAME" \
            -v "$HOST_DIR":/workspace -w /workspace -it "$IMAGE" bash
        echo "Created container: $NAME"
    fi
}

run_container "java-dev" "docker.io/library/openjdk:21-jdk" "/workspace" "$JAVA_DIR"
run_container "go-dev" "docker.io/library/golang:1.22" "/workspace" "$GO_DIR"
run_container "cpp-dev" "docker.io/library/gcc:15" "/workspace" "$CPP_DIR"

# ------------------- Compile/Run Functions ------------------- #
# Last compiled memory
LAST_JAVA_CLASS=""
LAST_GO_BINARY=""
LAST_CPP_BINARY=""

# Java
jcompile() {
    FILE=$(basename "$1")
    HOST_PATH=$(realpath "$1")
    echo "Compiling Java file: $FILE"
    podman cp "$HOST_PATH" java-dev:/workspace/"$FILE"
    podman exec -w /workspace java-dev javac "$FILE"
    LAST_JAVA_CLASS=$(basename "$FILE" .java)
}

jrun() {
    if [[ "$1" =~ \.java$ ]]; then
        CLASS=$(basename "$1" .java)
        shift 1
    elif [[ -n "$LAST_JAVA_CLASS" ]]; then
        CLASS="$LAST_JAVA_CLASS"
    else
        echo "Error: No Java class specified and no last compiled class."
        return 1
    fi
    echo "Running Java class: $CLASS"
    podman exec -w /workspace java-dev java "$CLASS" "$@"
}

# Go
gbuild() {
    FILE=$(basename "$1")
    BIN=$(basename "$1" .go)
    HOST_PATH=$(realpath "$1")
    echo "Building Go file: $FILE -> $BIN"
    podman cp "$HOST_PATH" go-dev:/workspace/"$FILE"
    podman exec -w /workspace go-dev go build -o "$BIN" "$FILE"
    LAST_GO_BINARY="$BIN"
}

grun() {
    if [[ -n "$1" ]]; then
        BIN="$1"
        shift 1
    elif [[ -n "$LAST_GO_BINARY" ]]; then
        BIN="$LAST_GO_BINARY"
    else
        echo "Error: No Go binary specified and no last compiled binary."
        return 1
    fi
    echo "Running Go binary: $BIN"
    podman exec -w /workspace go-dev "./$BIN" "$@"
}

# C++
cbuild() {
    FILE=$(basename "$1")
    BIN=$(basename "$1" .cpp)
    HOST_PATH=$(realpath "$1")
    echo "Building C++ file: $FILE -> $BIN"
    podman cp "$HOST_PATH" cpp-dev:/workspace/"$FILE"
    podman exec -w /workspace cpp-dev g++ -std=c++20 -O2 -Wall -o "$BIN" "$FILE"
    LAST_CPP_BINARY="$BIN"
}

crun() {
    if [[ -n "$1" ]]; then
        BIN="$1"
        shift 1
    elif [[ -n "$LAST_CPP_BINARY" ]]; then
        BIN="$LAST_CPP_BINARY"
    else
        echo "Error: No C++ binary specified and no last compiled binary."
        return 1
    fi
    echo "Running C++ binary: $BIN"
    podman exec -w /workspace cpp-dev "./$BIN" "$@"
}

# ------------------- Success Message ------------------- #
echo "Polyglot Podman environment is ready!"
echo "You can now use the following functions:"
echo "  Java:   jcompile <file>, jrun [class or last]"
echo "  Go:     gbuild <file>, grun [binary or last]"
echo "  C++:    cbuild <file>, crun [binary or last]"

