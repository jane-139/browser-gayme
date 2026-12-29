defmodule BrowserGaymeWeb.MainLive.EventsComponent do
  use BrowserGaymeWeb, :live_component

  alias BrowserGayme.State
  alias BrowserGaymeWeb.MainLive.EventsComponent.Viewer
  
  def mount(socket) do
    socket =
      socket
      |> assign(:tabs, Enum.with_index(["Room"]))
      |> assign(:active_tab, 0)
    
    {:ok, socket}
  end

  def update(%{new_event: {tab, event}} = assigns, socket) do
    append_event(tab, event, false)
    {:ok, socket}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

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
        <.live_component
            :for={{name, index} <- @tabs}
            module={Viewer}
            id={name}
            name={name}
            is_active={index == @active_tab}
        />
        <input
            id="event-input"
            phx-hook=".EventInput"
            phx-keydown="send"
            phx-target={@myself}
            phx-key="Enter"/>
        <script :type={Phoenix.LiveView.ColocatedHook} name=".EventInput">
         export default {
             mounted() {
                 const el = this.el
                 window.addEventListener("phx:clear-input", function(e) {
                     el.value = ""
                 })
             }
         }
        </script>
    </div>
    """
  end

  def append_event(tab, event, right?) do
    send_update(Viewer, id: tab, new_event: {event, right?})
  end

  def handle_event("tab-change", %{"target" => index}, socket) do
    {:noreply, assign(socket, :active_tab, String.to_integer(index))}
  end

  def handle_event("send", %{"value" => message}, socket) do
    event = [
      {"standard", "You said,"},
      {"chat", "\"#{message}\""}
    ]
    append_event("Room", event, true)
    State.send_chat_message("Room", message)
    {:noreply, push_event(socket, "clear-input", %{})}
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

  def update(%{new_event: {fragments, right}} = assigns, socket) do
    id = socket.private.event_counter
    event = %{id: id, fragments: fragments, right: right}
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
    <div
        phx-update="stream"
        id={@name}
        class={["event-container", not @is_active && "removed"]}>
        <p
            :for={{dom_id, event} <- @streams.events}
            id={dom_id}
            class={["event", event.right && "right"]}>
            <span
                :for={{type, fragment} <- event.fragments}
                class={"text-#{type}"}>
                {fragment}
            </span>
        </p>
    </div>
    """
  end
end
