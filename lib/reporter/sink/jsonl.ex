defmodule Reporter.Sink.JSONL do
  @moduledoc """
  Writes each record as one JSON object per line, appended to a file. It is an
  internal sink: the file stays on this install.

  Options: `path` (required), the file to append to.
  """

  @behaviour Reporter.Sink

  alias Reporter.Record

  @impl true
  def init(%{path: path}) when is_binary(path) do
    case File.mkdir_p(Path.dirname(path)) do
      :ok -> {:ok, %{path: path}}
      {:error, reason} -> {:error, reason}
    end
  end

  def init(_opts), do: {:error, :missing_path}

  @impl true
  def write(%Record{} = record, %{path: path} = state) do
    line = record |> to_map() |> JSON.encode!()

    case File.write(path, line <> "\n", [:append]) do
      :ok -> {:ok, state}
      {:error, reason} -> {:error, reason}
    end
  end

  defp to_map(%Record{} = r) do
    %{
      kind: r.kind,
      at: DateTime.to_iso8601(r.at),
      stack: r.stack,
      signal: r.signal,
      remedy: r.remedy,
      verdict: r.verdict,
      recipe: r.recipe,
      postmortem: r.postmortem,
      detail: r.detail
    }
    |> Map.reject(fn {_k, v} -> is_nil(v) end)
  end
end
