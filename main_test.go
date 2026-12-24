package main

import (
	"testing"

	"github.com/rclone/rclone/fs"
	"github.com/stretchr/testify/assert"
)

// The custom backends must be linked in alongside the stock ones, or this
// binary can't stand in for stock rclone.
func TestBackendsRegistered(t *testing.T) {
	for _, name := range []string{
		"chomikuj", "dfiley", "telegram", "terabox", // custom
		"local", "crypt", "drive", "s3", // a sample of stock
	} {
		_, err := fs.Find(name)
		assert.NoError(t, err, name)
	}
}
