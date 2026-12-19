require "net/http"
require "json"
require "uri"

class PhoenixWebhookClient
  DEFAULT_URL = "http://localhost:4000/api/internal/events"
  DEFAULT_INTERNAL_SECRET = "dev_internal_webhook_secret"

  def self.notify_ticket_moved(task:, actor:, previous_status: nil)
    url = ENV.fetch("PHOENIX_INTERNAL_EVENTS_URL", DEFAULT_URL)
    uri = URI.parse(url)

    payload = {
      workspace_id: task.project.workspace_id,
      event_type: "TICKET_MOVED",
      ticket_code: task.ticket_code,
      title: task.title,
      previous_status: previous_status,
      new_status: task.status,
      actor_name: actor.name,
      room_slug: "general"
    }

    http = Net::HTTP.new(uri.host, uri.port)
    http.open_timeout = 2
    http.read_timeout = 3

    request = Net::HTTP::Post.new(uri.request_uri)
    request["Content-Type"] = "application/json"
    request["X-Internal-Secret"] = ENV.fetch("INTERNAL_API_SECRET", DEFAULT_INTERNAL_SECRET)
    request.body = payload.to_json

    response = http.request(request)
    Rails.logger.info("[PhoenixWebhookClient] #{task.ticket_code} -> #{task.status} (#{response.code})")
    response.is_a?(Net::HTTPSuccess)
  rescue StandardError => e
    Rails.logger.warn("[PhoenixWebhookClient] Failed to notify Phoenix: #{e.class} - #{e.message}")
    false
  end
end
