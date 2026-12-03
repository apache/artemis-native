#!/usr/bin/env bash
# Licensed to the Apache Software Foundation (ASF) under one
# or more contributor license agreements.  See the NOTICE file
# distributed with this work for additional information
# regarding copyright ownership.  The ASF licenses this file
# to you under the Apache License, Version 2.0 (the
# "License"); you may not use this file except in compliance
# with the License.  You may obtain a copy of the License at
#
#   http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied.  See the License for the
# specific language governing permissions and limitations
# under the License.

./scripts/cleanup-cmake.sh

docker build -f src/main/docker/Dockerfile-fedora -t artemis-native-builder .

# If the native library was already cross-compiled on the host, just run tests.
# Otherwise, compile inside the container first.
# The .m2 repository is mapped to avoid re-downloading dependencies.
if [ -f "$PWD/target/lib/linux-amd64/libartemis-native-64.so" ]; then
  echo "Using existing native library from target/lib/linux-amd64"
  docker run --rm -v $PWD/target:/work/target:Z -v $HOME/.m2/repository/:/root/.m2/repository:Z artemis-native-builder bash -c "mvn test && chown -R $(id -u):$(id -g) /work/target/lib /root/.m2/repository"
else
  echo "Native library not found, compiling inside the container"
  docker run --rm -v $PWD/target:/work/target:Z -v $HOME/.m2/repository/:/root/.m2/repository:Z artemis-native-builder bash -c "mvn generate-sources && ./scripts/compile-native.sh && mvn test && chown -R $(id -u):$(id -g) /work/target /root/.m2/repository"
fi
