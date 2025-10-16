defmodule KaweWeb.ProgramLive.Index do
  use KaweWeb, :live_view

  alias Kawe.Courses
  alias Kawe.Courses.Program

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Courses.subscribe_programs(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Programs")
     |> assign(:programs, Courses.list_programs(socket.assigns.current_scope))
     |> assign(:units_for_select, Courses.list_units(socket.assigns.current_scope))}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}

  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New Program")
    |> assign(:program, %Program{})
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Listing Programs")
    |> assign(:program, nil)
  end

  @impl true
  def handle_info({type, %Kawe.Courses.Program{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, assign(socket, :programs, Courses.list_programs(socket.assigns.current_scope))}
  end
end
