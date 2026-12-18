defmodule BrowserGayme.Rooms.Connection do
  use Ecto.Schema
  import Ecto.Changeset

  schema "room_connections" do

    field :from_room, :id
    field :to_room, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(connection, attrs) do
    connection
    |> cast(attrs, [])
    |> validate_required([])
  end
end
