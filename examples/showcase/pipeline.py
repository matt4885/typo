# Python syntax showcase: dataclasses, typing, decorators, and generators
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Iterable, Iterator


@dataclass(slots=True)
class MetricSample:
    service: str
    latency_ms: float
    ok: bool = True
    tags: dict[str, str] = field(default_factory=dict)


def rolling_p95(samples: Iterable[MetricSample], window: int = 20) -> Iterator[tuple[str, float]]:
    """Yield (service, p95_latency_ms) across a sliding window of healthy samples."""
    buckets: dict[str, list[float]] = {}

    for sample in samples:
        if not sample.ok:
            continue
        buf = buckets.setdefault(sample.service, [])
        buf.append(sample.latency_ms)
        if len(buf) > window:
            del buf[0]

        ordered = sorted(buf)
        idx = min(len(ordered) - 1, int(0.95 * (len(ordered) - 1)))
        yield (sample.service, round(ordered[idx], 2))


if __name__ == "__main__":
    demo = [
        MetricSample("auth", 4.2, tags={"region": "us-east"}),
        MetricSample("auth", 11.8, tags={"region": "us-east"}),
        MetricSample("search", 23.5, tags={"region": "eu-west"}),
    ]
    for svc, p95 in rolling_p95(demo, window=10):
        print(f"{svc:>8}: p95 = {p95:.2f} ms")
