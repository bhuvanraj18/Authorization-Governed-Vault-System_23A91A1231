#!/bin/sh

# If arguments are passed, run them
if [ "$#" -gt 0 ]; then
  exec "$@"
fi

# Default behavior (if used as single container/script)
echo "No command specified."
