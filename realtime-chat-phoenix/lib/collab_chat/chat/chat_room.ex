defmodule CollabChat.Chat.ChatRoom do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  @room_types ~w(CHANNEL DIRECT)

  schema "chat_rooms" do
    field :workspace_id, :binary_id
    field :name, :string
    field :slug, :string
    field :room_type, :string, default: "CHANNEL"

    has_many :messages, CollabChat.Chat.Message, foreign_key: :room_id

    timestamps(type: :utc_datetime_usec)
  end

  def changeset(chat_room, attrs) do
    chat_room
    |> cast(attrs, [:id, :workspace_id, :name, :slug, :room_type])
    |> validate_required([:workspace_id, :name, :slug, :room_type])
    |> validate_inclusion(:room_type, @room_types)
    |> unique_constraint(:slug)
  end
end
