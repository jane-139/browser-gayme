defmodule BrowserGaymeWeb.MapLive do
  use BrowserGaymeWeb, :live_view

  alias BrowserGayme.Rooms

  def mount(_params, _session, socket) do
    player_room_id = socket.assigns.current_scope.user.room.id
    map_data = Rooms.rooms_with_connections() |> process_room_data(player_room_id)

    {:ok, stream(socket, :map, map_data |> set_movable())}
  end

  def process_room_data(rooms, player_room_id) do
    rooms
    |> Enum.map(&Map.take(&1, [:id, :loc_x, :loc_y, :connections]))
    |> Enum.map(
      &Map.update!(&1, :connections, fn conns ->
        Enum.map(conns, fn conn -> conn.id end)
      end)
    )
    |> Enum.map(fn map ->
      Map.put(map, :p_loc, map.id == player_room_id)
    end)
  end

  def set_movable(map_data) do
    p_loc = Enum.find(map_data, & &1[:p_loc])
    result = Enum.map(map_data, &Map.put(&1, :movable, p_loc.id in &1[:connections]))

    Enum.reduce(
      p_loc.connections,
      result,
      &Enum.map(&2, fn
        %{id: ^&1} = room -> %{room | movable: true}
        room -> room
      end)
    )
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.map map={@streams.map} />
    </Layouts.app>
    """
  end

  def map(assigns) do
    ~H"""
    <div class="frame" id="map-container" phx-hook=".Map">
      <div phx-update="stream" id="map" class="map hidden">
        <div
          :for={{dom_id, room} <- @map}
          class={get_room_class(room)}
          id={dom_id}
          style={"grid-row: #{room.loc_y}; grid-column: #{room.loc_x}"}
        >
          <div :for={to <- room.connections} data-to={to} class="to-id"></div>
        </div>
        <svg id="room-connections"></svg>
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Map">
      export default {
          mounted() {
              // Handle click and dragging
              const map_container = this.el
              const map = document.getElementById("map")
              var mouseDown = false
              var offset = [0, 0]

              map_container.addEventListener('mousedown', function(e) {
                  mouseDown = true
                  offset = [
                      map.offsetLeft - e.clientX,
                      map.offsetTop - e.clientY
                  ]
              })

              document.addEventListener('mouseup', function() {
                  mouseDown = false
              })

              document.addEventListener('mousemove', function(e) {
                  e.preventDefault()
                  const rect = map_container.getBoundingClientRect();
                  if (mouseDown) {
                      map.style.left = (e.clientX - rect.left + offset[0]) + 'px'
                      map.style.top = (e.clientY - rect.top + offset[1]) + 'px'
                  }
              })

              // Draw room connections
              function get_center(element) {
                  return [
                      element.offsetLeft + element.offsetWidth / 2,
                      element.offsetTop + element.offsetHeight / 2
                  ]
              }
              
              for (const to_id of document.querySelectorAll(".to-id")) {
                  const parent = to_id.parentElement
                  const target = document.getElementById("map-" + to_id.dataset.to)
                  const parent_center = get_center(parent)
                  const target_center = get_center(target)

                  const line = document.createElementNS(
                      'http://www.w3.org/2000/svg',
                      'line'
                  )
                  line.setAttribute('x1', parent_center[0])
                  line.setAttribute('y1', parent_center[1])
                  line.setAttribute('x2', target_center[0])
                  line.setAttribute('y2', target_center[1])
                  document.getElementById('room-connections').appendChild(line)
              }

              // Center player position
              const p_loc = document.querySelector(".room-p-loc")
              const style_start = "calc(50% - var(--room-size) - "
              const style_end = "px)"
              map.style.left = style_start + p_loc.offsetLeft + style_end
              map.style.top = style_start + p_loc.offsetTop + style_end

              // Unhide map
              map.classList.remove("hidden")
          }
      }
    </script>
    """
  end

  def get_room_class(room) do
    "room" <> get_p_loc_class(room) <> get_movable_class(room)
  end

  def get_p_loc_class(room) do
    if room.p_loc, do: " room-p-loc", else: ""
  end

  def get_movable_class(room) do
    if room.movable, do: " room-movable", else: ""
  end
end
