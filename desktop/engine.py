"""Local preferences and the HuemanBarKit schedule, in local minutes since midnight."""

from dataclasses import asdict, dataclass
import json
from pathlib import Path
import tempfile

DATA = json.loads(Path(__file__).with_name("catalog.json").read_text(encoding="utf-8"))
# Dark needs a composited vignette. Custom needs a phase editor.
PRESETS = tuple(name for name in DATA["presets"] if name not in ("dark", "custom"))
PHASES = ("day", "night", "sleep")
LABELS = ("Day", "Wind-down", "Sleep")


@dataclass(frozen=True)
class Settings:
    day: int = 420
    night: int = 1140
    sleep: int = 1380
    use_sleep: bool = True
    transition: int = 60
    preset: str = "health"
    tier: str = "pro"
    mode: str = "automatic"
    kelvin: int = 3400
    brightness: int = 80
    reminders: bool = False
    paused: bool = False
    resume_at: int = 0

    @property
    def times(self):
        return (self.day, self.night, self.sleep) if self.use_sleep else (self.day, self.night)

    @property
    def curve(self):
        return DATA["presets"][self.preset][self.tier]

    def validate(self):
        for value, low, high in [
            (self.day, 0, 1439), (self.night, 0, 1439), (self.sleep, 0, 1439),
            (self.transition, 10, 180), (self.kelvin, 0, 10000), (self.brightness, 10, 120),
            (self.resume_at, 0, 2**40),
        ]:
            if type(value) is not int or not low <= value <= high:
                raise ValueError("Check your times, warmth and brightness.")
        if any(type(value) is not bool for value in (self.paused, self.reminders, self.use_sleep)):
            raise ValueError("Invalid preference.")
        if self.mode not in ("automatic", "manual") or self.tier not in ("pro", "standard") or self.preset not in PRESETS:
            raise ValueError("Unknown mode, curve or preset.")
        if self.paused is False and self.resume_at:
            raise ValueError("A timer requires a pause.")
        wind_down = (self.night - self.day) % 1440
        if wind_down == 0 or (self.use_sleep and wind_down >= (self.sleep - self.day) % 1440):
            raise ValueError("Choose distinct hours in the order Day, Wind-down, Sleep.")

    def save(self, path):
        self.validate()
        path.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as stream:
            temp = Path(stream.name)
        try:
            temp.write_text(json.dumps(asdict(self), indent=2) + "\n", encoding="utf-8")
            temp.replace(path)
        finally:
            temp.unlink(missing_ok=True)

    @classmethod
    def load(cls, path):
        data = json.loads(path.read_text(encoding="utf-8"))
        if not isinstance(data, dict) or "mode" not in data:
            raise ValueError("Incomplete settings.")
        settings = cls(**data)
        settings.validate()
        return settings

    def look(self, minute):
        elapsed = [(minute - start) % 1440 for start in self.times]
        phase = elapsed.index(min(elapsed))
        if self.paused:
            return None
        if self.mode == "manual":
            return Look(phase, self.kelvin, self.brightness, self.preset, self.tier)
        previous = self.curve[PHASES[(phase - 1) % len(elapsed)]]
        current = self.curve[PHASES[phase]]
        progress = min(1, elapsed[phase] / self.transition)

        def interpolate(key):
            return int(previous[key] + (current[key] - previous[key]) * progress + 0.5)

        return Look(phase, interpolate("kelvin"), interpolate("brightnessPercent"), self.preset, self.tier)


@dataclass(frozen=True)
class Look:
    phase: int
    kelvin: int
    brightness: int
    preset: str
    tier: str

    def channels(self):
        """Return per-channel scale and offset, including paper, inversion and orange tint."""
        spec = DATA["presets"][self.preset][self.tier]
        row, fraction = divmod(self.kelvin, 100)
        low, high = DATA["rgb"][row], DATA["rgb"][min(row + 1, 100)]
        paper = spec["usesGrayscale"]
        tint = "day" if self.phase == 0 else "night"
        alpha = spec[tint + "OverlayOpacity"] / 100
        dim = 1 - spec[tint + "OverlayDim"] / 100
        for channel, (a, b) in enumerate(zip(low, high)):
            white = a + (b - a) * fraction / 100
            value = white * min(1, self.brightness / 100)
            if paper:
                value *= (0.94, 0.88, 0.76)[channel]
            slope, offset = (0.86 * value, 0.05 * value) if paper else (value, 0)
            if spec["invertsColors"]:
                slope, offset = -slope, offset + slope
            pigment = (1, 165 / 255, 0)[channel]
            yield slope * (1 - alpha), offset * (1 - alpha) + alpha * dim * pigment

    def ramps(self, size):
        exponent = 100 / (self.brightness * 1.15) if self.brightness > 100 else 1

        def ramp(scale, offset):
            return tuple(round(65535 * max(0, min(1, offset + scale * i / (size - 1))) ** exponent)
                         for i in range(size))

        return tuple(ramp(*pair) for pair in self.channels())

    def matrix(self):
        # The Windows matrix is linear. Lift shadows above 100% while preserving white.
        boost = max(0, self.brightness / 100 - 1)
        entries = [0.0] * 25
        for i, (slope, offset) in enumerate(self.channels()):
            entries[i * 6] = slope * (1 - boost)
            entries[20 + i] = offset + boost * abs(slope)
        entries[18] = entries[24] = 1.0
        return entries
