defmodule BrowserGaymeWeb.MainLive.ItemsComponent do
  use Phoenix.Component

  def items(assigns) do
    ~H"""
    <div class="panel panel-padded panel-connect-right room-contents">
        <h1>People</h1>
        <ul :if={@room}>
            <li :for={user <- @room.users}>{user}</li>
        </ul>
    </div>
    """
  end
end
