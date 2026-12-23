// Keep the settings API without installing a global error reporter.
export const crashReportingAvailable = false;

export async function setCrashReportsEnabled(_enabled: boolean): Promise<void> {}
