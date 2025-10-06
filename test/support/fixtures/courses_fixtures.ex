defmodule Kawe.CoursesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Kawe.Courses` context.
  """

  @doc """
  Generate a course.
  """
  def course_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        active: true,
        description: "some description",
        name: "some name"
      })

    {:ok, course} = Kawe.Courses.create_course(scope, attrs)
    course
  end
end
