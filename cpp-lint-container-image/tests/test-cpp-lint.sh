#!/bin/sh
set -eu

echo "Run test..."

git --version
curl --version
doxygen --version

cat > /tmp/bug.c <<'CODE'
int main(void) { int a[2]; a[2] = 1; return a[0]; }
CODE

if cppcheck --quiet --error-exitcode=1 /tmp/bug.c; then
  echo "Error: cppcheck did not report the out of bounds write. Test failed."
  exit 1
fi

echo "OK: cppcheck and doxygen are working."
