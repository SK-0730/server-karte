package main

import (
	_ "embed"
	"encoding/json"
)

// 「このアプリについて」で見せる、バージョンと第三者ソフトウェアのライセンス表示。
// exe だけを配布しても表示が一緒に届くように、ファイルを exe に埋め込む。
// THIRD_PARTY_NOTICES.txt は scripts/gen-notices.sh で作る。

//go:embed THIRD_PARTY_NOTICES.txt
var thirdPartyNotices string

//go:embed wails.json
var wailsConfig []byte

// AboutInfo は「このアプリについて」の中身。
type AboutInfo struct {
	Version string `json:"version"`
	Notices string `json:"notices"`
}

// About はバージョン（wails.json の info.productVersion）とライセンス表示を返す。
// 受診の記録（diagnoses.app_version）にも同じ版を残す。
func (a *App) About() AboutInfo {
	return AboutInfo{Version: productVersion(), Notices: thirdPartyNotices}
}

func productVersion() string {
	var cfg struct {
		Info struct {
			ProductVersion string `json:"productVersion"`
		} `json:"info"`
	}
	if err := json.Unmarshal(wailsConfig, &cfg); err != nil || cfg.Info.ProductVersion == "" {
		return "不明"
	}
	return cfg.Info.ProductVersion
}
