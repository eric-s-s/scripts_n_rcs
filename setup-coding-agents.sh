#! /bin/bash

if ! command -v plannotator > /dev/null 2>&1; then
  echo "plannotator not installed. installing"
  curl -fsSL https://plannotator.ai/install.sh | bash
fi

echo "add to opencode"
opencode plugin add @plannotator/opencode@latest

echo "add to claude"
claude plugin marketplace add backnotprop/plannotator
claude plugin install plannotator@plannotator

