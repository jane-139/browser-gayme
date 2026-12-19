defmodule BrowserGayme.RoomsTest do
  use BrowserGayme.DataCase

  alias BrowserGayme.Rooms

  describe "rooms" do
    alias BrowserGayme.Rooms.Room

    import BrowserGayme.RoomsFixtures

    @invalid_attrs %{loc_x: nil, loc_y: nil}

    test "list_rooms/0 returns all rooms" do
      room = room_fixture()
      assert Rooms.list_rooms() == [room]
    end

    test "get_room!/1 returns the room with given id" do
      room = room_fixture()
      assert Rooms.get_room!(room.id) == room
    end

    test "create_room/1 with valid data creates a room" do
      valid_attrs = %{loc_x: 42, loc_y: 42}

      assert {:ok, %Room{} = room} = Rooms.create_room(valid_attrs)
      assert room.loc_x == 42
      assert room.loc_y == 42
    end

    test "create_room/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Rooms.create_room(@invalid_attrs)
    end

    test "update_room/2 with valid data updates the room" do
      room = room_fixture()
      update_attrs = %{loc_x: 43, loc_y: 43}

      assert {:ok, %Room{} = room} = Rooms.update_room(room, update_attrs)
      assert room.loc_x == 43
      assert room.loc_y == 43
    end

    test "update_room/2 with invalid data returns error changeset" do
      room = room_fixture()
      assert {:error, %Ecto.Changeset{}} = Rooms.update_room(room, @invalid_attrs)
      assert room == Rooms.get_room!(room.id)
    end

    test "delete_room/1 deletes the room" do
      room = room_fixture()
      assert {:ok, %Room{}} = Rooms.delete_room(room)
      assert_raise Ecto.NoResultsError, fn -> Rooms.get_room!(room.id) end
    end

    test "change_room/1 returns a room changeset" do
      room = room_fixture()
      assert %Ecto.Changeset{} = Rooms.change_room(room)
    end
  end
end
