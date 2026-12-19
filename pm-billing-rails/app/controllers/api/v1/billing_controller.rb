module Api
  module V1
    class BillingController < ApplicationController
      def show
        subscription = current_workspace.subscription
        invoices = current_workspace.invoices.order(issued_at: :desc)
        limits = current_workspace.limits

        render json: {
          plan_tier: current_workspace.plan_tier,
          limits: {
            max_projects: limits[:max_projects].infinite? ? "Unlimited" : limits[:max_projects],
            max_members: limits[:max_members].infinite? ? "Unlimited" : limits[:max_members],
            current_projects: current_workspace.projects.count,
            current_members: current_workspace.users.count
          },
          subscription: subscription ? serialize_subscription(subscription) : nil,
          invoices: invoices.map { |inv| serialize_invoice(inv) }
        }
      end

      def update_subscription
        new_tier = params[:plan_tier].to_s.upcase
        unless Workspace::PLAN_TIERS.include?(new_tier)
          return render json: { error: "Invalid plan_tier. Must be FREE, PRO, or ENTERPRISE." },
                        status: :unprocessable_entity
        end

        price_cents = Workspace::PLAN_LIMITS.dig(new_tier, :price_cents) || 0

        ActiveRecord::Base.transaction do
          current_workspace.update!(plan_tier: new_tier)

          subscription = current_workspace.subscription || current_workspace.build_subscription
          subscription.update!(
            plan_tier: new_tier,
            status: "ACTIVE",
            monthly_price_cents: price_cents,
            current_period_end: 30.days.from_now
          )

          if price_cents.positive?
            current_workspace.invoices.create!(
              invoice_number: "INV-#{Time.current.strftime('%Y%m%d')}-#{SecureRandom.hex(3).upcase}",
              amount_cents: price_cents,
              status: "PAID",
              issued_at: Time.current
            )
          end
        end

        show
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      private

      def serialize_subscription(sub)
        {
          id: sub.id,
          plan_tier: sub.plan_tier,
          status: sub.status,
          monthly_price_cents: sub.monthly_price_cents,
          current_period_end: sub.current_period_end
        }
      end

      def serialize_invoice(inv)
        {
          id: inv.id,
          invoice_number: inv.invoice_number,
          amount_cents: inv.amount_cents,
          status: inv.status,
          issued_at: inv.issued_at
        }
      end
    end
  end
end
