"""The same three lakeside views used on Mac, rendered from DayLandscape."""

from pathlib import Path

from PySide6.QtCore import Qt, QRectF
from PySide6.QtGui import QColor, QPainter, QPainterPath, QPixmap, QPalette
from PySide6.QtWidgets import QHBoxLayout, QLabel, QPushButton, QVBoxLayout, QWidget

from .engine import LABELS, PHASES, Look, Settings


def style_window(window):
    dark = window.palette().color(QPalette.ColorRole.Window).lightness() < 128
    canvas, panel, line = ("#18191c", "#25272c", "#41454a") if dark else ("#f6f7f9", "#ffffff", "#d9dde2")
    ink, secondary = ("#fafafa", "#bfc5cd") if dark else ("#162638", "#526274")
    accent, selected = ("#ffa890", "#472f30") if dark else ("#ac3828", "#fff1ed")
    window.setObjectName("hueman")
    window.setStyleSheet(f"""
        #hueman, QWidget#canvas {{ background: {canvas}; color: {ink}; }}
        QWidget#panel {{ background: {panel}; border: 1px solid {line}; border-radius: 14px; }}
        QLabel, QCheckBox {{ color: {ink}; }}
        QLabel#hint {{ color: {secondary}; }}
        QLabel#issue {{ color: {accent}; }}
        QLabel#sky {{ color: #ffffff; background: transparent; }}
        QPushButton, QComboBox, QTimeEdit, QSpinBox {{
            background-color: {panel}; color: {ink}; border: 1px solid {line};
            border-radius: 8px; padding: 6px 12px; min-height: 18px;
        }}
        QPushButton:disabled, QTimeEdit:disabled {{ color: {secondary}; background-color: {canvas}; }}
        QPushButton#primary:enabled {{ background-color: #102542; border-color: #102542; color: white; font-weight: 600; }}
        #phase {{ background: {panel}; color: {ink}; border: 1px solid {line}; padding: 9px 4px; border-radius: 10px; }}
        QPushButton#phase:checked, QLabel#phase[active="true"] {{ background-color: {selected}; border-color: #f87060; color: {accent}; font-weight: 600; }}
        QPushButton:enabled:hover, QPushButton#primary:enabled:hover {{ border-color: #f87060; }}
        QPushButton:focus, QComboBox:focus, QTimeEdit:focus, QSpinBox:focus, QSlider:focus {{
            border: 2px solid {accent}; padding: 5px 11px;
        }}
        QPushButton#phase:focus {{ border: 2px solid {accent}; padding: 8px 3px; }}
        QSlider {{ background: transparent; }}
        QSlider:focus {{ padding: 0; border-radius: 7px; }}
        QSlider::groove:horizontal {{ height: 5px; border-radius: 2px; background: {line}; }}
        QSlider::add-page:horizontal {{ background: transparent; }}
        QSlider::sub-page:horizontal {{ background: #e26650; border-radius: 2px; }}
        QSlider#brightness::sub-page:horizontal {{ background: #26829a; }}
        QSlider::handle:horizontal {{ background: {panel}; border: 2px solid {secondary}; width: 12px; margin: -6px 0; border-radius: 7px; }}
        QSlider::sub-page:horizontal:disabled {{ background: {line}; }}
    """)


class Sky(QWidget):
    def __init__(self):
        super().__init__()
        self.phase = 1
        self.images = [QPixmap(str(Path(__file__).with_name(f"sky-{name}.png"))) for name in PHASES]
        self.setMinimumHeight(max(118, self.fontMetrics().height() * 6))
        stack = QVBoxLayout(self)
        stack.setContentsMargins(24, 16, 24, 16)
        stack.setSpacing(4)
        self.caption, self.heading, self.detail = QLabel(), QLabel(), QLabel()
        for label, scale in [(self.caption, 0.9), (self.heading, 1.75), (self.detail, 1)]:
            label.setObjectName("sky")
            label.setTextFormat(Qt.TextFormat.PlainText)
            font = label.font()
            font.setPointSizeF(max(9, font.pointSizeF() * scale))
            font.setBold(label != self.detail)
            label.setFont(font)
            stack.addWidget(label)

    def paintEvent(self, event):
        painter = QPainter(self)
        painter.setRenderHint(QPainter.RenderHint.Antialiasing)
        painter.setRenderHint(QPainter.RenderHint.SmoothPixmapTransform)
        path = QPainterPath()
        path.addRoundedRect(QRectF(self.rect()), 16, 16)
        painter.setClipPath(path)
        painter.fillRect(self.rect(), QColor("#102542"))
        painter.drawPixmap(self.rect(), self.images[self.phase])
        painter.end()


class DayArc(QWidget):
    """Display the schedule in local time. Welcome selections are previews only."""

    def __init__(self, preview=False):
        super().__init__()
        self.settings = Settings()
        self.active = 1
        self.preview = preview
        self.sky = Sky()
        stack = QVBoxLayout(self)
        stack.setContentsMargins(0, 0, 0, 0)
        stack.setSpacing(10)
        stack.addWidget(self.sky)
        row = QHBoxLayout()
        row.setSpacing(10)
        self.phases = []
        for i in range(len(PHASES)):
            button = QPushButton() if preview else QLabel()
            button.setObjectName("phase")
            button.setMinimumHeight(2 * button.fontMetrics().height() + 24)
            if preview:
                button.setCheckable(True)
                button.setAutoDefault(False)
                button.clicked.connect(lambda checked=False, index=i: self.show_day(self.settings, index))
                button.setToolTip("Preview " + LABELS[i])
            else:
                button.setAlignment(Qt.AlignmentFlag.AlignCenter)
            self.phases.append(button)
            row.addWidget(button, 1)
        stack.addLayout(row)
        self.show_day(self.settings, self.active)

    def sample(self):
        target = self.settings.curve[PHASES[self.active]]
        look = Look(self.active, target["kelvin"], target["brightnessPercent"],
                    self.settings.preset, self.settings.tier)
        ramps = look.ramps(8)
        image = QPixmap(144, 32)
        painter = QPainter(image)
        for i in range(8):
            painter.fillRect(i * 18, 0, 18, 32, QColor(*(ramp[i] // 257 for ramp in ramps)))
        painter.end()
        return image

    def show_day(self, settings, phase):
        self.settings = settings
        self.active = phase if phase < len(settings.times) else 1
        self.sky.phase = self.active
        self.sky.update()
        for i, button in enumerate(self.phases):
            enabled = i < len(settings.times)
            button.setVisible(enabled)
            if enabled:
                minute = settings.times[i]
                target = settings.curve[PHASES[i]]
                label = (f"{LABELS[i]}  ·  {minute // 60:02d}:{minute % 60:02d}\n"
                         f"{target['kelvin']:,} K  ·  {target['brightnessPercent']}%")
                button.setText(label)
                if self.preview:
                    button.setChecked(i == self.active)
                else:
                    button.setProperty("active", i == self.active and not settings.paused and settings.mode == "automatic")
                    button.style().unpolish(button)
                    button.style().polish(button)
        if self.preview:
            self.sky.detail.setText(f"{LABELS[self.active]} preview   ·   {settings.preset.capitalize()}")
