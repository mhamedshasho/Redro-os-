# Product Requirements

## Target user

A person moving from Windows to Linux who expects familiar desktop navigation and does not want routine tasks to require terminal commands.

## Required desktop capabilities

- Application launcher with search and clear application categories.
- Persistent taskbar/panel with running-app indicators.
- File manager with common locations, removable drives, and trash.
- Graphical settings for display, network, sound, keyboard, mouse, users, and appearance.
- Notifications and quick access to common system controls.
- Screenshots and window management.
- Graphical software installation using the native distribution ecosystem.
- Graphical update notifications, progress, and reboot guidance.
- First-run welcome flow with concise guidance.

## Native Redro Welcome Center

- Must be a real Linux desktop application using Qt 6, QML, and C++.
- Must use native desktop integration; no website or WebView wrapper.
- Must provide a dashboard and first-use tutorial that can be revisited.
- Must link users to applications, appearance/settings, updates, help, and About information.
- Must expose a user-controlled autostart-on-login option with a clear ON/OFF state.
- Autostart preference is per-user and does not require administrator privileges.
- Manual launch remains available when autostart is disabled.
- Do not claim a feature is available until it is packaged and tested in the target image.

## Design language

Use the Redro identity: charcoal/black surfaces with Redro red accents and white/neutral surfaces. Prioritize readable contrast, accessible focus states, consistent icons, RTL readiness where practical, and restrained motion. Avoid blue as a dominant brand color.

## Edition targets

- Core: Arch Linux with KDE Plasma; strict ISO ceiling below 2,000,000,000 bytes.
- Core Light: Arch Linux with XFCE; target ISO below 1.5 GB for older and resource-limited PCs, without sacrificing essential hardware or security support.
- Both editions use the official Arch Linux repositories and pacman. Keep their package profiles, build definitions, desktop configuration, and image validation independent.

## Non-goals

- Modifying Windows 11 or presenting the project as a Windows derivative.
- Promising universal Windows application compatibility.
- Replacing mature Linux applications without a demonstrated need.
- Disabling security updates or removing essential hardware support to reduce image size.
- Requiring cloud accounts or a network service for basic desktop use.

## Image policy

Only approved Redro logos and reviewed non-geographical abstract/technology artwork. No cities, landmarks, skylines, maps, governorates, or geographical references.
