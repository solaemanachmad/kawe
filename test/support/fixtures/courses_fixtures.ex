defmodule Kawe.CoursesFixtures do

  @doc """
  Generate a unit.
  """
  def unit_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        abbreviation: "some abbreviation",
        description: "some description",
        name: "some name"
      })

    {:ok, unit} = Kawe.Courses.create_unit(scope, attrs)
    unit
  end
end
