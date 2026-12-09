# Libslm (Life is boring so let's make) Bash Dashboard

![Version](https://img.shields.io/github/package-json/v/libslm/bash-dashboard?style=for-the-badge)
![License](https://img.shields.io/github/license/libslm/bash-dashboard?style=for-the-badge)

## 📚 Index

- [Libslm (Life is boring so let's make) Bash Dashboard](#libslm-life-is-boring-so-lets-make-bash-dashboard)
  - [📚 Index](#-index)
  - [🧪 Introduction](#-introduction)
  - [✨ Features](#-features)
  - [🚀 Usage](#-usage)
    - [Basic Usage](#basic-usage)
    - [Selecting Sections](#selecting-sections)
    - [Options](#options)
    - [Examples](#examples)
  - [📊 Dashboard Sections](#-dashboard-sections)
  - [⚙️ Configuration](#-configuration)
    - [Default Settings](#default-settings)
    - [Argument Settings](#argument-settings)
    - [Cache Configuration](#cache-configuration)
    - [State and History](#state-and-history)
    - [Network Configuration](#network-configuration)
    - [UI Customization](#ui-customization)
      - [Box Drawing](#box-drawing)
      - [Progress Bars](#progress-bars)
      - [Percentage Visualization](#percentage-visualization)
      - [Dropdown](#dropdown)
  - [🛣️ Roadmap](#-roadmap)
  - [📝 Notes](#-notes)
  - [📄 License](#-license)

## 🧪 Introduction

Welcome to **Libslm Bash Dashboard** — a bash script for displaying device information in the terminal.

The project aims to make system monitoring more accessible and visually appealing without relying on heavyweight applications or graphical interfaces.

> ⚠️ Experimental: The project is under active development. Features, output and configuration may change without notice.

## ✨ Features

- **Modular sections** – Display only the information you need.
- **Flexible output direction** – Align dashboard output to the left or right.
- **Adjustable width** – Control the width of the dashboard output.
- **Customizable banner** – Enable or disable the dashboard banner.
- **Lightweight** – Built with Bash and standard command-line utilities.
- **Terminal-oriented** – Designed to provide readable system information directly in the terminal.

## 🚀 Usage

### Basic Usage

Run the dashboard without arguments to display all available sections.

```ts
./dashboard.sh
```

The general command syntax is:

```ts
dashboard.sh [section,...] [options]
```

### Selecting Sections

You can specify one or more sections as comma-separated values.

```
./dashboard.sh cpu
```

```
./dashboard.sh cpu,gpu,disk
```

If no sections are specified, the dashboard uses its default section configuration.

### Options

| Short | Long        | Description                                     |
|:------|:------------|:------------------------------------------------|
| -d    | --direction | Set output direction (left or right).           |
| -w    | --width     | Set output width. Minimum: MIN_WIDTH.           |
| -b    | --banner    | Show or hide the output banner (true or false). |
| -h    | --help      | Display the help information.                   |

**Direction**

Controls the alignment direction of the dashboard output.

```
./dashboard.sh --direction left
./dashboard.sh --direction right
```

**Width**

Sets the desired output width. The minimum allowed width is determined by the dashboard configuration.

```
./dashboard.sh --width 120
```

**Banner**

Controls whether the dashboard banner is displayed.

```
./dashboard.sh --banner true
./dashboard.sh --banner false
```

### Examples

Display the complete dashboard:

```
./dashboard.sh
```

Display CPU information only:

```
./dashboard.sh cpu
```

Display network information with right-aligned output:

```
./dashboard.sh network --direction right
```

Display selected sections with a custom width:

```
./dashboard.sh cpu,gpu,disk --width 120
```

Display selected sections without the banner:

```
./dashboard.sh cpu,memory --banner false
```

Display available options:

```
./dashboard.sh --help
```

## 📊 Dashboard Sections

The dashboard is divided into individual sections, allowing you to select exactly which information should be displayed.

| Section   | Description                                   |
|:----------|:----------------------------------------------|
| system    | General system information.                   |
| cpu       | CPU information and statistics.               |
| gpu       | GPU information and statistics.               |
| memory    | Memory usage and statistics.                  |
| disk      | Disk usage and storage information.           |
| processes | Running processes and related information.    |
| network   | Network interface information and statistics. |

Sections can be combined using comma-separated values.

```
./dashboard.sh system,cpu,memory,network
```

## ⚙️ Configuration

The dashboard uses a centralized configuration file to define default behavior, available arguments, cache settings and UI symbols.

Configuration is divided into logical sections, making it easier to customize individual parts of the dashboard.

### Default Settings

These values define the dashboard's default behavior when no corresponding command-line arguments are provided.

| Variable              | Default | Description                                 |
|:----------------------|:--------|:--------------------------------------------|
| `DEFAULT_SECTIONS`    | `all`   | Sections displayed by default.              |
| `DEFAULT_WIDTH`       | `80`    | Default output width.                       |
| `DEFAULT_DIRECTION`   | `left`  | Default output direction.                   |
| `DEFAULT_SHOW_BANNER` | `true`  | Whether the banner is displayed by default. |

### Argument Settings

These values define which arguments and values are accepted by the dashboard.

| Variable               | Default                                        | Description                     |
|:-----------------------|:-----------------------------------------------|:--------------------------------|
| `AVAILABLE_SECTIONS`   | `system,cpu,gpu,memory,disk,processes,network` | Available dashboard sections.   |
| `AVAILABLE_DIRECTIONS` | `left,right`                                   | Supported output directions.    |
| `AVAILABLE_BOOLEAN`    | `true,false`                                   | Supported boolean values.       |
| `MIN_WIDTH`            | `80`                                           | Minimum permitted output width. |

### Cache Configuration

The dashboard uses caching to reduce unnecessary system calls and improve execution performance.

Each cache has an associated time-to-live (TTL), defining how long cached information remains valid.

All cache files are stored in:

```bash
TMP_DIR="/tmp/sysmon"
```

The following settings control the individual caches:

| Cache                                 | TTL    | Description                                        |
|:--------------------------------------|-------:|:---------------------------------------------------|
| `SYSTEM_DISTRO_ARCH_KERNEL_CACHE_TTL` | 86400s | Distribution, architecture and kernel information. |
| `SYSTEM_UPTIME_CACHE_TTL`             | 60s    | System uptime.                                     |
| `SYSTEM_PACKAGES_CACHE_TTL`           | 3600s  | Installed package information.                     |
| `SYSTEM_UPDATES_CACHE_TTL`            | 1800s  | Available package updates.                         |
| `CPU_MODEL_CACHE_TTL`                 | 86400s | CPU model information.                             |
| `CPU_TEMPERATURE_CACHE_TTL`           | 5s     | CPU temperature.                                   |
| `NVIDIA_SMI_CACHE_TTL`                | 2s     | NVIDIA GPU information.                            |
| `MEMORY_TOTAL_CACHE_TTL`              | 86400s | Total system memory.                               |
| `DISK_TOTAL_CACHE_TTL`                | 86400s | Total disk capacity.                               |
| `NETWORK_WAN_CACHE_TTL`               | 1800s  | WAN information.                                   |

All TTL values are expressed in seconds.

### State and History

Some dashboard sections maintain state or historical data between executions.

| Variable                 | Description                                 |
|:-------------------------|:--------------------------------------------|
| `CPU_STATE_FILE`         | Stores CPU state information.               |
| `NETWORK_STATE_FILE`     | Stores network state information.           |
| `NETWORK_RX_STATE_FILE`  | Stores received network traffic history.    |
| `NETWORK_TX_STATE_FILE`  | Stores transmitted network traffic history. |
| `NETWORK_HISTORY_LENGTH` | Maximum network history length (`120`).     |

### Network Configuration

The network section uses a configurable network interface.

```bash
IFACE="REPLACE_WITH_INTERFACE"
```

Replace the placeholder with the name of your network interface.

For example:

```bash
IFACE="eth0"
```

The configured interface is used for network monitoring and traffic statistics.

### UI Customization

The dashboard uses Unicode characters to render its terminal interface.

These symbols can be customized through the configuration file.

> ℹ️ **Note:** The dashboard uses Unicode characters. Make sure your terminal supports UTF-8 for the intended appearance.

#### Box Drawing

| Variable                            | Default | Description                          |
|:------------------------------------|:-------:|:-------------------------------------|
| `UI_SYMBOL_BOX_HORIZONTAL`          | `─`     | Horizontal line.                     |
| `UI_SYMBOL_BOX_VERTICAL`            | `│`     | Vertical line.                       |
| `UI_SYMBOL_BOX_VERTICAL_LEFT`       | `┤`     | Vertical line with left connection.  |
| `UI_SYMBOL_BOX_VERTICAL_RIGHT`      | `├`     | Vertical line with right connection. |
| `UI_SYMBOL_BOX_VERTICAL_HORIZONTAL` | `┼`     | Four-way connection.                 |
| `UI_SYMBOL_BOX_UP`                  | `╵`     | Upward connection.                   |
| `UI_SYMBOL_BOX_UP_LEFT`             | `┘`     | Upper/left corner.                   |
| `UI_SYMBOL_BOX_UP_RIGHT`            | `└`     | Upper/right corner.                  |
| `UI_SYMBOL_BOX_UP_HORIZONTAL`       | `┴`     | Upward horizontal connection.        |
| `UI_SYMBOL_BOX_DOWN`                | `╷`     | Downward connection.                 |
| `UI_SYMBOL_BOX_DOWN_LEFT`           | `┐`     | Downward/left corner.                |
| `UI_SYMBOL_BOX_DOWN_RIGHT`          | `┌`     | Downward/right corner.               |
| `UI_SYMBOL_BOX_DOWN_HORIZONTAL`     | `┬`     | Downward horizontal connection.      |
| `UI_SYMBOL_BOX_LEFT`                | `╴`     | Left-facing connection.              |
| `UI_SYMBOL_BOX_RIGHT`               | `╶`     | Right-facing connection.             |

#### Progress Bars

| Variable            | Default | Description                    |
|:--------------------|:-------:|:-------------------------------|
| `UI_SYMBOL_BAR_OFF` | `░`     | Inactive progress bar segment. |
| `UI_SYMBOL_BAR_ON`  | `█`     | Active progress bar segment.   |

#### Percentage Visualization

| Variable            | Default    | Description                                   |
|:--------------------|:----------:|:----------------------------------------------|
| `UI_SYMBOL_PROCENT` | `▁▂▃▄▅▆▇█` | Characters used for percentage visualization. |

#### Dropdown

| Variable             | Default | Description         |
|:---------------------|:-------:|:--------------------|
| `UI_SYMBOL_DROPDOWN` | `▼`     | Dropdown indicator. |

## 🛣️ Roadmap

| Status | Feature                                               |
|:------:|:------------------------------------------------------|
|   ✅   | Modular dashboard sections                            |
|   ✅   | Configurable output direction and width               |
|   ✅   | Configurable UI symbols                               |
|   ✅   | Caching and state management                          |
|   🔲   | Improved argument parsing and validation              |
|   🔲   | Expanded hardware monitoring                          |
|   🔲   | Performance optimizations                             |
|   🔲   | Automated tests                                       |
|   🔲   | Additional customization options                      |

## 📝 Notes

- The dashboard requires Bash.
- Some sections may depend on external system utilities.
- Available information depends on the underlying hardware and operating system.
- Output may vary depending on terminal size and system configuration.

## 📄 License

This project is licensed under the MIT License.
