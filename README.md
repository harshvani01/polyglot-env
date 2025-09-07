# polyglot-env
create a container based compilation and running env in a pod with podman ...

# Polyglot Dev Environment Setup

A simple **zero-configuration polyglot development environment** using Podman. This environment allows you to **compile and run Java, Go, and C++ code** seamlessly from your local machine, without manually configuring containers or workspaces.

---

## Features

- Fully self-contained **one-script setup** (`setup-polyglot-env.sh`).
- Creates a **single Podman pod** with three containers:
  - Java (`openjdk:21-jdk`)
  - Go (`golang:1.22`)
  - C++ (`gcc:15`)
- Mounts your local workspace into each container for **persistent files**.
- Provides convenient shell functions for compiling and running code:
  - Java: `jcompile`, `jrun`
  - Go: `gbuild`, `grun`
  - C++: `cbuild`, `crun`
- Supports running files from **any local directory**.

---

## Prerequisites

- [Podman](https://podman.io/) installed and working.
- Bash shell (`/bin/bash`).
- Basic familiarity with Git (optional, if using this repo).

> **Note:** The script automatically creates workspace directories in your home folder if they don’t exist.

---

## Setup

1. Clone this repository (or download the script):

```bash
git clone https://github.com/harshvani01/polyglot-env.git
cd polyglot-env
```

2. Source the setup script:

```bash
source ./setup-polyglot-env.sh
```

- This will create the Podman pod and containers if they don’t already exist.
- It will also define the compile/run shell functions in your current session.

---

## Usage

### Java

Compile a file:

```bash
jcompile ~/path/to/HelloWorld.java
```

Run the compiled program (with optional arguments):

```bash
jrun HelloWorld arg1 arg2
```

### Go

Build a Go program:

```bash
gbuild ~/path/to/main.go
```

Run the last built Go program:

```bash
grun arg1 arg2
```

### C++

Build a C++ program:

```bash
cbuild ~/path/to/hello.cpp
```

Run the last built C++ program:

```bash
crun arg1 arg2
```

> All compiled executables are named after the source file’s base name and stored inside the container’s `/workspace`.

---

## Notes

- The environment is **persistent**: changes in `/workspace` are synced with your host directories.
- You can `stop` or `start` the pod using Podman commands:

```bash
podman pod stop polyglot-pod
podman pod start polyglot-pod
```

- Adding new languages (e.g., Python, Rust) is straightforward by adding another container in the script.

---

## License

MIT License — free to use and modify.
