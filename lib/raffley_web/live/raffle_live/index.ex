defmodule RaffleyWeb.RaffleLive.Index do
  alias Raffley.Raffles
  alias Raffley.Charities
  import RaffleyWeb.CustomComponents
  use RaffleyWeb, :live_view

  def mount(_params, _session, socket) do
    socket = assign(socket, :charity_options, Charities.charity_names_and_slugs())
    {:ok, socket}
  end

  def handle_params(params, _uri, socket) do
    socket =
      socket
      |> stream(:raffles, Raffles.filter_raffles(params), reset: true)
      |> assign(:form, to_form(params))

    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="raffle-index">
        <.banner :let={emoji} :if={false}>
          <.icon name="hero-sparkles-solid" /> Mistery Raffle Coming Soon! {emoji}
          <:details>
            To Be Revealed Tomorrow
          </:details>
          <:details>
            Any Guesses?
          </:details>
        </.banner>
        <.filter_form form={@form} charity_options={@charity_options} />
        <div class="raffles" id="raffles" phx-update="stream">
          <.raffle_card :for={{dom_id, raffle} <- @streams.raffles} raffle={raffle} id={dom_id} />
        </div>
      </div>
    </Layouts.app>
    """
  end

  def handle_event("filter", params, socket) do
    params =
      params
      |> Map.take(~w(q status sort_by charity))
      |> Map.reject(fn {_, v} -> v == "" end)

    socket = push_patch(socket, to: ~p"/raffles?#{params}")

    {:noreply, socket}
  end

  def filter_form(assigns) do
    ~H"""
    <.form for={@form} phx-change="filter" id="filter-form">
      <.input
        field={@form[:q]}
        placeholder="search..."
        autocomplete="off"
        phx-debounce="500"
      />
      <.input
        type="select"
        field={@form[:status]}
        prompt="Status"
        options={[:upcoming, :open, :closed]}
      />
      <.input
        type="select"
        field={@form[:charity]}
        prompt="Charity"
        options={@charity_options}
      />
      <.input
        type="select"
        field={@form[:sort_by]}
        prompt="Sort By"
        options={[
          Prize: "prize",
          "Price: High to Low": "ticket_price_desc",
          "Price: Low to High ": "ticket_price_asc",
          Charity: "charity"
        ]}
      />
      <.link patch={~p"/raffles"}>Reset</.link>
    </.form>
    """
  end
end
