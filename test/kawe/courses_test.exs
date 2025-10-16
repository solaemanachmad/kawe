defmodule Kawe.CoursesTest do
  use Kawe.DataCase

  alias Kawe.Courses

  describe "courses" do
    alias Kawe.Courses.Course

    import Kawe.AccountsFixtures, only: [user_scope_fixture: 0]
    import Kawe.CoursesFixtures

    @invalid_attrs %{active: nil, name: nil, description: nil}

    test "list_courses/1 returns all scoped courses" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      course = course_fixture(scope)
      other_course = course_fixture(other_scope)
      assert Courses.list_courses(scope) == [course]
      assert Courses.list_courses(other_scope) == [other_course]
    end

    test "get_course!/2 returns the course with given id" do
      scope = user_scope_fixture()
      course = course_fixture(scope)
      other_scope = user_scope_fixture()
      assert Courses.get_course!(scope, course.id) == course
      assert_raise Ecto.NoResultsError, fn -> Courses.get_course!(other_scope, course.id) end
    end

    test "create_course/2 with valid data creates a course" do
      valid_attrs = %{active: true, name: "some name", description: "some description"}
      scope = user_scope_fixture()

      assert {:ok, %Course{} = course} = Courses.create_course(scope, valid_attrs)
      assert course.active == true
      assert course.name == "some name"
      assert course.description == "some description"
      assert course.user_id == scope.user.id
    end

    test "create_course/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = Courses.create_course(scope, @invalid_attrs)
    end

    test "update_course/3 with valid data updates the course" do
      scope = user_scope_fixture()
      course = course_fixture(scope)
      update_attrs = %{active: false, name: "some updated name", description: "some updated description"}

      assert {:ok, %Course{} = course} = Courses.update_course(scope, course, update_attrs)
      assert course.active == false
      assert course.name == "some updated name"
      assert course.description == "some updated description"
    end

    test "update_course/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      course = course_fixture(scope)

      assert_raise MatchError, fn ->
        Courses.update_course(other_scope, course, %{})
      end
    end

    test "update_course/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      course = course_fixture(scope)
      assert {:error, %Ecto.Changeset{}} = Courses.update_course(scope, course, @invalid_attrs)
      assert course == Courses.get_course!(scope, course.id)
    end

    test "delete_course/2 deletes the course" do
      scope = user_scope_fixture()
      course = course_fixture(scope)
      assert {:ok, %Course{}} = Courses.delete_course(scope, course)
      assert_raise Ecto.NoResultsError, fn -> Courses.get_course!(scope, course.id) end
    end

    test "delete_course/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      course = course_fixture(scope)
      assert_raise MatchError, fn -> Courses.delete_course(other_scope, course) end
    end

    test "change_course/2 returns a course changeset" do
      scope = user_scope_fixture()
      course = course_fixture(scope)
      assert %Ecto.Changeset{} = Courses.change_course(scope, course)
    end
  end

  describe "units" do
    alias Kawe.Courses.Unit

    import Kawe.AccountsFixtures, only: [user_scope_fixture: 0]
    import Kawe.CoursesFixtures

    @invalid_attrs %{name: nil, description: nil, abbreviation: nil}

    test "list_units/1 returns all scoped units" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      unit = unit_fixture(scope)
      other_unit = unit_fixture(other_scope)
      assert Courses.list_units(scope) == [unit]
      assert Courses.list_units(other_scope) == [other_unit]
    end

    test "get_unit!/2 returns the unit with given id" do
      scope = user_scope_fixture()
      unit = unit_fixture(scope)
      other_scope = user_scope_fixture()
      assert Courses.get_unit!(scope, unit.id) == unit
      assert_raise Ecto.NoResultsError, fn -> Courses.get_unit!(other_scope, unit.id) end
    end

    test "create_unit/2 with valid data creates a unit" do
      valid_attrs = %{name: "some name", description: "some description", abbreviation: "some abbreviation"}
      scope = user_scope_fixture()

      assert {:ok, %Unit{} = unit} = Courses.create_unit(scope, valid_attrs)
      assert unit.name == "some name"
      assert unit.description == "some description"
      assert unit.abbreviation == "some abbreviation"
      assert unit.user_id == scope.user.id
    end

    test "create_unit/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = Courses.create_unit(scope, @invalid_attrs)
    end

    test "update_unit/3 with valid data updates the unit" do
      scope = user_scope_fixture()
      unit = unit_fixture(scope)
      update_attrs = %{name: "some updated name", description: "some updated description", abbreviation: "some updated abbreviation"}

      assert {:ok, %Unit{} = unit} = Courses.update_unit(scope, unit, update_attrs)
      assert unit.name == "some updated name"
      assert unit.description == "some updated description"
      assert unit.abbreviation == "some updated abbreviation"
    end

    test "update_unit/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      unit = unit_fixture(scope)

      assert_raise MatchError, fn ->
        Courses.update_unit(other_scope, unit, %{})
      end
    end

    test "update_unit/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      unit = unit_fixture(scope)
      assert {:error, %Ecto.Changeset{}} = Courses.update_unit(scope, unit, @invalid_attrs)
      assert unit == Courses.get_unit!(scope, unit.id)
    end

    test "delete_unit/2 deletes the unit" do
      scope = user_scope_fixture()
      unit = unit_fixture(scope)
      assert {:ok, %Unit{}} = Courses.delete_unit(scope, unit)
      assert_raise Ecto.NoResultsError, fn -> Courses.get_unit!(scope, unit.id) end
    end

    test "delete_unit/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      unit = unit_fixture(scope)
      assert_raise MatchError, fn -> Courses.delete_unit(other_scope, unit) end
    end

    test "change_unit/2 returns a unit changeset" do
      scope = user_scope_fixture()
      unit = unit_fixture(scope)
      assert %Ecto.Changeset{} = Courses.change_unit(scope, unit)
    end
  end
end
