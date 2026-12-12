// Stand-in for the VirtualKeyboardLoader that newer Plasma no longer ships.
// It disables the on-screen keyboard (its button stays hidden).
import QtQuick 2.15

Item {
    property Item screenRoot
    property Item mainStack
    property Item mainBlock
    property Item passwordField
    readonly property bool keyboardActive: false
    readonly property int status: Loader.Null
    function showHide() {}
}
