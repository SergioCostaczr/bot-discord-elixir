defmodule MeuBot.Store do
  use GenServer

  @arquivo "lembretes.json"

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  def adicionar(user_id, texto) do
    GenServer.call(__MODULE__, {:adicionar, to_string(user_id), texto})
  end

  def listar(user_id) do
    GenServer.call(__MODULE__, {:listar, to_string(user_id)})
  end

    # --- Callbacks do GenServer (rodam dentro do processo) ---

  @impl true
  def init(:ok) do
    {:ok, carregar_arquivo()}
  end

  @impl true
  def handle_call({:adicionar, user_id, texto}, _from, estado) do
    novo_estado = Map.update(estado, user_id, [texto], fn lista -> lista ++ [texto] end)
    salvar_arquivo(novo_estado)
    {:reply, :ok, novo_estado}
  end

  @impl true
  def handle_call({:listar, user_id}, _from, estado) do
    lembretes = Map.get(estado, user_id, [])
    {:reply, lembretes, estado}
  end



  # --- Funções Privadas (leitura e escrita do JSON) ---

    defp carregar_arquivo do
    case File.read(@arquivo) do
      {:ok, conteudo} ->
        case Jason.decode(conteudo) do
          {:ok, dados} when is_map(dados) -> dados
          _ -> %{}
        end

      {:error, :enoent} ->
        %{}
    end
  end

    defp salvar_arquivo(estado) do
    json = Jason.encode!(estado, pretty: true)
    File.write!(@arquivo, json)
  end

end
