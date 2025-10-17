defmodule Kawe.Courses.Program do
  use Ecto.Schema
  import Ecto.Changeset
  alias Kawe.Courses.Unit

  schema "programs" do
    field :name, :string
    field :description, :string
    field :active, :boolean, default: true

    belongs_to :unit, Unit

    timestamps()
  end

  def changeset(program, attrs) do
    program
    |> cast(attrs, [:name, :description, :unit_id, :active])
    |> validate_required([:name, :unit_id])
  end
end
