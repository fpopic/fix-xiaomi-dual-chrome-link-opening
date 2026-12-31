package com.fpopic.linkfix;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.widget.Toast;

/** Receives web links and hands them to the main Chrome. No permissions, stores nothing. */
public class Forward extends Activity {
    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        Uri u = getIntent().getData();
        String s = u == null ? null : u.getScheme();
        if (s != null && (s.equalsIgnoreCase("http") || s.equalsIgnoreCase("https"))) {
            Intent i = new Intent(Intent.ACTION_VIEW, u);
            i.addCategory(Intent.CATEGORY_BROWSABLE);
            i.setPackage("com.android.chrome");
            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            try {
                startActivity(i);
            } catch (Exception e) {
                Toast.makeText(this, "Could not open Chrome", Toast.LENGTH_LONG).show();
            }
        } else {
            Toast.makeText(this, "Links open in Chrome while this app is your default browser", Toast.LENGTH_LONG).show();
        }
        finish();
    }
}
