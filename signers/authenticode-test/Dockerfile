# A stand-in for a real signing service: it signs Windows executables from
# Linux, with a certificate it makes up on the spot. Replace osslsigncode and
# sign.sh with the tool of the signing service.
FROM debian:bookworm-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssl osslsigncode \
 && rm -rf /var/lib/apt/lists/*
COPY sign.sh /signer/sign.sh
