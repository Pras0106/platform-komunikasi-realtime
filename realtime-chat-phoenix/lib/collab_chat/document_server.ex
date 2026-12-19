defmodule CollabChat.DocumentServer do
  @moduledoc """
  Per-document OTP GenServer supervised by `CollabChat.DocumentSupervisor`.

  Buffers collaborative rich-text edits in memory, assigns monotonic versions,
  and debounces persistence to PostgreSQL (`documents` table) so rapid keystrokes
  do not overwhelm the database while preserving durability.
  """
  use GenServer
  require Logger

  alias CollabChat.Documents

  @flush_delay_ms 1_500

  # Client API

  def start_link(doc_id) do
    GenServer.start_link(__MODULE__, doc_id, name: via_tuple(doc_id))
  end

  @doc """
  Ensures a `DocumentServer` process is running for `doc_id` under `DocumentSupervisor`.
  """
  def ensure_started(doc_id) do
    case Registry.lookup(CollabChat.DocumentRegistry, doc_id) do
      [{pid, _}] ->
        {:ok, pid}

      [] ->
        case DynamicSupervisor.start_child(
               CollabChat.DocumentSupervisor,
               {__MODULE__, doc_id}
             ) do
          {:ok, pid} -> {:ok, pid}
          {:error, {:already_started, pid}} -> {:ok, pid}
          error -> error
        end
    end
  end

  def get_state(doc_id) do
    with {:ok, _pid} <- ensure_started(doc_id) do
      GenServer.call(via_tuple(doc_id), :get_state)
    end
  end

  def update_doc(doc_id, attrs, updated_by) do
    with {:ok, _pid} <- ensure_started(doc_id) do
      GenServer.call(via_tuple(doc_id), {:update_doc, attrs, updated_by})
    end
  end

  defp via_tuple(doc_id) do
    {:via, Registry, {CollabChat.DocumentRegistry, doc_id}}
  end

  # Server Callbacks

  @impl true
  def init(doc_id) do
    Process.flag(:trap_exit, true)

    case Documents.get_document(doc_id) do
      nil ->
        {:stop, :not_found}

      doc ->
        {:ok,
         %{
           doc_id: doc.id,
           title: doc.title,
           content_json: doc.content_json || %{},
           content_html: doc.content_html || "",
           version: doc.version || 1,
           updated_by: doc.updated_by || "system",
           dirty: false,
           flush_timer: nil
         }}
    end
  end

  @impl true
  def handle_call(:get_state, _from, state) do
    reply = %{
      id: state.doc_id,
      title: state.title,
      content_json: state.content_json,
      content_html: state.content_html,
      version: state.version,
      updated_by: state.updated_by
    }

    {:reply, {:ok, reply}, state}
  end

  @impl true
  def handle_call({:update_doc, attrs, updated_by}, _from, state) do
    if state.flush_timer, do: Process.cancel_timer(state.flush_timer)
    timer = Process.send_after(self(), :flush_to_db, @flush_delay_ms)

    new_state = %{
      state
      | title: Map.get(attrs, "title", state.title),
        content_json: Map.get(attrs, "content_json", state.content_json),
        content_html: Map.get(attrs, "content_html", state.content_html),
        version: state.version + 1,
        updated_by: updated_by,
        dirty: true,
        flush_timer: timer
    }

    snapshot = %{
      id: new_state.doc_id,
      title: new_state.title,
      content_json: new_state.content_json,
      content_html: new_state.content_html,
      version: new_state.version,
      updated_by: new_state.updated_by
    }

    {:reply, {:ok, snapshot}, new_state}
  end

  @impl true
  def handle_info(:flush_to_db, %{dirty: false} = state) do
    {:noreply, %{state | flush_timer: nil}}
  end

  @impl true
  def handle_info(:flush_to_db, state) do
    persist_state(state)
    {:noreply, %{state | dirty: false, flush_timer: nil}}
  end

  @impl true
  def terminate(_reason, %{dirty: true} = state) do
    persist_state(state)
    :ok
  end

  def terminate(_reason, _state), do: :ok

  defp persist_state(state) do
    case Documents.get_document(state.doc_id) do
      nil ->
        :ok

      doc ->
        case Documents.update_document(doc, %{
               title: state.title,
               content_json: state.content_json,
               content_html: state.content_html,
               version: state.version,
               updated_by: state.updated_by
             }) do
          {:ok, _updated} ->
            :ok

          {:error, reason} ->
            Logger.error("Failed to flush document #{state.doc_id}: #{inspect(reason)}")
        end
    end
  end
end
