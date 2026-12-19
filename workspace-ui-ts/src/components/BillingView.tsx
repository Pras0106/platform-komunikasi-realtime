import React, { useEffect, useState } from "react";
import { CheckCircle2, CreditCard, Receipt } from "lucide-react";
import { railsApi } from "../services/api";
import type { BillingInfo, PlanTier } from "../types";

interface BillingViewProps {
  token: string;
  onPlanUpdated: (newTier: PlanTier) => void;
}

const PLANS: {
  tier: PlanTier;
  price: string;
  features: string[];
}[] = [
  {
    tier: "FREE",
    price: "$0 / bulan",
    features: ["Maksimal 1 Project", "Maksimal 3 Member", "Chat & Kanban dasar"],
  },
  {
    tier: "PRO",
    price: "$49 / bulan",
    features: [
      "Hingga 10 Project",
      "Hingga 25 Member",
      "Collaborative Docs & Presence",
    ],
  },
  {
    tier: "ENTERPRISE",
    price: "$199 / bulan",
    features: [
      "Unlimited Projects & Members",
      "Prioritas OTP Cluster SLA",
      "Audit Log & Custom Support",
    ],
  },
];

export const BillingView: React.FC<BillingViewProps> = ({
  token,
  onPlanUpdated,
}) => {
  const [billing, setBilling] = useState<BillingInfo | null>(null);
  const [loading, setLoading] = useState(true);
  const [updatingTier, setUpdatingTier] = useState<PlanTier | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    setLoading(true);
    railsApi
      .getBilling(token)
      .then((data) => setBilling(data))
      .catch((err) => setError(err.message))
      .finally(() => setLoading(false));
  }, [token]);

  const handleSelectPlan = async (tier: PlanTier) => {
    setUpdatingTier(tier);
    setError(null);
    try {
      const updated = await railsApi.updateSubscription(token, tier);
      setBilling(updated);
      onPlanUpdated(updated.plan_tier);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Gagal memperbarui paket");
    } finally {
      setUpdatingTier(null);
    }
  };

  return (
    <div className="flex-1 flex flex-col h-screen bg-slate-950 overflow-y-auto">
      <header className="h-14 px-6 border-b border-slate-800 flex items-center gap-2 bg-slate-900/40 shrink-0">
        <CreditCard className="w-5 h-5 text-indigo-400" />
        <h1 className="font-semibold text-white">Billing & Subscription</h1>
      </header>

      <div className="p-6 max-w-5xl space-y-8">
        {error && (
          <div className="p-3 rounded-xl bg-rose-500/10 border border-rose-500/30 text-rose-300 text-xs">
            {error}
          </div>
        )}

        {loading || !billing ? (
          <div className="text-sm text-slate-500">Memuat informasi langganan...</div>
        ) : (
          <>
            {/* Usage Summary */}
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div className="p-4 rounded-xl bg-slate-900 border border-slate-800">
                <div className="text-xs text-slate-400">Paket Aktif</div>
                <div className="text-xl font-bold text-indigo-400 mt-1">
                  {billing.plan_tier}
                </div>
                <div className="text-[11px] text-slate-500 mt-1">
                  Status: {billing.subscription?.status || "ACTIVE"}
                </div>
              </div>

              <div className="p-4 rounded-xl bg-slate-900 border border-slate-800">
                <div className="text-xs text-slate-400">Kuota Project</div>
                <div className="text-xl font-bold text-white mt-1">
                  {billing.limits.current_projects} / {billing.limits.max_projects}
                </div>
                <div className="text-[11px] text-slate-500 mt-1">
                  Dibatasi otomatis oleh Rails API
                </div>
              </div>

              <div className="p-4 rounded-xl bg-slate-900 border border-slate-800">
                <div className="text-xs text-slate-400">Kuota Member</div>
                <div className="text-xl font-bold text-white mt-1">
                  {billing.limits.current_members} / {billing.limits.max_members}
                </div>
                <div className="text-[11px] text-slate-500 mt-1">
                  Periode berakhir:{" "}
                  {billing.subscription
                    ? new Date(
                        billing.subscription.current_period_end
                      ).toLocaleDateString("id-ID")
                    : "-"}
                </div>
              </div>
            </div>

            {/* Plan Cards */}
            <div>
              <h2 className="text-sm font-semibold text-white mb-3">
                Pilih Paket Langganan
              </h2>
              <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                {PLANS.map((plan) => {
                  const isCurrent = billing.plan_tier === plan.tier;
                  return (
                    <div
                      key={plan.tier}
                      className={`p-5 rounded-xl border flex flex-col justify-between space-y-4 ${
                        isCurrent
                          ? "bg-indigo-950/30 border-indigo-500"
                          : "bg-slate-900 border-slate-800"
                      }`}
                    >
                      <div className="space-y-3">
                        <div className="flex items-center justify-between">
                          <span className="font-bold text-white">
                            {plan.tier}
                          </span>
                          {isCurrent && (
                            <span className="text-[10px] px-2 py-0.5 rounded-full bg-indigo-500/20 text-indigo-300 font-semibold">
                              AKTIF
                            </span>
                          )}
                        </div>
                        <div className="text-lg font-semibold text-slate-200">
                          {plan.price}
                        </div>
                        <ul className="space-y-1.5 text-xs text-slate-400">
                          {plan.features.map((f) => (
                            <li key={f} className="flex items-center gap-2">
                              <CheckCircle2 className="w-3.5 h-3.5 text-emerald-400 shrink-0" />
                              <span>{f}</span>
                            </li>
                          ))}
                        </ul>
                      </div>

                      <button
                        disabled={isCurrent || updatingTier !== null}
                        onClick={() => handleSelectPlan(plan.tier)}
                        className={`w-full py-2 rounded-lg text-xs font-semibold transition ${
                          isCurrent
                            ? "bg-slate-800 text-slate-500 cursor-default"
                            : "bg-indigo-600 hover:bg-indigo-500 text-white"
                        }`}
                      >
                        {isCurrent
                          ? "Paket Saat Ini"
                          : updatingTier === plan.tier
                          ? "Memproses..."
                          : `Pilih ${plan.tier}`}
                      </button>
                    </div>
                  );
                })}
              </div>
            </div>

            {/* Invoice History */}
            <div>
              <h2 className="text-sm font-semibold text-white mb-3 flex items-center gap-2">
                <Receipt className="w-4 h-4 text-slate-400" />
                Riwayat Invoice
              </h2>
              <div className="rounded-xl border border-slate-800 overflow-hidden bg-slate-900">
                <table className="w-full text-left text-xs">
                  <thead className="bg-slate-950/60 text-slate-400 border-b border-slate-800">
                    <tr>
                      <th className="px-4 py-3 font-medium">Nomor Invoice</th>
                      <th className="px-4 py-3 font-medium">Tanggal</th>
                      <th className="px-4 py-3 font-medium">Nominal</th>
                      <th className="px-4 py-3 font-medium">Status</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-800 text-slate-200">
                    {billing.invoices.length === 0 ? (
                      <tr>
                        <td colSpan={4} className="px-4 py-6 text-center text-slate-500">
                          Belum ada invoice.
                        </td>
                      </tr>
                    ) : (
                      billing.invoices.map((inv) => (
                        <tr key={inv.id}>
                          <td className="px-4 py-3 font-mono">{inv.invoice_number}</td>
                          <td className="px-4 py-3 text-slate-400">
                            {new Date(inv.issued_at).toLocaleDateString("id-ID")}
                          </td>
                          <td className="px-4 py-3">
                            ${(inv.amount_cents / 100).toFixed(2)}
                          </td>
                          <td className="px-4 py-3">
                            <span className="px-2 py-0.5 rounded-full text-[10px] font-semibold bg-emerald-500/15 text-emerald-300">
                              {inv.status}
                            </span>
                          </td>
                        </tr>
                      ))
                    )}
                  </tbody>
                </table>
              </div>
            </div>
          </>
        )}
      </div>
    </div>
  );
};
