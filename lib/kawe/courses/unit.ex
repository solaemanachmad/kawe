defmodule Kawe.Courses.Unit do
  use Ecto.Schema
  import Ecto.Changeset

  schema "units" do
    field :name, :string
    field :abbreviation, :string
    field :description, :string
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(unit, attrs, user_scope) do
    unit
    |> cast(attrs, [:name, :abbreviation, :description])
    |> validate_required([:name, :abbreviation, :description])
    |> put_change(:user_id, user_scope.user.id)
  end
end
