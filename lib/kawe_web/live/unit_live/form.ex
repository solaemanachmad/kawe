defmodule KaweWeb.UnitLive.Form do
  use KaweWeb, :live_view

  alias Kawe.Courses
  alias Kawe.Courses.Unit

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage unit records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="unit-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:name]} type="text" label="Name" />
        <.input field={@form[:abbreviation]} type="text" label="Abbreviation" />
        <.input field={@form[:description]} type="textarea" label="Description" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Unit</.button>
          <.button navigate={return_path(@current_scope, @return_to, @unit)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    unit = Courses.get_unit!(socket.assigns.current_scope, id)

    socket
    |> assign(:page_title, "Edit Unit")
    |> assign(:unit, unit)
    |> assign(:form, to_form(Courses.change_unit(socket.assigns.current_scope, unit)))
  end

  defp apply_action(socket, :new, _params) do
    unit = %Unit{user_id: socket.assigns.current_scope.user.id}

    socket
    |> assign(:page_title, "New Unit")
    |> assign(:unit, unit)
    |> assign(:form, to_form(Courses.change_unit(socket.assigns.current_scope, unit)))
  end

  @impl true
  def handle_event("validate", %{"unit" => unit_params}, socket) do
    changeset = Courses.change_unit(socket.assigns.current_scope, socket.assigns.unit, unit_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"unit" => unit_params}, socket) do
    save_unit(socket, socket.assigns.live_action, unit_params)
  end

  defp save_unit(socket, :edit, unit_params) do
    case Courses.update_unit(socket.assigns.current_scope, socket.assigns.unit, unit_params) do
      {:ok, unit} ->
        {:noreply,
         socket
         |> put_flash(:info, "Unit updated successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, unit)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_unit(socket, :new, unit_params) do
    case Courses.create_unit(socket.assigns.current_scope, unit_params) do
      {:ok, unit} ->
        {:noreply,
         socket
         |> put_flash(:info, "Unit created successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, unit)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path(_scope, "index", _unit), do: ~p"/units"
  defp return_path(_scope, "show", unit), do: ~p"/units/#{unit}"
end
