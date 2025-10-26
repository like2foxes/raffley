defmodule Raffley.Rules do
  def list_rules do
    [
      %{id: 1, text: "Participants must have high tolerance for puns and dad jokes. 🙃"},
      %{id: 2, text: "Winner must do a victory dance when claiming their price"},
      %{id: 3, text: "Have fun! 😜"}
    ]
  end

  def get_rule(id) when is_binary(id) do
    id
    |> String.to_integer()
    |> get_rule()
  end

  def get_rule(id) when is_integer(id) do
    list_rules()
    |> Enum.find(&(&1.id == id))
  end
end
