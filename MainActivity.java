package com.ahmad.tasbih;

import android.os.Bundle;
import android.speech.tts.TextToSpeech;
import android.speech.tts.UtteranceProgressListener;
import android.view.KeyEvent;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;
import com.getcapacitor.BridgeActivity;
import java.util.Locale;

public class MainActivity extends BridgeActivity {
    private TextToSpeech tts;
    private boolean ttsReady = false;

    public class TtsBridge {
        @JavascriptInterface
        public boolean ready() { return ttsReady; }

        @JavascriptInterface
        public boolean hasLang(String lang) {
            if (!ttsReady) return false;
            return tts.isLanguageAvailable(new Locale(lang)) >= TextToSpeech.LANG_AVAILABLE;
        }

        @JavascriptInterface
        public boolean speak(String text, String lang, float rate, float vol, String id) {
            if (!ttsReady) return false;
            int r = tts.setLanguage(new Locale(lang));
            if (r < TextToSpeech.LANG_AVAILABLE) return false;
            tts.setSpeechRate(rate);
            Bundle p = new Bundle();
            p.putFloat(TextToSpeech.Engine.KEY_PARAM_VOLUME, vol);
            return tts.speak(text, TextToSpeech.QUEUE_FLUSH, p, id) == TextToSpeech.SUCCESS;
        }

        @JavascriptInterface
        public void stop() { if (ttsReady) tts.stop(); }
    }

    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        tts = new TextToSpeech(getApplicationContext(), status -> {
            ttsReady = (status == TextToSpeech.SUCCESS);
            if (ttsReady) {
                tts.setOnUtteranceProgressListener(new UtteranceProgressListener() {
                    @Override public void onStart(String id) {}
                    @Override public void onDone(String id) { done(id); }
                    @Override public void onError(String id) { done(id); }
                });
            }
        });
        WebView wv = getBridge().getWebView();
        if (wv != null) wv.addJavascriptInterface(new TtsBridge(), "AndroidTTS");
    }

    private void done(final String id) {
        runOnUiThread(() -> {
            WebView wv = getBridge().getWebView();
            if (wv != null) wv.evaluateJavascript("window.__ttsDone&&window.__ttsDone('" + id + "')", null);
        });
    }

    private boolean isVol(int k) {
        return k == KeyEvent.KEYCODE_VOLUME_UP || k == KeyEvent.KEYCODE_VOLUME_DOWN;
    }

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        if (isVol(keyCode)) {
            if (event.getRepeatCount() == 0 && getBridge() != null && getBridge().getWebView() != null) {
                getBridge().getWebView().evaluateJavascript(
                    "window.dispatchEvent(new KeyboardEvent('keydown',{key:'AudioVolumeUp'}))", null);
            }
            return true;
        }
        return super.onKeyDown(keyCode, event);
    }

    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        if (isVol(keyCode)) return true;
        return super.onKeyUp(keyCode, event);
    }

    @Override
    public void onDestroy() {
        if (tts != null) { tts.stop(); tts.shutdown(); }
        super.onDestroy();
    }
}
