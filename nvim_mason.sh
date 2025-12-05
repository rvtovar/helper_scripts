#!/bin/bash

PACKAGES=(
  "lua-language-server"
  "php-cs-fixer"
  "codelldb"
  "ruff"
  "css-lsp"
  "clangd"
  "prettier"
  "clang-format"
  "vim-language-server"
  "html-lsp"
  "stylua"
  "shfmt"
  "intelephense"
  "pyright"
  "puppet-editor-services"
  "xmlformatter"
  "black"
  "sql-formatter"
)

for pkg in "${PACKAGES[@]}"; do
  nvim --headless +"MasonInstall $pkg" +qall
done
