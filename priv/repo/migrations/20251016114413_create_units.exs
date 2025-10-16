defmodule Kawe.Repo.Migrations.CreateUnits do
  use Ecto.Migration

  def change do
    create table(:units) do
      add :name, :string, null: false
      add :abbreviation, :string, null: false
      add :description, :text

      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:units, [:name])
    create unique_index(:units, [:abbreviation])
    create index(:units, [:user_id])

  end
end
