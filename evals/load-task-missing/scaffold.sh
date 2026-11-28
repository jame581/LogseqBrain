#!/bin/sh
# Build ./graph from the shared fixture plus fixtures/overlays/task-missing. Runs outside the sandbox.
here=$(dirname "$0")
exec sh "$here/../fixtures/materialize.sh" graph "$here/../fixtures/overlays/task-missing"
