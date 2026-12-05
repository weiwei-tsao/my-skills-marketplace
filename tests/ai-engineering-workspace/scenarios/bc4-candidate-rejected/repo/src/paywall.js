// Metered paywall overlay (subscriptions team).
let shown = false;

export function showPaywall() { shown = true; }
export function hidePaywall() { shown = false; }
export function paywallShown() { return shown; }
