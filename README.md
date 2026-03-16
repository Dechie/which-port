# which_port

**Kill any process by port — instantly.**  
A tiny Flutter desktop app for Linux developers who are tired of "port 3000 is already in use".

![Screenshot 1](screenshots/screenshot-1.png)
![Screenshot 2](screenshots/screenshot-2.jpg)

## Features

- Real-time list of all listening ports (`ss -tulpn`)
- Shows: **Port • Process name • PID • Protocol**
- One-click **Kill** button (works on Next.js, Laravel, Node, Vite, etc.)
- Smart fallback kill using `fuser` (kills even tricky dev servers)
- Dark / Light theme toggle
- Clean, fast UI (refreshes every 1.5 seconds)

## Requirements

- Linux (Ubuntu, Pop!_OS, Fedora, Arch, etc.)
- Flutter 3.11+ installed
- `ss` and `fuser` (already installed on 99% of distros)

## How to Run

```bash
git clone https://github.com/yourusername/which_port.git
cd which_port
flutter pub get
flutter run -d linux
```

## How to Build (for daily use)

```bash
flutter build linux --release
```

The ready-to-use executable will be here:  
`build/linux/x64/release/bundle/which_port`

Just double-click it or add to your applications menu.

## Usage

1. Open the app
2. Find the port you want to free (e.g. 3000, 8000, 8080)
3. Click **Kill**
4. Done — port is free instantly

**Tip:** Laravel `php artisan serve` sometimes restarts automatically. Just Ctrl+C in its terminal for a clean stop. But, even if it restarts, the port will have been already freed, which means you can continue using it. 

## Limitations

- Only kills processes **you own** (no root/sudo)
- System ports (80, 443, 3306, etc.) usually need `sudo` — not supported yet

