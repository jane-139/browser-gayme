FROM elixir:1.19.6-alpine
RUN apk add inotify-tools build-base
RUN mix local.hex --force

WORKDIR /app
ENV MIX_ENV=dev
COPY mix.exs .
RUN mix deps.get
RUN mix deps.compile

COPY config ./config
COPY lib ./lib
COPY priv ./priv
COPY assets ./assets
COPY test ./test
RUN mix compile

COPY run_server.sh .
RUN chmod +x run_server.sh

CMD ["./run_server.sh"]
