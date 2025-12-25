import QtQuick
import QtQuick.Controls
import enstein 1.0

// import "pages"

ApplicationWindow 

{
    id: mainWindow

    objectName: "Main"
    width: 800                         // Changed from 970 |   The New height and width are to accommodate the new Display size
    height: 1280                        // Changed from 800 |
    visible: true
    title: "Enstein Robot Studio"

    Rectangle 
    
    {

        id: homeWindowItem
        anchors.fill: parent
        visible: true

        HomeWindow 
        
        {

            id: homeWindow

        }
    }
    
}
