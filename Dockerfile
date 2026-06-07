FROM node:24-alpine

RUN apk update && apk add bash curl git && adduser -D -s /bin/bash datasworn
USER datasworn

RUN curl -fsSL https://bun.sh/install | bash
ENV PATH="$PATH:/home/datasworn/.bun/bin"

RUN git clone https://github.com/tbsvttr/datasworn.git /home/datasworn/datasworn
WORKDIR /home/datasworn/datasworn

RUN bun install

COPY --chown=datasworn:datasworn mkconfig.ts mkconfig.ts
COPY --chown=datasworn:datasworn --chmod=755 entrypoint.sh entrypoint.sh

ENTRYPOINT ["./entrypoint.sh"]