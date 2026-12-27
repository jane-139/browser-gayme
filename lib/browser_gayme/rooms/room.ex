defmodule BrowserGayme.Rooms.Room do
  use Ecto.Schema
  import Ecto.Changeset

  alias BrowserGayme.Accounts.User
  alias BrowserGayme.Rooms.Connection

  schema "rooms" do
    field :loc_x, :integer
    field :loc_y, :integer
    field :name, :string
    field :description, :string

    has_many :users, User

    many_to_many :connections,
                 __MODULE__,
                 join_through: Connection,
                 join_keys: [from_room: :id, to_room: :id]

    many_to_many :inverse_connections,
                 __MODULE__,
                 join_through: Connection,
                 join_keys: [to_room: :id, from_room: :id]

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(room, attrs) do
    room
    |> cast(attrs, [:loc_x, :loc_y])
    |> validate_required([:loc_x, :loc_y])
  end
end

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
