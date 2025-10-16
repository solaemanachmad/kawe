defmodule Kawe.Courses.Program do
  use Ecto.Schema
  import Ecto.Changeset
  alias Kawe.Courses.Unit

  schema "programs" do
    field :name, :string
    field :description, :string

    belongs_to :unit, Unit

    timestamps()
  end

  def changeset(program, attr) do
    program
    |> cast(attr, [:name, :description])
    |> validate_required([:name])
  end

end
