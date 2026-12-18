defmodule BrowserGayme.RoomsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `BrowserGayme.Rooms` context.
  """

  @doc """
  Generate a room.
  """
  def room_fixture(attrs \\ %{}) do
    {:ok, room} =
      attrs
      |> Enum.into(%{
        loc_x: 42,
        loc_y: 42
      })
      |> BrowserGayme.Rooms.create_room()

    room
  end
end
