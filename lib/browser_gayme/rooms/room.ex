defmodule BrowserGayme.Rooms.Room do
  use Ecto.Schema
  import Ecto.Changeset

  schema "rooms" do
    field :loc_x, :integer
    field :loc_y, :integer

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(room, attrs) do
    room
    |> cast(attrs, [:loc_x, :loc_y])
    |> validate_required([:loc_x, :loc_y])
  end
end
