FROM --platform=$TARGETPLATFORM python:3.11-alpine3.19

ARG TARGETPLATFORM

RUN apk add --no-cache openssl

COPY requirements.txt .

RUN apk add --no-cache --virtual build-deps \
    openssl-dev libffi-dev musl-dev gcc rust cargo git && \
    pip install --no-cache-dir -r requirements.txt --break-system-packages && \
    apk del build-deps

RUN mkdir -p /etc/pykmip \
    && mkdir -p /etc/pykmip/policy \
    && mkdir -p /var/lib/certs \
    && mkdir -p /var/lib/state

COPY assets/server.conf /etc/pykmip

COPY assets/policy.json /etc/pykmip/policy

COPY config.sh /etc/pykmip

COPY assets/init.sh /bin/init.sh

RUN chmod 755 /bin/init.sh

EXPOSE 5696

ENTRYPOINT /bin/init.sh
