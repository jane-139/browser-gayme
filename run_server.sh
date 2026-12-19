#!/bin/sh
mix ecto.create
mix ecto.reset
mix phx.server
