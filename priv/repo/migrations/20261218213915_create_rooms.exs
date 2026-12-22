defmodule BrowserGayme.Repo.Migrations.CreateRooms do
  use Ecto.Migration

  def change do
    create table(:rooms) do
      add :loc_x, :integer, null: false
      add :loc_y, :integer, null: false
      add :name, :string, null: false, default: "EMPTY ROOM"
      add :description, :string, null: false, default: "EMPTY DESCRIPTION"

      timestamps(type: :utc_datetime)
    end
  end
end
