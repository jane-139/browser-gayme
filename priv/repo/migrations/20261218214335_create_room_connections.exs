defmodule BrowserGayme.Repo.Migrations.CreateRoomConnections do
  use Ecto.Migration

  def change do
    create table(:room_connections) do
      add :from_room, references(:rooms, on_delete: :delete_all), null: false
      add :to_room, references(:rooms, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:room_connections, [:from_room])
    create index(:room_connections, [:to_room])
  end
end
