"""The window and tray share one local store and one display session."""

from dataclasses import replace
from datetime import datetime
from pathlib import Path
import time

from PySide6.QtCore import Qt, QTimer
from PySide6.QtGui import QShortcut, QKeySequence
from PySide6.QtWidgets import (
    QApplication, QComboBox, QFormLayout, QHBoxLayout, QLabel, QMainWindow, QMenu,
    QMessageBox, QPushButton, QSlider, QSystemTrayIcon, QVBoxLayout, QWidget,
)

from .displays import DisplaySession, native_driver
from .engine import LABELS, Settings
from .scene import DayArc, style_window
from .welcome import Welcome, copy, curve_picker, preset_picker


class Hueman(QMainWindow):
    def __init__(self, path: Path, driver_factory=native_driver, tray=True):
        super().__init__()
        self.path = path
        self.driver_factory = driver_factory
        self.session = None
        self.last_look = None
        self.failed = False
        self.settings = None
        self.next_break = time.monotonic() + 1200
        self.reminder = None
        self.setWindowTitle("Hueman")
        self.setMinimumWidth(660)
        style_window(self)
        container = QWidget()
        container.setObjectName("canvas")
        self.setCentralWidget(container)
        layout = QVBoxLayout(container)
        layout.setContentsMargins(24, 20, 24, 20)
        layout.setSpacing(14)

        top = QHBoxLayout()
        icon = QLabel()
        icon.setPixmap(self.windowIcon().pixmap(44, 44))
        top.addWidget(icon)
        top.addWidget(copy("Hueman", heading=True), 1)
        self.pause = QPushButton("Pause")
        self.pause.setObjectName("primary")
        self.pause.clicked.connect(self.toggle_pause)
        top.addWidget(self.pause)
        self.timed = QPushButton("Pause for")
        pauses = QMenu(self.timed)
        for label, minutes in [("15 minutes", 15), ("1 hour", 60)]:
            pauses.addAction(label, lambda checked=False, m=minutes: self.pause_for(m))
        self.timed.setMenu(pauses)
        top.addWidget(self.timed)
        layout.addLayout(top)
        self.arc = DayArc()
        self.status = self.arc.sky.heading
        layout.addWidget(self.arc)

        controls = QWidget()
        controls.setObjectName("panel")
        stack = QVBoxLayout(controls)
        stack.setContentsMargins(18, 16, 18, 16)
        stack.setSpacing(14)
        pickers = QHBoxLayout()
        pickers.setSpacing(16)
        stack.addLayout(pickers)
        form = QFormLayout()
        form.setFieldGrowthPolicy(QFormLayout.FieldGrowthPolicy.AllNonFixedFieldsGrow)
        form.setHorizontalSpacing(20)
        form.setVerticalSpacing(10)
        self.mode = QComboBox()
        self.mode.addItem("Automatic", "automatic")
        self.mode.addItem("Manual", "manual")
        self.curve = curve_picker()
        self.preset = preset_picker()
        for name, field in [("Mode", self.mode), ("Preset", self.preset), ("Warmth", self.curve)]:
            column = QVBoxLayout()
            column.setSpacing(6)
            label = QLabel(name)
            label.setObjectName("hint")
            label.setBuddy(field)
            field.setAccessibleName(name)
            column.addWidget(label)
            column.addWidget(field)
            pickers.addLayout(column, 1)
        self.temperature = self.add_slider(form, "Temperature", 0, 10000, 100, " K")
        self.brightness = self.add_slider(form, "Brightness", 10, 120, 1, "%")
        stack.addLayout(form)
        layout.addWidget(controls)
        self.mode.activated.connect(self.change_mode)
        self.curve.activated.connect(self.change_preset)
        self.preset.activated.connect(self.change_preset)
        self.message = copy("")
        self.message.setObjectName("hint")
        layout.addWidget(self.message)

        buttons = QHBoxLayout()
        setup = QPushButton("Schedule && Welcome…")
        setup.clicked.connect(self.welcome)
        buttons.addWidget(setup)
        self.retry = QPushButton("Retry display")
        self.retry.clicked.connect(self.connect_driver)
        self.retry.hide()
        buttons.addWidget(self.retry)
        buttons.addStretch()
        quit_button = QPushButton("Quit Hueman")
        quit_button.clicked.connect(QApplication.quit)
        buttons.addWidget(quit_button)
        layout.addLayout(buttons)
        QShortcut(QKeySequence("Ctrl+P"), self, activated=self.toggle_pause)
        QShortcut(QKeySequence("Ctrl+Q"), self, activated=QApplication.quit)

        self.tray = None
        if tray and QSystemTrayIcon.isSystemTrayAvailable():
            self.tray = QSystemTrayIcon(self.windowIcon(), self)
            menu = QMenu(self)
            menu.addAction("Open Hueman", self.open_window)
            self.pause_action = menu.addAction("Pause", self.toggle_pause)
            menu.addAction("Pause for 15 minutes", lambda: self.pause_for(15))
            menu.addAction("Pause for 1 hour", lambda: self.pause_for(60))
            menu.addSeparator()
            menu.addAction("Quit Hueman", QApplication.quit)
            self.tray.setContextMenu(menu)
            self.tray.activated.connect(self.tray_clicked)
            self.tray.show()
        self.timer = QTimer(self)
        self.timer.timeout.connect(self.tick)
        self.timer.setInterval(1000)

    def add_slider(self, form, name, low, high, step, unit):
        row = QHBoxLayout()
        slider = QSlider(Qt.Orientation.Horizontal)
        slider.setObjectName(name.lower())
        slider.setMinimumHeight(22)
        slider.setAccessibleName(name)
        slider.setRange(low, high)
        slider.setSingleStep(step)
        slider.setPageStep(step * 10)
        value = QLabel()
        value.setAlignment(Qt.AlignmentFlag.AlignRight | Qt.AlignmentFlag.AlignVCenter)
        value.setMinimumWidth(76)
        slider.valueChanged.connect(lambda n: value.setText(f"{n:,}{unit}"))
        value.setText(f"{slider.value():,}{unit}")
        slider.sliderReleased.connect(self.manual)
        slider.actionTriggered.connect(lambda _: self.manual() if not slider.isSliderDown() else None)
        row.addWidget(slider)
        row.addWidget(value)
        form.addRow(name, row)
        return slider

    def start(self):
        try:
            self.settings = Settings.load(self.path)
        except FileNotFoundError:
            pass
        except (OSError, ValueError, TypeError) as error:
            QMessageBox.warning(self, "Check your settings",
                                f"Hueman couldn’t load your settings. Filtering is off.\n{error}\n"
                                "Save a new schedule to replace the file.")
            self.settings = Settings(paused=True)
        self.connect_driver()
        if self.settings is None:
            self.welcome()
        self.timer.start()

    def connect_driver(self):
        try:
            if self.session:
                self.session.restore()
                self.session.driver.close()
                self.session = None
            self.session = DisplaySession(self.driver_factory())
            self.session.check()
            self.failed = False
            self.last_look = None
            self.retry.hide()
            self.backend = self.session.driver.name
            self.message.setText(self.backend + ("  ·  Close to tray" if self.tray else "  ·  Keep this window open or minimized"))
        except Exception as error:
            self.display_error(error)
        if self.settings:
            self.tick(force=True)

    def display_error(self, error):
        self.failed = True
        self.backend = f"Filter unavailable. {error}"
        self.message.setText(self.backend)
        self.status.setText("Check display")
        self.arc.sky.caption.setText("FILTER OFF")
        self.arc.sky.detail.setText("Retry when your display is ready.")
        self.retry.show()
        if self.tray:
            self.tray.setToolTip(self.backend)
            self.open_window()

    def welcome(self):
        dialog = Welcome(self, self.settings, self.backend, lambda s: s.save(self.path), not self.failed)
        if dialog.exec():
            self.settings = dialog.choice
            self.next_break = time.monotonic() + 1200
            self.tick(force=True)
        dialog.deleteLater()

    def change(self, **fields):
        updated = replace(self.settings, **fields)
        try:
            updated.save(self.path)
        except (ValueError, OSError) as error:
            self.message.setText(f"Couldn’t save this change. {error}")
            # Pause must still restore the screen if storage is unavailable.
            if not updated.paused:
                updated = replace(self.settings, resume_at=0)
        self.settings = updated
        self.tick(force=True)

    def toggle_pause(self):
        if self.settings:
            self.change(paused=not self.settings.paused, resume_at=0)

    def pause_for(self, minutes):
        if self.settings:
            self.change(paused=True, resume_at=int(time.time()) + 60 * minutes)

    def change_mode(self):
        fields = {"mode": self.mode.currentData(), "paused": False, "resume_at": 0}
        if fields["mode"] == "manual" and self.last_look:
            fields.update(kelvin=self.last_look.kelvin, brightness=self.last_look.brightness)
        self.change(**fields)

    def change_preset(self):
        preset, tier = self.preset.currentData(), self.curve.currentData()
        night = replace(self.settings, preset=preset, tier=tier).curve["night"]
        self.change(preset=preset, tier=tier, kelvin=night["kelvin"], brightness=night["brightnessPercent"])

    def manual(self):
        self.change(mode="manual", kelvin=self.temperature.sliderPosition(),
                    brightness=self.brightness.sliderPosition(), paused=False, resume_at=0)

    def tick(self, force=False):
        s = self.settings
        if not s:
            return
        if s.resume_at and time.time() >= s.resume_at:
            self.toggle_pause()
            return
        now = datetime.now()
        look = s.look(now.hour * 60 + now.minute)
        if not s.reminders or s.paused or self.failed:
            self.next_break = time.monotonic() + 1200
        elif time.monotonic() >= self.next_break and not QApplication.activeModalWidget():
            self.next_break = time.monotonic() + 1220
            self.reminder = QMessageBox(self)
            self.reminder.setWindowTitle("Hueman")
            self.reminder.setText("Look away from your screen for 20 seconds.")
            self.reminder.show()
            QTimer.singleShot(20000, self.reminder.close)
        if not force and (self.failed or look == self.last_look):
            return
        self.mode.setCurrentIndex(self.mode.findData(s.mode))
        self.curve.setCurrentIndex(self.curve.findData(s.tier))
        self.preset.setCurrentIndex(self.preset.findData(s.preset))
        self.temperature.setValue(look.kelvin if look else s.kelvin)
        self.brightness.setValue(look.brightness if look else s.brightness)
        self.pause.setText("Resume" if s.paused else "Pause")
        self.arc.show_day(s, look.phase if look else replace(s, paused=False).look(now.hour * 60 + now.minute).phase)
        self.temperature.setEnabled(not s.paused)
        self.brightness.setEnabled(not s.paused)
        if self.tray:
            self.pause_action.setText(self.pause.text())
        if self.failed:
            return
        try:
            self.session.apply(look)
        except Exception as error:
            self.display_error(error)
            return
        self.last_look = look
        if look:
            phase = LABELS[look.phase] if s.mode == "automatic" else "Manual"
            title = f"{phase}  ·  {look.kelvin:,} K  ·  {look.brightness}%"
        elif s.resume_at:
            title = "Paused until " + datetime.fromtimestamp(s.resume_at).strftime("%H:%M")
        else:
            title = "Paused"
        self.arc.sky.caption.setText(f"{s.preset.upper()}    /    {s.mode.upper()}")
        self.status.setText(phase if look else "Paused")
        self.arc.sky.detail.setText(f"{look.kelvin:,} K  ·  {look.brightness}%" if look else
                                    (title if s.resume_at else "Original display colors"))
        if self.tray:
            self.tray.setToolTip(f"Hueman · {title}")

    def open_window(self):
        self.showNormal()
        self.raise_()
        self.activateWindow()

    def tray_clicked(self, reason):
        if reason in (QSystemTrayIcon.ActivationReason.Trigger, QSystemTrayIcon.ActivationReason.DoubleClick):
            self.open_window()

    def closeEvent(self, event):
        if self.tray and QSystemTrayIcon.isSystemTrayAvailable():
            event.ignore()
            self.hide()
        else:
            event.accept()
            QApplication.quit()

    def shutdown(self):
        self.timer.stop()
        if self.session:
            session, self.session = self.session, None
            try:
                session.close()
            except Exception:
                QMessageBox.warning(self, "Check your display",
                                    "Hueman couldn’t restore every display. If the colors still look "
                                    "different, sign out of your desktop and back in.")
