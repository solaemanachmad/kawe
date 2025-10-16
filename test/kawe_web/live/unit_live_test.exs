defmodule KaweWeb.UnitLiveTest do
  use KaweWeb.ConnCase

  import Phoenix.LiveViewTest
  import Kawe.CoursesFixtures

  @create_attrs %{name: "some name", description: "some description", abbreviation: "some abbreviation"}
  @update_attrs %{name: "some updated name", description: "some updated description", abbreviation: "some updated abbreviation"}
  @invalid_attrs %{name: nil, description: nil, abbreviation: nil}

  setup :register_and_log_in_user

  defp create_unit(%{scope: scope}) do
    unit = unit_fixture(scope)

    %{unit: unit}
  end

  describe "Index" do
    setup [:create_unit]

    test "lists all units", %{conn: conn, unit: unit} do
      {:ok, _index_live, html} = live(conn, ~p"/units")

      assert html =~ "Listing Units"
      assert html =~ unit.name
    end

    test "saves new unit", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/units")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Unit")
               |> render_click()
               |> follow_redirect(conn, ~p"/units/new")

      assert render(form_live) =~ "New Unit"

      assert form_live
             |> form("#unit-form", unit: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#unit-form", unit: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/units")

      html = render(index_live)
      assert html =~ "Unit created successfully"
      assert html =~ "some name"
    end

    test "updates unit in listing", %{conn: conn, unit: unit} do
      {:ok, index_live, _html} = live(conn, ~p"/units")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#units-#{unit.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/units/#{unit}/edit")

      assert render(form_live) =~ "Edit Unit"

      assert form_live
             |> form("#unit-form", unit: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#unit-form", unit: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/units")

      html = render(index_live)
      assert html =~ "Unit updated successfully"
      assert html =~ "some updated name"
    end

    test "deletes unit in listing", %{conn: conn, unit: unit} do
      {:ok, index_live, _html} = live(conn, ~p"/units")

      assert index_live |> element("#units-#{unit.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#units-#{unit.id}")
    end
  end

  describe "Show" do
    setup [:create_unit]

    test "displays unit", %{conn: conn, unit: unit} do
      {:ok, _show_live, html} = live(conn, ~p"/units/#{unit}")

      assert html =~ "Show Unit"
      assert html =~ unit.name
    end

    test "updates unit and returns to show", %{conn: conn, unit: unit} do
      {:ok, show_live, _html} = live(conn, ~p"/units/#{unit}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/units/#{unit}/edit?return_to=show")

      assert render(form_live) =~ "Edit Unit"

      assert form_live
             |> form("#unit-form", unit: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#unit-form", unit: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/units/#{unit}")

      html = render(show_live)
      assert html =~ "Unit updated successfully"
      assert html =~ "some updated name"
    end
  end
end
