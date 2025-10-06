defmodule Kawe.Courses.Course do
  use Ecto.Schema
  import Ecto.Changeset

  schema "courses" do
    field :name, :string
    field :description, :string
    field :active, :boolean, default: false
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(course, attrs, user_scope) do
    course
    |> cast(attrs, [:name, :description, :active])
    |> validate_required([:name, :description, :active])
    |> put_change(:user_id, user_scope.user.id)
  end
end
