defmodule BrowserGaymeWeb.MainLive.EventsComponent do
  use BrowserGaymeWeb, :live_component

  def mount(socket), do: {:ok, socket}
  def update(_assigns, socket), do: {:ok, socket}

  def render(assigns) do
    ~H"""
    <div class="panel panel-connect-right"></div>
    """
  end
end
