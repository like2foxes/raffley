defmodule RaffleyWeb.CustomComponents do
  use RaffleyWeb, :html

  attr :raffle, Raffley.Raffles.Raffle
  attr :id, :string, required: true

  def raffle_card(assigns) do
    ~H"""
    <.link navigate={~p"/raffles/#{@raffle}"} id={@id}>
      <div class="card">
        <div class="charity">
          {@raffle.charity.name}
        </div>
        <img src={@raffle.image_path} />
        <h2>{@raffle.prize}</h2>
        <div class="details">
          <div class="price">
            {@raffle.ticket_price} / ticket
          </div>
          <.badge status={@raffle.status} class={} />
        </div>
      </div>
    </.link>
    """
  end

  attr :status, :atom, values: [:open, :upcoming, :closed], required: true
  attr :class, :string, default: nil

  def badge(assigns) do
    ~H"""
    <div class={[
      "rounded-md px-2 py-1 text-xs font-medium uppercase inline-block border",
      @status == :open && "text-lime-600 border-lime-600",
      @status == :upcoming && "text-amber-600 border-amber-600",
      @status == :closed && "text-gray-600 border-gray-600",
      @class
    ]}>
      {@status}
    </div>
    """
  end

  slot :inner_block, required: true
  slot :details

  def banner(assigns) do
    assigns = assign(assigns, :emoji, ~w(😉 📱 🙇‍♂️ 🏌️) |> Enum.random())

    ~H"""
    <div class="banner">
      <h1>
        {render_slot(@inner_block, @emoji)}
      </h1>
      <div :for={details <- @details} class="details">
        {render_slot(details)}
      </div>
    </div>
    """
  end
end
