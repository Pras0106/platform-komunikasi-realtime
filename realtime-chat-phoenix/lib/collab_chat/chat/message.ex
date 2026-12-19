defmodule CollabChat.Chat.Message do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  @message_types ~w(TEXT SYSTEM_TICKET_EVENT)

  schema "messages" do
    field :sender_id, :binary_id
    field :sender_name, :string
    field :body, :string
    field :message_type, :string, default: "TEXT"

    belongs_to :room, CollabChat.Chat.ChatRoom

    timestamps(type: :utc_datetime_usec, updated_at: false)
  end

  def changeset(message, attrs) do
    message
    |> cast(attrs, [:room_id, :sender_id, :sender_name, :body, :message_type])
    |> validate_required([:room_id, :sender_id, :sender_name, :body, :message_type])
    |> validate_inclusion(:message_type, @message_types)
    |> foreign_key_constraint(:room_id)
  end
end
