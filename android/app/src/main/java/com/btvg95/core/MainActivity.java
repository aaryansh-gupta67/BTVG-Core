package com.btvg95.core;

import android.app.Activity;
import android.os.Bundle;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.graphics.Color;

public final class MainActivity extends Activity {
    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        WebView view = new WebView(this);
        view.setBackgroundColor(Color.rgb(8, 22, 45));
        view.setWebViewClient(new WebViewClient());
        view.getSettings().setJavaScriptEnabled(true);
        view.getSettings().setDomStorageEnabled(true);
        setContentView(view);
        view.loadUrl("file:///android_asset/index.html");
    }
}
