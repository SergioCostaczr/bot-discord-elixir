defmodule MeuBot.Commands do
  def conselho do
    case get_json("https://api.adviceslip.com/advice") do
      {:ok, %{"slip" => %{"advice" => texto}}} -> "Conselho: #{texto}"
      _ -> "Nao consegui buscar um conselho agora."
    end
  end

  def clima(cidade) do
    url = "https://wttr.in/#{URI.encode(cidade)}?format=j1&lang=pt"

    case get_json(url) do
      {:ok, %{"current_condition" => [atual | _]}} ->
        [%{"value" => desc} | _] = atual["lang_pt"] || atual["weatherDesc"]

        "Clima em #{cidade}: #{desc} | Temp: #{atual["temp_C"]}°C | Umidade: #{atual["humidity"]}%"

      _ ->
        "Nao encontrei o clima para #{cidade}."
    end
  end

  def converter(valor, de, para) do
    de = String.upcase(de)
    para = String.upcase(para)

    with {quantia, ""} <- Float.parse(valor),
         url = "https://api.frankfurter.dev/v1/latest?amount=#{quantia}&from=#{de}&to=#{para}",
         {:ok, %{"rates" => %{^para => resultado}}} <- get_json(url) do
      "#{valor} #{de} = #{Float.round(resultado * 1.0, 2)} #{para}"
    else
      _ -> "Uso: !conv <valor> <de> <para> (ex: !conv 100 USD BRL)"
    end
  end

  def curiosidade(cidade) do
    nominatim_url =
      "https://nominatim.openstreetmap.org/search?q=#{URI.encode(cidade)}&format=json&limit=1&accept-language=pt"

    with {:ok, [%{"name" => nome_oficial, "display_name" => local} | _]} <-
           get_json(nominatim_url),
         titulo = nome_oficial |> String.replace(" ", "_") |> URI.encode(),
         wiki_url = "https://pt.wikipedia.org/api/rest_v1/page/summary/#{titulo}",
         {:ok, %{"extract" => resumo}} <- get_json(wiki_url) do
      "#{local}\n\n#{resumo}"
    else
      _ -> "Nao encontrei curiosidades para #{cidade}."
    end
  end

  def lembrar(user_id, :listar) do
    case MeuBot.Store.listar(user_id) do
      [] -> "Voce ainda nao tem anotacoes salvas."
      lista -> "Suas anotacoes: #{inspect(lista)}"
    end
  end

  def lembrar(user_id, texto) do
    texto = String.trim(texto)

    if texto == "" do
      "Use: !lembrar <texto>"
    else
      :ok = MeuBot.Store.adicionar(user_id, texto)
      "Anotado! Vou me lembrar disso!"
    end
  end

  # --- Helper HTTP + JSON ---

  defp get_json(url) do
    headers = [{"User-Agent", "MeuBotDiscord/1.0"}]

    with {:ok, %{status_code: 200, body: body}} <-
           HTTPoison.get(url, headers, follow_redirect: true, recv_timeout: 10_000) do
      Jason.decode(body)
    else
      _ -> :error
    end
  end
end
