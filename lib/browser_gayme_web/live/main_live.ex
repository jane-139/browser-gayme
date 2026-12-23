defmodule BrowserGaymeWeb.MainLive do
  use BrowserGaymeWeb, :live_view

  alias BrowserGaymeWeb.MainLive.{MapComponent, RoomComponent, ItemsComponent, EventsComponent}
  alias BrowserGayme.{Accounts, Rooms, Actions}
  
  def mount(_params, _session, socket) do
    if connected?(socket) do
      id = socket.assigns.current_scope.user.room.id
      Actions.subscribe()
      Actions.broadcast_actions([{:occupy, id}])
    end
    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
        <div class="room-desc-flex">
            <div class="map-flex">
                <.live_component
                    module={MapComponent}
                    id="map"
                    room={@current_scope.user.room}
                />
                <ItemsComponent.items room={@current_scope.user.room}/>
                <.live_component
                    module={EventsComponent}
                    id="events"
                />
            </div>
            <RoomComponent.room_description room={@current_scope.user.room}/>
        </div>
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

  def handle_info({:action, msg}, socket) do
    socket = Enum.reduce(msg, socket, fn {type, id}, s ->
      user = socket.assigns.current_scope.user
      s = 
        if id == user.room.id do
          user = Accounts.get_room_users_update(user)
          update(s, :current_scope, &(%{&1 | user: user}))
        else
          s
        end
      case type do
        :vacate -> push_event(s, "vacate-room", %{id: id})
        :occupy ->
          cond do
            id != user.room.id -> push_event(s, "occupy-room", %{id: id})
            true -> s
          end
        :move -> s
      end
    end)
    {:noreply, socket}
  end
end
