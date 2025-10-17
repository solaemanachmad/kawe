defmodule KaweWeb.ProgramLive.FormComponent do
  use KaweWeb, :live_component

  alias Kawe.Courses

  @impl true
  def update(%{program: program} = assigns, socket) do
    changeset = Courses.change_program(program, %{})

    {:ok,
     socket
     |> assign(assigns)
     |> assign(:changeset, changeset)
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("validate", %{"program" => program_params}, socket) do
    changeset =
      socket.assigns.program
      |> Courses.change_program(program_params)
      |> Map.put(:action, :validate)

    {:noreply,
     socket
     |> assign(:changeset, changeset)
     |> assign(:form, to_form(changeset))}
  end

  def handle_event("save", %{"program" => program_params}, socket) do
    save_program(socket, socket.assigns.action, program_params)
  end

  defp save_program(socket, :edit, program_params) do
    case Courses.update_program(socket.assigns.current_scope, socket.assigns.program, program_params) do
      {:ok, program} ->
        send(self(), {__MODULE__, {:saved, program}})
        {:noreply, socket}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp save_program(socket, :new, program_params) do
    case Courses.create_program(socket.assigns.current_scope, program_params) do
      {:ok, program} ->
        send(self(), {__MODULE__, {:saved, program}})
        {:noreply, socket}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

end
