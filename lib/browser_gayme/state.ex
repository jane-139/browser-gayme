defmodule BrowserGayme.State do
  use GenServer
  
  alias BrowserGayme.{Accounts, Rooms}
  
  defstruct [users: %{}, rooms: %{}]
  
  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  def join(user_id, username, room_id) do
    GenServer.call(__MODULE__, {:user_join, user_id, username, room_id})
  end

  def get_rooms do
    GenServer.call(__MODULE__, :get_rooms)
  end

  def change_room(new_room_id) do
    GenServer.call(__MODULE__, {:change_room, new_room_id})
  end

  def send_chat_message(tab, message) do
    GenServer.call(__MODULE__, {:send_event, :chat, tab, message})
  end
  
  @impl true
  def init(_opts) do
    {:ok, %__MODULE__{}, {:continue, :initial_load}}
  end

  @impl true
  def handle_continue(:initial_load, state) do
    rooms =
      Rooms.list_rooms_with_connections()
      |> Enum.map(fn room ->
        connections =
          [room.connections, room.inverse_connections]
          |> Enum.map(&Enum.map(&1, fn conn -> conn.id end))
          |> List.flatten()

        room_data =
          room
          |> Map.take([:loc_x, :loc_y, :name, :description])
          |> Map.put(:connections, connections)
          |> Map.put(:users, MapSet.new())

        {room.id, room_data}
      end)
      |> Map.new()
    {:noreply, %{state | rooms: rooms}}
  end

  @impl true
  def handle_call({:user_join, user_id, username, room_id}, {pid, _}, state) do
    Process.monitor(pid)
    state =
      state
      |> Map.update!(:users, &Map.put(&1, pid, %{id: user_id, room: room_id, name: username}))
      |> update_in([Access.key!(:rooms), room_id, :users], &MapSet.put(&1, pid))
    room = state.rooms[room_id]
    lv_room = room_to_liveview(state, room)
    
    send_to_all_except(
      room.users,
      pid,
      {:action, {:set_room, lv_room}})
    send_room_state(state, room_id)

    event = [
      {"user", state.users[pid].name},
      {"standard", "is gaining lucidity."}
    ]
    send_to_all_except(room.users, pid, {:new_event, "Room", event})
    
    {:reply, lv_room, state}
  end

  def handle_call(:get_rooms, {pid, _}, state) do
    p_loc_room_id = state.users[pid].room
    rooms =
      state.rooms
      |> Enum.map(fn {id, room} ->
        room
        |> Map.put(:id, id)
        |> Map.put(:p_loc, p_loc_room_id == id)
        |> Map.put(:movable, p_loc_room_id in room.connections)
      end)
    {:reply, rooms, state}
  end

  def handle_call({:change_room, new_room_id}, {pid, _}, state) do
    user = state.users[pid]
    if user.room in state.rooms[new_room_id].connections do
      Task.start(fn -> Accounts.change_room(user.id, new_room_id) end)
      state =
        state
        |> put_in([Access.key!(:users), pid, :room], new_room_id)
        |> update_in([Access.key!(:rooms), user.room, :users], &MapSet.delete(&1, pid))
        |> update_in([Access.key!(:rooms), new_room_id, :users], &MapSet.put(&1, pid))

      send_changeroom_actions(state, pid, user, new_room_id)
      new_room = state.rooms[new_room_id]
      return = {:ok, room_to_liveview(state, new_room), new_room.connections}
      {:reply, return, state}
    else
      {:reply, :error, state}
    end
  end

  def handle_call({:send_event, :chat, tab, message}, {pid, _}, state) do
    user = state.users[pid]
    room = state.rooms[user.room]
    event = [
      {"user", user.name},
      {"standard", "said,"},
      {"chat", "\"#{message}\""}
    ]
    send_to_all_except(room.users, pid, {:new_event, tab, event})
    {:reply, :ok, state}
  end

  @impl true
  def handle_info({:DOWN, _ref, :process, pid, _reason}, state) do
    user = state.users[pid]
    room_id = user.room
    username = user.name
    state =
      state
      |> Map.update!(:users, &Map.delete(&1, pid))
      |> update_in([Access.key!(:rooms), room_id, :users], &MapSet.delete(&1, pid))
    room = state.rooms[room_id]
    lv_room = room_to_liveview(state, room)
    
    send_to_all(room.users, {:action, {:set_room, lv_room}})
    send_room_state(state, room_id)

    event = [
      {"user", username},
      {"standard", "has started dozing off..."}
    ]
    send_to_all(room.users, {:new_event, "Room", event})
    
    {:noreply, state}
  end

  defp send_changeroom_actions(state, pid, user, new_room_id) do
    old_room = state.rooms[user.room]
    new_room = state.rooms[new_room_id]

    old_room_liveview = room_to_liveview(state, old_room)
    new_room_liveview = room_to_liveview(state, new_room)

    send_room_state(state, user.room)
    send_room_state(state, new_room_id)
    send_to_all(
      old_room.users,
      {:action, {:set_room, old_room_liveview}})
    send_to_all_except(
      new_room.users,
      pid,
      {:action, {:set_room, new_room_liveview}})

    direction = get_direction(old_room, new_room)
    inverse_direction = get_direction(new_room, old_room)
    from_event = [
      {"user", user.name},
      {"standard", "leaves to the"},
      {"direction", direction}
    ]
    to_event = [
      {"user", user.name},
      {"standard", "arrives from the"},
      {"direction", inverse_direction}
    ]
    send_to_all(old_room.users, {:new_event, "Room", from_event})
    send_to_all_except(new_room.users, pid, {:new_event, "Room", to_event})
  end

  defp send_room_state(state, id) do
    room = state.rooms[id]
    users = Map.keys(state.users)
    command = if MapSet.size(room.users) > 0, do: :occupy, else: :vacate
    send_to_all(users, {:action, {command, id}})
  end

  defp send_to_all(pids, message), do: Enum.each(pids, &send(&1, message))
  
  defp send_to_all_except(pids, except, message) do
    pids
    |> MapSet.delete(except)
    |> Enum.each(&send(&1, message))
  end

  defp room_to_liveview(state, room) do
    room
    |> Map.take([:name, :description])
    |> Map.put(:users, Enum.map(room.users, &(state.users[&1].name)))
  end

  defp get_direction(old_room, new_room) do
    dx = new_room.loc_x - old_room.loc_x
    dy = new_room.loc_y - old_room.loc_y
    cond do
      dx > 0 ->
        cond do
          dy > 0 -> "southeast"
          dy < 0 -> "northeast"
          true -> "east"
        end
      dx < 0 ->
        cond do
          dy > 0 -> "southwest"
          dy < 0 -> "northwest"
          true -> "west"
        end
      true ->
        cond do
          dy > 0 -> "south"
          true -> "north"
        end
    end
  end
end
