// このアプリについて：バージョンと、使用しているソフトウェアのライセンス表示
import {useEffect, useState} from 'react';
import {About} from '../../wailsjs/go/main/App';
import {main} from '../../wailsjs/go/models';

type Props = {
    onClose: () => void;
};

export function AboutDialog({onClose}: Props) {
    const [info, setInfo] = useState<main.AboutInfo | null>(null);

    useEffect(() => {
        About().then(setInfo).catch(() => setInfo(null));
    }, []);

    return (
        <div className="overlay">
            <div className="dialog wide" role="dialog" aria-labelledby="about-title">
                <h2 id="about-title">このアプリについて</h2>
                <p>
                    サーバーカルテ <span className="mono">v{info?.version ?? '…'}</span><br/>
                    <span className="muted small">初学者向けのサーバー診断アプリ。診断は読み取りのみで、サーバーの設定は変更しません。</span>
                </p>
                <p className="label">使用しているソフトウェアとライセンス</p>
                <pre className="notices" tabIndex={0}>{info ? info.notices : '読み込み中…'}</pre>
                <div className="dialog-buttons">
                    <button type="button" className="primary" onClick={onClose}>閉じる</button>
                </div>
            </div>
        </div>
    );
}
