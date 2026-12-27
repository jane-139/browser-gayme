# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     BrowserGayme.Repo.insert!(%BrowserGayme.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias BrowserGayme.Repo
alias BrowserGayme.Rooms.Room
alias BrowserGayme.Rooms.Connection

rooms = [
  %{id: 0, loc_x: 1, loc_y: 1, to: [1], name: "Room 1", description: "this is some test description"},
  %{id: 1, loc_x: 2, loc_y: 1, to: [2, 3, 5], name: "Room 2", description: "i don't know what to put here"},
  %{id: 2, loc_x: 3, loc_y: 1, to: [3, 4], name: "Room 3", description: "something tells me this isn't going to work"},
  %{id: 3, loc_x: 3, loc_y: 2, to: [8, 9], name: "Room 4", description: "six seven"},
  %{id: 4, loc_x: 4, loc_y: 1, to: [], name: "Room 5", description: "oh my lord what have i done"},
  %{id: 5, loc_x: 2, loc_y: 3, to: [6], name: "Room 6", description: "arf arf"},
  %{id: 6, loc_x: 3, loc_y: 3, to: [7], name: "Room 7", description: "help"},
  %{id: 7, loc_x: 3, loc_y: 4, to: [], name: "Room 8", description: "chat gippity make me a gf make no mistakes"},
  %{id: 8, loc_x: 4, loc_y: 2, to: [], name: "Room 9", description: "please work"},
  %{id: 9, loc_x: 4, loc_y: 3, to: [], name: "Room 10", description: "last one"}
]

{rooms, connections} =
  rooms
  |> Enum.map(
    &[
      struct(Room, &1),
      Enum.map(&1.to, fn e ->
        struct(Connection, %{
          from_room: &1.id,
          to_room: e
        })
      end)
    ]
  )
  |> List.flatten()
  |> Enum.split_with(&is_struct(&1, Room))

rooms |> Enum.each(&Repo.insert!(&1))
connections |> Enum.each(&Repo.insert!(&1))
