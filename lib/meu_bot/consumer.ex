defmodule MeuBot.Consumer do
  use Nostrum.Consumer

  def handle_event({:MESSAGE_CREATE, %{author: %{bot: true}}, _ws_state}) do
    :ignore
  end

  def handle_event({:MESSAGE_CREATE, msg, _ws_state}) do
    case executar_comando(extrair_comando(msg.content), msg) do
      :ignore -> :ignore
      resposta -> Nostrum.Api.Message.create(msg.channel_id, resposta)
    end
  end

  # ignora qualquer outro evento do discord
  def handle_event(_event), do: :ignore

  # Roteamento via Pattern Matching em cláusulas de função

  defp executar_comando({"!lembrar", ""}, _msg) do
    "Use: `!lembrar <texto>`"
  end

  defp executar_comando({"!lembrar", texto}, msg) do
    MeuBot.Commands.lembrar(msg.author.id, texto)
  end

  defp executar_comando({"!lembretes", ""}, msg) do
    MeuBot.Commands.lembrar(msg.author.id, :listar)
  end

  defp executar_comando(_, _msg), do: :ignore

  # Separa a primeira palavra (comando) do restante do texto
  defp extrair_comando(content) do
    case String.split(String.trim(content), " ", parts: 2) do
      [cmd, resto] -> {String.downcase(cmd), String.trim(resto)}
      [cmd] -> {String.downcase(cmd), ""}
    end
  end
end
