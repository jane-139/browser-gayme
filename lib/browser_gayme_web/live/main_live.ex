defmodule BrowserGaymeWeb.MainLive do
  use BrowserGaymeWeb, :live_view

  alias BrowserGaymeWeb.MainLive.MapComponent
  alias BrowserGayme.Accounts
  alias BrowserGayme.Rooms
  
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

  def handle_event("change-room", %{"id" => room_id}, socket) do
    user =
      socket.assigns.current_scope.user
      |> Accounts.move_player(String.to_integer(room_id))
    socket =
      socket
      |> update(:current_scope, &(%{&1 | user: user}))
      |> push_event("move-room", %{
        p_loc: user.room.id,
        connections: Rooms.all_connection_ids(user.room)
      })
    {:noreply, socket}
  end
end
