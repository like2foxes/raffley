defmodule RaffleyWeb.RaffleLive.Show do
  alias Raffley.Raffles
  use RaffleyWeb, :live_view
  import RaffleyWeb.CustomComponents

  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  def handle_params(%{"id" => id}, _uri, socket) do
    raffle = Raffles.get_raffle!(id)

    socket =
      socket
      |> assign(raffle: raffle)
      |> assign(page_title: raffle.prize)
      |> assign_async(:featured_raffles, fn ->
        {:ok, %{featured_raffles: Raffles.featured_raffles(raffle)}}
      end)

    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="raffle-show">
        <div class="raffle">
          <img src={@raffle.image_path} alt="" />
          <section>
            <.badge status={@raffle.status} />
            <header>
              <div>
                <h2>{@raffle.prize}</h2>
                <h3>{@raffle.charity.name}</h3>
              </div>
              <div class="price">
                ${@raffle.ticket_price} / ticket
              </div>
            </header>
            <div class="description">
              {@raffle.description}
            </div>
          </section>
        </div>
        <div class="activity">
          <div class="left"></div>
          <div class="right">
            <.featured_raffles raffles={@featured_raffles} />
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  def featured_raffles(assigns) do
    ~H"""
    <section>
      <h4>Featured Raffles</h4>
      <.async_result :let={result} assign={@raffles}>
        <:loading>
          <div class="loading">
            <div class="spinner"></div>
          </div>
        </:loading>
        <:failed :let={{:error, reason}}>
          <div class="failed">Yikes</div>
          <p>{reason}</p>
        </:failed>
        <ul class="raffles">
          <.link :for={raffle <- result} navigate={~p"/raffles/#{raffle}"}>
            <li>
              <img src={raffle.image_path} alt="" /> {raffle.prize}
            </li>
          </.link>
        </ul>
      </.async_result>
    </section>
    """
  end
end

# id: 3,
# prize: "Vintage comic book",
# ticket_price: 1,
# status: :closed,
# image_path: "/images/comic-book.jpg",
# description: "A rare collectible"
