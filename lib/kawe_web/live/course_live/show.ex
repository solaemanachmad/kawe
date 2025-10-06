defmodule KaweWeb.CourseLive.Show do
  use KaweWeb, :live_view

  alias Kawe.Courses

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Course {@course.id}
        <:subtitle>This is a course record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/courses"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/courses/#{@course}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit course
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@course.name}</:item>
        <:item title="Description">{@course.description}</:item>
        <:item title="Active">{@course.active}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    if connected?(socket) do
      Courses.subscribe_courses(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Show Course")
     |> assign(:course, Courses.get_course!(socket.assigns.current_scope, id))}
  end

  @impl true
  def handle_info(
        {:updated, %Kawe.Courses.Course{id: id} = course},
        %{assigns: %{course: %{id: id}}} = socket
      ) do
    {:noreply, assign(socket, :course, course)}
  end

  def handle_info(
        {:deleted, %Kawe.Courses.Course{id: id}},
        %{assigns: %{course: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current course was deleted.")
     |> push_navigate(to: ~p"/courses")}
  end

  def handle_info({type, %Kawe.Courses.Course{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end
end
