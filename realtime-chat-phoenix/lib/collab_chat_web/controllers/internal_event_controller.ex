defmodule CollabChatWeb.InternalEventController do
  @moduledoc """
  Receives internal webhook events from `pm-billing-rails` (:3000),
  such as Kanban ticket status transitions, and broadcasts them as
  `SYSTEM_TICKET_EVENT` messages to the workspace's `#general` chat room.
  """
  use CollabChatWeb, :controller

  alias CollabChat.Chat

  @system_sender_id "00000000-0000-0000-0000-000000000000"

  def create(conn, params) do
    with :ok <- verify_internal_secret(conn),
         {:ok, workspace_id} <- fetch_required(params, "workspace_id"),
         room when not is_nil(room) <- find_target_room(workspace_id, params["room_slug"] || "general") do
      body = build_event_message(params)

      attrs = %{
        room_id: room.id,
        sender_id: @system_sender_id,
        sender_name: "Kanban Bot",
        body: body,
        message_type: "SYSTEM_TICKET_EVENT"
      }

      case Chat.create_message(attrs) do
        {:ok, message} ->
          serialized = Chat.serialize_message(message)
          CollabChatWeb.Endpoint.broadcast!("room:#{room.id}", "new_msg", serialized)

          CollabChatWeb.Endpoint.broadcast!("workspace:#{workspace_id}", "ticket_event", %{
            event_type: params["event_type"] || "TICKET_UPDATED",
            ticket_code: params["ticket_code"],
            new_status: params["new_status"],
            actor_name: params["actor_name"],
            message: serialized
          })

          conn |> put_status(:created) |> json(%{status: "broadcasted", message: serialized})

        {:error, changeset} ->
          errors = Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)
          conn |> put_status(:unprocessable_entity) |> json(%{errors: errors})
      end
    else
      {:error, :unauthorized} ->
        conn |> put_status(:unauthorized) |> json(%{error: "Invalid internal secret"})

      {:error, {:missing, field}} ->
        conn |> put_status(:bad_request) |> json(%{error: "Missing #{field}"})

      nil ->
        conn |> put_status(:not_found) |> json(%{error: "Target chat room not found"})
    end
  end

  defp verify_internal_secret(conn) do
    expected = Application.get_env(:collab_chat, :auth)[:internal_secret]

    case get_req_header(conn, "x-internal-secret") do
      [provided] when is_binary(expected) ->
        if Plug.Crypto.secure_compare(provided, expected), do: :ok, else: {:error, :unauthorized}

      [] ->
        :ok

      _ ->
        {:error, :unauthorized}
    end
  end

  defp fetch_required(params, key) do
    case params[key] do
      val when is_binary(val) and val != "" -> {:ok, val}
      _ -> {:error, {:missing, key}}
    end
  end

  defp find_target_room(workspace_id, slug) do
    Chat.get_room_by_slug(workspace_id, slug) ||
      Chat.list_rooms(workspace_id) |> List.first()
  end

  defp build_event_message(%{"message" => custom_msg}) when is_binary(custom_msg) and custom_msg != "" do
    custom_msg
  end

  defp build_event_message(params) do
    ticket_code = params["ticket_code"] || "TASK"
    new_status = params["new_status"] || "UPDATED"
    actor_name = params["actor_name"] || "Someone"
    title = params["title"]

    if is_binary(title) and title != "" do
      "#{ticket_code} (#{title}) dipindahkan ke #{new_status} oleh #{actor_name}"
    else
      "#{ticket_code} dipindahkan ke #{new_status} oleh #{actor_name}"
    end
  end
end
