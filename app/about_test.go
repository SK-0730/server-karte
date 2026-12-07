package main

import (
	"strings"
	"testing"
)

func TestAbout(t *testing.T) {
	info := (&App{}).About()
	if info.Version == "" || info.Version == "不明" {
		t.Fatalf("バージョンが取れない：%q", info.Version)
	}
	// 主な部品のライセンス表示が埋め込まれていること
	for _, want := range []string{"github.com/wailsapp/wails/v2", "golang.org/x/crypto", "npm: react", "SIL OPEN FONT LICENSE"} {
		if !strings.Contains(info.Notices, want) {
			t.Errorf("ライセンス表示に %q が含まれていない", want)
		}
	}
}
