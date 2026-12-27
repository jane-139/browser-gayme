defmodule BrowserGaymeWeb.MainLive.ItemsComponent do
  use Phoenix.Component

  def items(assigns) do
    ~H"""
    <div class="panel panel-padded panel-connect-right room-contents">
        <h1>People</h1>
        <ul>
            <li :for={user <- @room.users}>{user.email}</li>
        </ul>
    </div>
    """
  end
end
