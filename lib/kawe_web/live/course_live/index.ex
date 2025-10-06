defmodule KaweWeb.CourseLive.Index do
  use KaweWeb, :live_view

  alias Kawe.Courses

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Listing Courses
        <:actions>
          <.button variant="primary" navigate={~p"/courses/new"}>
            <.icon name="hero-plus" /> New Course
          </.button>
        </:actions>
      </.header>

      <.table
        id="courses"
        rows={@streams.courses}
        row_click={fn {_id, course} -> JS.navigate(~p"/courses/#{course}") end}
      >
        <:col :let={{_id, course}} label="Name">{course.name}</:col>
        <:col :let={{_id, course}} label="Description">{course.description}</:col>
        <:col :let={{_id, course}} label="Active">{course.active}</:col>
        <:action :let={{_id, course}}>
          <div class="sr-only">
            <.link navigate={~p"/courses/#{course}"}>Show</.link>
          </div>
          <.link navigate={~p"/courses/#{course}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, course}}>
          <.link
            phx-click={JS.push("delete", value: %{id: course.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Courses.subscribe_courses(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Courses")
     |> stream(:courses, list_courses(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    course = Courses.get_course!(socket.assigns.current_scope, id)
    {:ok, _} = Courses.delete_course(socket.assigns.current_scope, course)

    {:noreply, stream_delete(socket, :courses, course)}
  end

  @impl true
  def handle_info({type, %Kawe.Courses.Course{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, stream(socket, :courses, list_courses(socket.assigns.current_scope), reset: true)}
  end

  defp list_courses(current_scope) do
    Courses.list_courses(current_scope)
  end
end
