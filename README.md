# Trash Plugin

A macOS trash management plugin for Loom that provides safe and efficient trash operations.

## Installation

Add to your `~/.config/syntropy/config.toml`:

```toml
[plugins.syntropy-trash]
git = "https://github.com/marjan89/trash.git"
tag = "v1.0.0"
```

## Features

- **Empty Trash** - Permanently delete all items in your trash with confirmation
- **Delete Selected Items** - Browse trash contents with previews and selectively delete items
  - View file size and type information
  - Multi-select support for batch deletion
  - Built-in safety confirmations

## Tasks

### `empty_trash`

Empties the entire macOS trash directory. Requires user confirmation before executing.

### `delete_selected`

Interactive multi-select task that displays all trash items with previews including file size and type. Select one or more items to permanently delete.

## Platform Support

- macOS only (uses `~/.Trash/`)

## Usage

Run `syntropy` and select the trash plugin to access available tasks.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
