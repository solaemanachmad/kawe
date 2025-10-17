defmodule Kawe.Courses do
  @moduledoc """
  The Courses context.
  """

  import Ecto.Query, warn: false
  alias Kawe.Repo

  alias Kawe.Courses.Unit
  alias Kawe.Courses.Program
  alias Kawe.Accounts.Scope

  @doc """
  Subscribes to scoped notifications about any unit changes.

  The broadcasted messages match the pattern:

    * {:created, %Unit{}}
    * {:updated, %Unit{}}
    * {:deleted, %Unit{}}

  """
  def subscribe_units(%Scope{} = scope) do
    key = scope.user.id

    Phoenix.PubSub.subscribe(Kawe.PubSub, "user:#{key}:units")
  end

  defp broadcast_unit(%Scope{} = scope, message) do
    key = scope.user.id

    Phoenix.PubSub.broadcast(Kawe.PubSub, "user:#{key}:units", message)
  end

  @doc """
  Returns the list of units.

  ## Examples

      iex> list_units(scope)
      [%Unit{}, ...]

  """
  def list_units(%Scope{} = scope) do
    Repo.all_by(Unit, user_id: scope.user.id)
  end

  @doc """
  Gets a single unit.

  Raises `Ecto.NoResultsError` if the Unit does not exist.

  ## Examples

      iex> get_unit!(scope, 123)
      %Unit{}

      iex> get_unit!(scope, 456)
      ** (Ecto.NoResultsError)

  """
  def get_unit!(%Scope{} = scope, id) do
    Repo.get_by!(Unit, id: id, user_id: scope.user.id)
  end

  @doc """
  Creates a unit.

  ## Examples

      iex> create_unit(scope, %{field: value})
      {:ok, %Unit{}}

      iex> create_unit(scope, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_unit(%Scope{} = scope, attrs) do
    with {:ok, unit = %Unit{}} <-
           %Unit{}
           |> Unit.changeset(attrs, scope)
           |> Repo.insert() do
      broadcast_unit(scope, {:created, unit})
      {:ok, unit}
    end
  end

  @doc """
  Updates a unit.

  ## Examples

      iex> update_unit(scope, unit, %{field: new_value})
      {:ok, %Unit{}}

      iex> update_unit(scope, unit, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_unit(%Scope{} = scope, %Unit{} = unit, attrs) do
    true = unit.user_id == scope.user.id

    with {:ok, unit = %Unit{}} <-
           unit
           |> Unit.changeset(attrs, scope)
           |> Repo.update() do
      broadcast_unit(scope, {:updated, unit})
      {:ok, unit}
    end
  end

  @doc """
  Deletes a unit.

  ## Examples

      iex> delete_unit(scope, unit)
      {:ok, %Unit{}}

      iex> delete_unit(scope, unit)
      {:error, %Ecto.Changeset{}}

  """
  def delete_unit(%Scope{} = scope, %Unit{} = unit) do
    true = unit.user_id == scope.user.id

    with {:ok, unit = %Unit{}} <-
           Repo.delete(unit) do
      broadcast_unit(scope, {:deleted, unit})
      {:ok, unit}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking unit changes.

  ## Examples

      iex> change_unit(scope, unit)
      %Ecto.Changeset{data: %Unit{}}

  """
  def change_unit(%Scope{} = scope, %Unit{} = unit, attrs \\ %{}) do
    true = unit.user_id == scope.user.id

    Unit.changeset(unit, attrs, scope)
  end


  def subscribe_programs(%Scope{} = scope) do
    key = scope.user.id

    Phoenix.PubSub.subscribe(Kawe.PubSub, "user:#{key}:programs")
  end

  defp broadcast_programs(%Scope{} = scope, message) do
    key = scope.user.id

    Phoenix.PubSub.broadcast(Kawe.PubSub, "user:#{key}:programs", message)
  end

  @doc """
  Returns the list of programs for the given scope's user.
  """
  def list_programs(%Scope{} = scope) do
    Program
    |> join(:inner, [p], u in assoc(p, :unit))
    |> where([p, u], u.user_id == ^scope.user.id)
    |> preload([p, u], :unit)
    |> Repo.all()
  end

  def get_program!(%Scope{} = scope, id) do
    from(p in Program,
      join: u in assoc(p, :unit),
      where: p.id == ^id and u.user_id == ^scope.user.id,
      preload: [:unit]
    )
    |> Repo.one!()
  end

  def update_program(%Scope{} = scope, %Program{} = program, attrs) do
    program = get_program!(scope, program.id)

    with {:ok, program = %Program{}} <-
          program
          |> Program.changeset(attrs)
          |> Repo.update() do
      broadcast_programs(scope, {:updated, program})
      {:ok, program}
    end
  end

  def delete_program(%Scope{} = scope, %Program{} = program) do
    program = get_program!(scope, program.id)

    with {:ok, program = %Program{}} <-
          Repo.delete(program) do
      broadcast_programs(scope, {:deleted, program})
      {:ok, program}
    end
  end


  def create_program(%Scope{} = scope, attrs) do
    changeset =
      %Program{}
      |> Program.changeset(attrs)

    unit_id = Ecto.Changeset.get_field(changeset, :unit_id)
    if unit_id do
      try do
        case get_unit!(scope, unit_id) do
          %Unit{} ->
            with {:ok, program = %Program{}} <- Repo.insert(changeset) do
              program = Repo.preload(program, :unit)
              broadcast_programs(scope, {:created, program})
              {:ok, program}
            end
        end
      rescue
        Ecto.NoResultsError ->
          {:error, changeset |> Ecto.Changeset.add_error(:unit_id, "does not exist")}
      end
    else
      {:error, changeset |> Ecto.Changeset.add_error(:unit_id, "can't be blank")}
    end
  end

  def change_program(%Program{} = program, attrs \\ %{}) do
    Program.changeset(program, attrs)
  end

end
