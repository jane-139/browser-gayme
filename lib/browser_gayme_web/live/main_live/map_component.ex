defmodule BrowserGaymeWeb.MainLive.MapComponent do
  use BrowserGaymeWeb, :live_component

  alias BrowserGayme.Rooms
  
  def mount(socket) do
    {:ok, socket}
  end

  def update(assigns, socket) do
    if Map.has_key?(socket.assigns[:streams] || %{}, :map) do
      {:ok, socket}
    else
      room_id = assigns.room.id
      map_data = Rooms.rooms_with_connections() |> process_room_data(room_id)

      socket =
        socket
        |> stream(:map, map_data |> set_movable())
      
      {:ok, socket}
    end
  end

  def process_room_data(rooms, player_room_id) do
    rooms
    |> Enum.map(&Map.take(&1, [:id, :loc_x, :loc_y, :connections, :users]))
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
    <div>
        <div class="panel map-frame" id="map-container" phx-hook=".Map">
            <div phx-update="stream" id="map" class="map hidden">
                <div
                    :for={{dom_id, room} <- @streams.map}
                    class={get_room_class(room)}
                    id={dom_id}
                    style={"grid-row: #{room.loc_y}; grid-column: #{room.loc_x}"}
                    phx-click="change-room"
                    phx-value-id={room.id}
                >
                    <div
                        :for={to <- room.connections}
                        data-to={to}
                        class="to-id"
                    ></div>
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

                 // Handle room changes from server
                 window.addEventListener("phx:move-room", function(e) {
                     document.querySelector(".room-p-loc").classList.remove("room-p-loc")
                     document.querySelectorAll(".room-movable").forEach(e => {
                         e.classList.remove("room-movable")
                     })

                     document.getElementById("map-" + e.detail.p_loc).classList.add("room-p-loc")

                     e.detail.connections.forEach(id => {
                         document.getElementById("map-" + id).classList.add("room-movable")
                     })
                 })

                 window.addEventListener("phx:vacate-room", function(e) {
                     console.log("map-" + e.detail.id)
                     document.getElementById("map-" + e.detail.id).classList.remove("room-occupied")
                 })

                 window.addEventListener("phx:occupy-room", function(e) {
                     console.log("map-" + e.detail.id)
                     document.getElementById("map-" + e.detail.id).classList.add("room-occupied")
                 })
             }
         }
        </script>
    </div>
    """
  end

  def get_room_class(room) do
    "room" <> get_p_loc_class(room) <> get_movable_class(room) <> get_occupied_class(room)
  end

  def get_p_loc_class(room) do
    if room.p_loc, do: " room-p-loc", else: ""
  end

  def get_movable_class(room) do
    if room.movable, do: " room-movable", else: ""
  end

  def get_occupied_class(room) do
    if room.users != [], do: " room-occupied", else: ""
  end
end
