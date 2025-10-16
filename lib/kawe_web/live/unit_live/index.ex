defmodule KaweWeb.UnitLive.Index do
  use KaweWeb, :live_view

  alias Kawe.Courses


  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Courses.subscribe_units(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Units")
     |> stream(:units, list_units(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    unit = Courses.get_unit!(socket.assigns.current_scope, id)
    {:ok, _} = Courses.delete_unit(socket.assigns.current_scope, unit)

    {:noreply, stream_delete(socket, :units, unit)}
  end

  @impl true
  def handle_info({type, %Kawe.Courses.Unit{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, stream(socket, :units, list_units(socket.assigns.current_scope), reset: true)}
  end

  defp list_units(current_scope) do
    Courses.list_units(current_scope)
  end
end
