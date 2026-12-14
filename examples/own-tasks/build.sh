#!/bin/sh
# 課題 fix-slug を動かすイメージを作る。passk はイメージを作らないので、流す前に1回実行する。
#
#   sh build.sh
#
# イメージの名前は、tasks/fix-slug/task.toml の [environment] docker_image と同じにする。
# 中身は image/ のとおり：python:3.12-slim に、直す前のコード（image/repo/）を /app に置いたもの。
set -eu

image=passk-example/fix-slug:1

cd "$(dirname "$0")"
docker build -t "$image" image
echo "built $image"
