defmodule Kawe.Repo.Migrations.CreatePrograms do
  use Ecto.Migration

  def change do
    create table(:programs) do
      add :name, :string, null: false
      add :description, :text
      add :active, :boolean, default: true, null: false

      add :unit_id, references(:units, on_delete: :delete_all), null: false

      timestamps()
    end

    create unique_index(:programs, [:name])
    create index(:programs, [:unit_id])

  end
end
