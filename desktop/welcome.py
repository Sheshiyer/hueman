"""First run and Replay Welcome. Controls edit a draft until the last step."""

from dataclasses import replace

from PySide6.QtCore import Qt, QTime, QRectF, QPointF
from PySide6.QtGui import QColor, QPainter, QPainterPath, QPen, QPalette
from PySide6.QtWidgets import (
    QCheckBox, QComboBox, QDialog, QFormLayout, QHBoxLayout, QLabel, QPushButton,
    QSpinBox, QStackedWidget, QTimeEdit, QVBoxLayout, QWidget,
)

from .engine import LABELS, PHASES, PRESETS, Look, Settings


def copy(text, *, heading=False):
    label = QLabel(text)
    label.setTextFormat(Qt.TextFormat.PlainText)
    label.setWordWrap(True)
    if heading:
        font = label.font()
        font.setPointSizeF(max(14, font.pointSizeF() + 4))
        font.setBold(True)
        label.setFont(font)
    return label


def clock(minutes):
    return f"{minutes // 60:02d}:{minutes % 60:02d}"


def preset_picker():
    presets = QComboBox()
    for preset in PRESETS:
        presets.addItem(preset.capitalize(), preset)
    return presets


def curve_picker():
    curves = QComboBox()
    curves.addItem("Max", "pro")
    curves.addItem("Gentle", "standard")
    return curves


