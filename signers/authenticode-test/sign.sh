#!/bin/sh
# Signs every file listed in $SIGN_FILES, in place. It starts in the directory
# the listed paths are relative to. Any failure must end it with a non-zero
# status.
set -eu
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The throwaway certificate carries the requested name. A real signer would
# pass that name, and its credentials, to the signing service.
openssl req -x509 -newkey rsa:2048 -nodes -days 1 \
  -subj "/CN=$SIGN_CERTIFICATE" -addext "extendedKeyUsage=codeSigning" \
  -keyout "$work/key.pem" -out "$work/cert.pem" 2>"$work/log" || { cat "$work/log"; exit 1; }

while IFS= read -r file; do
  echo "Signing $file as \"$SIGN_CERTIFICATE\" ($SIGN_PROFILE)"
  osslsigncode sign -certs "$work/cert.pem" -key "$work/key.pem" -h sha256 \
    -in "$file" -out "$work/signed"
  # The tool that runs this does not check signatures, so check them here.
  osslsigncode verify -CAfile "$work/cert.pem" -in "$work/signed" >"$work/log" 2>&1 || { cat "$work/log"; exit 1; }
  cat "$work/signed" >"$file"
  rm "$work/signed"
done <"$SIGN_FILES"
