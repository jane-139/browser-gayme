defmodule BrowserGaymeWeb.MainLive.RoomComponent do
  use Phoenix.Component

  def room_description(assigns) do
    ~H"""
    <div :if={@room} class="panel panel-connect-bottom panel-padded">
        <h1>{@room.name}</h1>
        <p>{@room.description}</p>
    </div>
    """
  end
end
