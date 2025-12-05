#!/opt/homebrew/bin/bash

set -e

cp -r ~/.config/nvim ~/Scripts/cpp_cons/nvim

docker compose build

rm -rf ~/Scripts/cpp_cons/nvim
