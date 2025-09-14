#!/bin/bash
# Used from ./git/hooks/pre-commit

staged_files=$(git diff-index --cached --name-only HEAD)

# Check each staged file for the presence of my task marker in the diff.
for file in $staged_files; do
  if git diff --cached "$file" | grep -q "TODO: MUNC:"; then
    echo "Error: The text 'TODO: MUNC:' is not allowed in a commit. (file: $file)"
    exit 1
  fi
done

exit 0
