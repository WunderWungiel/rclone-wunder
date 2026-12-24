// Sync files and directories to and from local and remote object stores
//
// This is a custom rclone build: stock rclone plus the chomikuj, dfiley,
// telegram and terabox backends.
package main

import (
	_ "github.com/WunderWungiel/rclone-chomikuj/backend/chomikuj" // import chomikuj backend
	_ "github.com/WunderWungiel/rclone-dfiley/backend/dfiley"     // import dfiley backend
	_ "github.com/WunderWungiel/rclone-telegram/backend/telegram" // import telegram backend
	_ "github.com/WunderWungiel/rclone-terabox/backend/terabox"   // import terabox backend
	_ "github.com/rclone/rclone/backend/all"                      // import all backends
	"github.com/rclone/rclone/cmd"
	_ "github.com/rclone/rclone/cmd/all"    // import all commands
	_ "github.com/rclone/rclone/lib/plugin" // import plugins
)

func main() {
	cmd.Main()
}
