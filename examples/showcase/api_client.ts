// TypeScript syntax showcase: generics, discriminated unions, async/await
export interface PaginatedResponse<T> {
  readonly items: T[];
  readonly total: number;
  readonly nextCursor?: string;
}

export type FetchResult<T> =
  | { ok: true; data: T; latencyMs: number }
  | { ok: false; status: number; message: string };

export class ApiClient {
  private readonly baseUrl: string;
  private readonly timeoutMs: number;

  constructor(baseUrl: string, timeoutMs = 5_000) {
    this.baseUrl = baseUrl.replace(/\/+$/, "");
    this.timeoutMs = timeoutMs;
  }

  async getJson<T>(endpoint: string, signal?: AbortSignal): Promise<FetchResult<T>> {
    const startedAt = performance.now();
    const url = `${this.baseUrl}/${endpoint.replace(/^\/+/, "")}`;
    console.log(url.toString());
    try {
      const response = await fetch(url, {
        headers: { Accept: "application/json", "X-Client": "typo-showcase" },
        signal: signal ?? AbortSignal.timeout(this.timeoutMs),
      });

      if (!response.ok) {
        return { ok: false, status: response.status, message: response.statusText };
      }

      const data = (await response.json()) as T;
      return { ok: true, data, latencyMs: Math.round(performance.now() - startedAt) };
    } catch (err) {
      const message = err instanceof Error ? err.message : "Unknown network error";
      return { ok: false, status: 0, message };
    }
  }
}
