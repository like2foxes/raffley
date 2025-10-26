defmodule RaffleyWeb.AdminRaffleLive.Form do
  alias Raffley.Raffles.Raffle
  alias Raffley.Admin
  alias Raffley.Charities
  use RaffleyWeb, :live_view

  @impl true
  def mount(params, _session, socket) do
    socket =
      socket
      |> assign(:charity_names_and_ids, Charities.charity_names_and_ids())
      |> apply_action(socket.assigns.live_action, params)

    {:ok, socket}
  end

  defp apply_action(socket, :new, _param) do
    raffle = %Raffle{}
    changeset = Admin.change_raffle(raffle)

    socket
    |> assign(:page_title, "New Raffle")
    |> assign(:form, to_form(changeset))
    |> assign(:raffle, raffle)
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    raffle = Admin.get_raffle!(id)
    changeset = Admin.change_raffle(raffle)

    socket
    |> assign(:page_title, "Edit Raffle")
    |> assign(:form, to_form(changeset))
    |> assign(:raffle, raffle)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="p-12">
        <.header>
          {@page_title}
        </.header>
        <.form for={@form} phx-submit="save" phx-change="validate" id="raffle-form" class="mb-4">
          <.input label="Prize" field={@form[:prize]} placeholder="Prize..." />
          <.input
            label="Description"
            type="textarea"
            field={@form[:description]}
            placeholder="Description..."
            phx-debounce="blur"
          />
          <.input label="Ticket Price" type="number" field={@form[:ticket_price]} />
          <.input
            label="Status"
            prompt="Choose a status"
            type="select"
            field={@form[:status]}
            options={[:upcoming, :open, :closed]}
          />
          <.input
            label="Charity"
            prompt="Choose a Charity"
            type="select"
            field={@form[:charity_id]}
            options={@charity_names_and_ids}
          />
          <.input
            label="Image Path"
            type="text"
            field={@form[:image_path]}
            placeholder="Image path..."
          />
          <.button phx-disable-with="Saving..." class="btn btn-neutral ">Save Raffle</.button>
        </.form>
        <.link navigate={~p"/admin/raffles"}><.icon name="hero-arrow-left" />Back</.link>
      </div>
    </Layouts.app>
    """
  end

  def handle_event("validate", %{"raffle" => raffle_params}, socket) do
    changeset = Admin.change_raffle(socket.assigns.raffle, raffle_params)
    socket = assign(socket, :form, to_form(changeset, action: :validate))
    {:noreply, socket}
  end

  @impl true
  def handle_event("save", %{"raffle" => raffle_params}, socket) do
    save_raffle(socket, socket.assigns.live_action, raffle_params)
  end

  defp save_raffle(socket, :new, raffle_params) do
    case Admin.create_raffle(raffle_params) do
      {:ok, _raffle} ->
        socket =
          socket
          |> put_flash(:info, "Raffle created successfully")
          |> push_navigate(to: ~p"/admin/raffles")

        {:noreply, socket}

      {:error, %Ecto.Changeset{} = changeset} ->
        socket = assign(socket, :form, to_form(changeset))
        {:noreply, socket}
    end
  end

  defp save_raffle(socket, :edit, raffle_params) do
    case Admin.update_raffle(socket.assigns.raffle, raffle_params) do
      {:ok, _raffle} ->
        socket =
          socket
          |> put_flash(:info, "Raffle updated successfully")
          |> push_navigate(to: ~p"/admin/raffles")

        {:noreply, socket}

      {:error, %Ecto.Changeset{} = changeset} ->
        socket = assign(socket, :form, to_form(changeset))
        {:noreply, socket}
    end
  end
end