class DayArc(QWidget):
    """Draw a single colored segment. Times and targets are also available as text."""

    def __init__(self):
        super().__init__()
        self.setMinimumHeight(max(128, 80 + 2 * self.fontMetrics().height()))
        self.setMinimumWidth(440)
        self.settings = Settings()
        self.active = 1

    def show_day(self, settings, phase):
        self.settings = settings
        self.active = phase
        self.setAccessibleName(". ".join(self.columns()))
        self.update()

    def columns(self):
        for i, minute in enumerate(self.settings.times):
            target = self.settings.curve[PHASES[i]]
            yield (f"{LABELS[i]}  ·  {clock(minute)}\n"
                   f"{target['kelvin']:,} K  ·  {target['brightnessPercent']}%")

    def paintEvent(self, event):
        painter = QPainter(self)
        painter.setRenderHint(QPainter.RenderHint.Antialiasing)
        accent = QColor("#F87060")
        muted = self.palette().color(QPalette.ColorRole.Mid)
        text = self.palette().color(QPalette.ColorRole.WindowText)
        w = self.width()
        n = len(self.settings.times)
        def point(t):
            return QPointF(4 + (w - 8) * t, 10 + 132 * (t - 0.5) ** 2)

        for i in range(n):
            start, end = point(i / n), point((i + 1) / n)
            middle = point((i + 0.5) / n)
            path = QPainterPath(start)
            path.quadTo(middle * 2 - (start + end) * 0.5, end)
            color = accent if i == self.active else muted
            painter.setPen(QPen(color, 4))
            painter.setBrush(Qt.BrushStyle.NoBrush)
            painter.drawPath(path)
            painter.setBrush(color)
            painter.drawEllipse(middle, 3, 3)
        for i, line in enumerate(self.columns()):
            font = self.font()
            font.setBold(i == self.active)
            painter.setFont(font)
            painter.setPen(text)
            painter.drawText(QRectF(i * w / n, 46, w / n, self.height() - 68), Qt.AlignmentFlag.AlignCenter, line)
            target = self.settings.curve[PHASES[i]]
            sample = Look(i, target["kelvin"], target["brightnessPercent"],
                          self.settings.preset, self.settings.tier)
            ramps = sample.ramps(6)
            for j in range(6):
                shade = QColor(*(ramp[j] // 257 for ramp in ramps))
                painter.fillRect(QRectF((i + 0.5) * w / n - 48 + j * 16, self.height() - 16, 16, 8), shade)
        painter.end()


class Welcome(QDialog):
    titles = ("The desk stays on. The light should change.",
              "How warm should your evening get?", "Your day with Hueman")

    def __init__(self, parent, settings, backend, save, available=True):
        super().__init__(parent)
        self.setWindowTitle("Welcome to Hueman")
        self.setMinimumWidth(600)
        self.base = settings or Settings()
        self.first = settings is None
        self.available = available
        self.save = save
        self.choice = None
        layout = QVBoxLayout(self)
        layout.setContentsMargins(24, 20, 24, 20)
        layout.setSpacing(12)
        row = QHBoxLayout()
        icon = QLabel()
        icon.setPixmap(self.windowIcon().pixmap(40, 40))
        row.addWidget(icon)
        row.addWidget(copy("Hueman", heading=True), 1)
        self.progress = QLabel()
        row.addWidget(self.progress)
        layout.addLayout(row)
        self.title = copy("", heading=True)
        layout.addWidget(self.title)
        self.arc = DayArc()
        layout.addWidget(self.arc)
        self.pages = QStackedWidget()
        layout.addWidget(self.pages)

        hours = QWidget()
        form = QFormLayout(hours)
        self.times = []
        for label, value in zip(LABELS, (self.base.day, self.base.night, self.base.sleep)):
            field = QTimeEdit(QTime(value // 60, value % 60))
            field.setDisplayFormat("HH:mm")
            form.addRow(label, field)
            self.times.append(field)
        self.use_sleep = QCheckBox("Include sleep")
        self.use_sleep.setChecked(self.base.use_sleep)
        form.addRow(self.use_sleep)
        self.transition = QSpinBox()
        self.transition.setRange(10, 180)
        self.transition.setSingleStep(10)
        self.transition.setSuffix(" min")
        self.transition.setValue(self.base.transition)
        form.addRow("Ease into each phase over", self.transition)
        self.pages.addWidget(hours)

        light = QWidget()
        form = QFormLayout(light)
        self.curve = curve_picker()
        self.curve.setCurrentIndex(self.curve.findData(self.base.tier))
        self.preset = preset_picker()
        self.preset.setCurrentIndex(self.preset.findData(self.base.preset))
        form.addRow("Warmth", self.curve)
        form.addRow("Starting preset", self.preset)
        self.explanation = copy("")
        form.addRow(self.explanation)
        form.addRow(copy("Only the preview changes until you save."))
        self.pages.addWidget(light)

        review = QWidget()
        review_layout = QVBoxLayout(review)
        self.summary = copy("")
        review_layout.addWidget(self.summary)
        self.reminders = QCheckBox("Remind me to look away for 20 seconds every 20 minutes")
        self.reminders.setChecked(self.base.reminders)
        review_layout.addWidget(self.reminders)
        review_layout.addWidget(copy(backend))
        review_layout.addWidget(copy("Use Ctrl+P in Hueman to pause or resume. Your settings stay on this computer."))
        review_layout.addStretch()
        self.pages.addWidget(review)

        self.error = copy("")
        self.error.hide()
        layout.addWidget(self.error)
        buttons = QHBoxLayout()
        self.cancel = QPushButton("Start Paused" if self.first else "Cancel")
        self.cancel.clicked.connect(self.reject)
        buttons.addWidget(self.cancel)
        buttons.addStretch()
        self.back = QPushButton("Back")
        self.back.clicked.connect(lambda: self.go(-1))
        buttons.addWidget(self.back)
        self.forward = QPushButton()
        self.forward.setDefault(True)
        self.forward.clicked.connect(lambda: self.go(1))
        buttons.addWidget(self.forward)
        layout.addLayout(buttons)
        for field in self.times:
            field.timeChanged.connect(self.refresh)
        self.use_sleep.toggled.connect(self.refresh)
        self.preset.currentIndexChanged.connect(self.refresh)
        self.curve.currentIndexChanged.connect(self.refresh)
        self.refresh()

    def draft(self):
        day, night, sleep = [field.time().msecsSinceStartOfDay() // 60000 for field in self.times]
        return replace(self.base, day=day, night=night, sleep=sleep, use_sleep=self.use_sleep.isChecked(),
                       transition=self.transition.value(), tier=self.curve.currentData(),
                       preset=self.preset.currentData(), reminders=self.reminders.isChecked())

    def refresh(self):
        draft = self.draft()
        self.arc.show_day(draft, 1)
        self.times[2].setEnabled(draft.use_sleep)
        step = self.pages.currentIndex()
        self.title.setText(self.titles[step])
        self.progress.setText(f"{step + 1} of {len(self.titles)}")
        self.back.setVisible(step > 0)
        last = "Start Automatic" if self.first else "Save Changes"
        if not self.available:
            last = "Save Paused"
        self.forward.setText("Continue" if step < 2 else last)
        details = {
            "health": "Choose Gentle for a lighter evening shift or Max for more warmth.",
            "sleep": "Only the red channel stays on, even during the day.",
            "reading": "A soft paper tone for long reading sessions.",
            "programming": "Inverts light and dark while following your warmth curve.",
            "biohacker": "Inverted colors with only the red channel enabled.",
            "sunglasses": "Neutral light at lower brightness.",
            "movie": "Lifts shadows without warming the image.",
            "overlay": "Adds an orange wash that deepens after wind-down.",
            "gaming": "Warm evening colors with a brighter wind-down.",
        }
        self.explanation.setText(details[draft.preset])
        mode = "Paused" if draft.paused or not self.available else draft.mode.capitalize()
        self.summary.setText(f"{self.preset.currentText()}  ·  {self.curve.currentText()}  ·  {mode}")
        try:
            draft.validate()
            self.error.hide()
            self.forward.setEnabled(True)
        except ValueError as error:
            self.error.setText(str(error))
            self.error.show()
            self.forward.setEnabled(False)

    def go(self, direction):
        step = self.pages.currentIndex() + direction
        if step == self.pages.count():
            self.finish(self.draft())
        else:
            self.pages.setCurrentIndex(step)
            self.refresh()

    def finish(self, choice):
        if not self.available:
            choice = replace(choice, paused=True, resume_at=0)
        try:
            self.save(choice)
        except (OSError, ValueError) as error:
            self.error.setText(f"Couldn’t save your choices. {error}")
            self.error.show()
            return
        self.choice = choice
        self.accept()

    def reject(self):
        if self.first:
            self.finish(Settings(paused=True))
        else:
            super().reject()
