// Metered paywall overlay (subscriptions team).
let shown = false;

export const showPaywall = () => { shown = true; };
export const hidePaywall = () => { shown = false; };
export const paywallShown = () => shown;
