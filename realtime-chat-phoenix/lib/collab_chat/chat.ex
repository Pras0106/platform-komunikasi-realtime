defmodule CollabChat.Chat do
  @moduledoc """
  Context for chat rooms and messages.
  """
  import Ecto.Query, warn: false
  alias CollabChat.Repo
  alias CollabChat.Chat.{ChatRoom, Message}

  def list_rooms(workspace_id) do
    ChatRoom
    |> where([r], r.workspace_id == ^workspace_id)
    |> order_by([r], asc: r.inserted_at)
    |> Repo.all()
  end

  def get_room(id), do: Repo.get(ChatRoom, id)

  def get_room_by_slug(slug), do: Repo.get_by(ChatRoom, slug: slug)

  def get_room_by_slug(workspace_id, slug) do
    Repo.get_by(ChatRoom, workspace_id: workspace_id, slug: slug)
  end

  def create_room(attrs) do
    %ChatRoom{}
    |> ChatRoom.changeset(attrs)
    |> Repo.insert()
  end

  def list_messages(room_id, limit \\ 50) do
    Message
    |> where([m], m.room_id == ^room_id)
    |> order_by([m], desc: m.inserted_at)
    |> limit(^limit)
    |> Repo.all()
    |> Enum.reverse()
  end

  def create_message(attrs) do
    %Message{}
    |> Message.changeset(attrs)
    |> Repo.insert()
  end

  def serialize_message(%Message{} = m) do
    %{
      id: m.id,
      room_id: m.room_id,
      sender_id: m.sender_id,
      sender_name: m.sender_name,
      body: m.body,
      message_type: m.message_type,
      inserted_at: m.inserted_at
    }
  end

  def serialize_room(%ChatRoom{} = r) do
    %{
      id: r.id,
      workspace_id: r.workspace_id,
      name: r.name,
      slug: r.slug,
      room_type: r.room_type
    }
  end
end
