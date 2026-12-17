import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

// Session lock (ext-session-lock), checked against PAM. Lock with
// `qs ipc call lock lock`; hypridle does this on idle and before sleep.
// Each monitor gets a LockSurface; they share the password typed so far.
Scope {
    id: root

    property string password: ""
    property bool checking: false
    property string error: ""

    function lock(): void {
        sessionLock.locked = true;
    }

    function tryUnlock(): void {
        if (password === "" || checking)
            return;
        error = "";
        checking = pam.start();
        if (!checking)
            error = "Couldn't start authentication";
    }

    WlSessionLock {
        id: sessionLock

        onLockedChanged: {
            root.password = "";
            root.error = "";
        }

        LockSurface {
            lock: root
        }
    }

    PamContext {
        id: pam

        configDirectory: "pam"      // relative to this file
        config: "password.conf"

        onPamMessage: {
            if (pam.responseRequired)
                pam.respond(root.password);
        }
        onCompleted: result => {
            root.checking = false;
            if (result === PamResult.Success) {
                sessionLock.locked = false;
            } else {
                root.password = "";
                root.error = result === PamResult.Failed ? "Wrong password" : "Authentication error";
            }
        }
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            root.lock();
        }
    }
}
