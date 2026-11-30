import Quickshell
import qs.bar
import qs.bar.notifications
import qs.services

ShellRoot {
    Bar {
    }
    DismissLayer {
        barHeight: Ui.barHeight
    }
    NotificationToasts {
        barHeight: Ui.barHeight
    }
}
