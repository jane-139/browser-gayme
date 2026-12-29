defmodule BrowserGaymeWeb.MainLive do
  use BrowserGaymeWeb, :live_view

  alias BrowserGaymeWeb.MainLive.{MapComponent, RoomComponent, ItemsComponent, EventsComponent}
  alias BrowserGayme.State
  
  def mount(_params, _session, socket) do
    socket =
      if connected?(socket) do
        user = socket.assigns.current_scope.user
        room = State.join(user.id, user.email, user.room_id)
        assign(socket, :room, room)
      else
        assign(socket, :room, nil)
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
                />
                <ItemsComponent.items room={@room}/>
                <.live_component
                    module={EventsComponent}
                    id="events"
                />
            </div>
            <RoomComponent.room_description room={@room}/>
        </div>
    </Layouts.app>
    """
  end

  def handle_event("change-room", %{"id" => room_id}, socket) do
    socket = case State.change_room(String.to_integer(room_id)) do
      {:ok, room, connections} ->
        socket
        |> push_event("move-room", %{p_loc: room_id, connections: connections})
        |> assign(:room, room)
      :error -> socket
    end
    {:noreply, socket}
  end

  def handle_info({:action, msg}, socket) do
    socket =
      case msg do
        {:set_room, room} -> assign(socket, :room, room)
        {:occupy, id} -> push_event(socket, "occupy-room", %{id: id})
        {:vacate, id} -> push_event(socket, "vacate-room", %{id: id})
      end
    {:noreply, socket}
  end

  def handle_info({:new_event, tab, event}, socket) do
    send_update(EventsComponent, id: "events", new_event: {tab, event})
    {:noreply, socket}
  end
end
