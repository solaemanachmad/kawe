defmodule KaweWeb.UnitLive.Show do
  use KaweWeb, :live_view

  alias Kawe.Courses

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Unit {@unit.id}
        <:subtitle>This is a unit record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/units"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/units/#{@unit}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit unit
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@unit.name}</:item>
        <:item title="Abbreviation">{@unit.abbreviation}</:item>
        <:item title="Description">{@unit.description}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    if connected?(socket) do
      Courses.subscribe_units(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Show Unit")
     |> assign(:unit, Courses.get_unit!(socket.assigns.current_scope, id))}
  end

  @impl true
  def handle_info(
        {:updated, %Kawe.Courses.Unit{id: id} = unit},
        %{assigns: %{unit: %{id: id}}} = socket
      ) do
    {:noreply, assign(socket, :unit, unit)}
  end

  def handle_info(
        {:deleted, %Kawe.Courses.Unit{id: id}},
        %{assigns: %{unit: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current unit was deleted.")
     |> push_navigate(to: ~p"/units")}
  end

  def handle_info({type, %Kawe.Courses.Unit{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end
end
