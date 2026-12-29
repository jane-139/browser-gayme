defmodule BrowserGaymeWeb.MainLive.EventsComponent do
  use BrowserGaymeWeb, :live_component

  alias BrowserGaymeWeb.MainLive.EventsComponent.Viewer
  
  def mount(socket) do
    socket =
      socket
      |> assign(:tabs, Enum.with_index(["Room", "Test"]))
      |> assign(:active_tab, 0)

    if connected?(socket) do
      send_update(Viewer, id: "Room", new_event: {"Test message", false})
      send_update(Viewer, id: "Room", new_event: {"Right message", true})
      send_update(Viewer, id: "Test", new_event: {"Test message for test", false})
    end
    
    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <div class="panel panel-connect-right events">
        <div class="tabs">
            <div
                :for={{name, index} <- @tabs}
                class={@active_tab == index && "active"}
                phx-click="tab-change"
                phx-target={@myself}
                phx-value-target={index}>
                {name}
            </div>
        </div>
        <div class="event-container">
            <.live_component
                :for={{name, index} <- @tabs}
                module={Viewer}
                id={name}
                name={name}
                is_active={index == @active_tab}
            />
        </div>
        <input class="event-input"/>
    </div>
    """
  end

  def handle_event("tab-change", %{"target" => index}, socket) do
    {:noreply, assign(socket, :active_tab, String.to_integer(index))}
  end
end

defmodule BrowserGaymeWeb.MainLive.EventsComponent.Viewer do
  use BrowserGaymeWeb, :live_component

  def mount(socket) do
    socket =
      socket
      |> put_in([Access.key!(:private), :event_counter], 0)
      |> stream(:events, [])
    {:ok, socket}
  end

  def update(%{new_event: {event, right}} = assigns, socket) do
    id = socket.private.event_counter
    event = %{id: id, text: event, right: right}
    socket =
      socket
      |> assign(assigns)
      |> stream_insert(:events, event)
      |> update_in([Access.key!(:private), :event_counter], &(&1 + 1))
    {:ok, socket}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  def render(assigns) do
    ~H"""
    <div phx-update="stream" id={@name} class={not @is_active && "removed"}>
        <p
            :for={{dom_id, event} <- @streams.events}
            id={dom_id}
            class={event.right && "right"}>
            {event.text}
        </p>
    </div>
    """
  end
end
