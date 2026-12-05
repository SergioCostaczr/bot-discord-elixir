defmodule MeuBot.Commands do
  @doc "Salva ou lista os lembretes de um usuário no MeuBot.Store."
  def lembrar(user_id, :listar) do
    case MeuBot.Store.listar(user_id) do
      [] -> "Você ainda não tem anotações salvas."
      lista -> "Suas anotações: #{inspect(lista)}"
    end
  end

  def lembrar(user_id, texto) do
    texto = String.trim(texto)

    if texto == "" do
      "Use: `!lembrar <texto>`"
    else
      :ok = MeuBot.Store.adicionar(user_id, texto)
      "Anotado! Vou me lembrar disso!"
    end
  end
end
