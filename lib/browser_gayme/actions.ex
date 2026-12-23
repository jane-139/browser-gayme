defmodule BrowserGayme.Actions do
  def subscribe, do: Phoenix.PubSub.subscribe(BrowserGayme.PubSub, "actions")
  def broadcast_actions(msg) do
    Phoenix.PubSub.broadcast(BrowserGayme.PubSub, "actions", {:action, msg})
  end
end
