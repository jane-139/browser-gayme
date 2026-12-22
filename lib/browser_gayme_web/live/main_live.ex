defmodule BrowserGaymeWeb.MainLive do
  use BrowserGaymeWeb, :live_view

  alias BrowserGaymeWeb.MainLive.MapComponent
  
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
        <.live_component
            module={MapComponent}
            id="map"
            user={@current_scope.user}
        />
    </Layouts.app>
    """
  end
end
