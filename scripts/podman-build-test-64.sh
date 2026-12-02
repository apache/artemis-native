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

# This will build and test the 64bit native library using podman

podman build -f src/main/docker/Dockerfile-debian -t artemis-native-builder .

# The native library is compiled inside the container to match its runtime libraries.
# The .m2 repository is mapped to avoid re-downloading dependencies.
if [[ $OSTYPE == 'darwin'* ]]; then
  # :Z is not working on mac
  podman run --rm -v $PWD/target/lib:/work/target/lib -v $HOME/.m2/repository/:/root/.m2/repository artemis-native-builder bash -c "mvn generate-sources && rm -f CMakeCache.txt && cmake -DCMAKE_VERBOSE_MAKEFILE=On . && make && mvn test"
else
  podman run --rm -v $PWD/target/lib:/work/target/lib:Z -v $HOME/.m2/repository/:/root/.m2/repository:Z artemis-native-builder bash -c "mvn generate-sources && rm -f CMakeCache.txt && cmake -DCMAKE_VERBOSE_MAKEFILE=On . && make && mvn test"
fi

# you could use it this way
#podman run -it --rm -v $PWD/target/lib:/work/target/lib:Z -v $HOME/.m2/repository/:/root/.m2/repository:Z artemis-native-builder bash
