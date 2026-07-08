package net.aihelp.ui.helper;

import android.content.Intent;
import net.aihelp.common.Const;
import org.hcg.IF.IF;

/* JADX INFO: loaded from: classes6.dex */
public class AttachmentDataProvider {
    public static final int PICK_ATTACHMENT_REQUEST_ID = 1;
    public static final int PICK_ATTACHMENT_WITHOUT_PERMISSIONS_REQUEST_ID = 2;

    public static Intent getIntentForMedia(boolean z) {
        Intent intent;
        if (!z) {
            intent = new Intent("android.intent.action.OPEN_DOCUMENT");
        } else {
            intent = new Intent("android.intent.action.GET_CONTENT");
        }
        if (Const.TOGGLE_UPLOAD_VIDEO) {
            intent.setType("image/* video/*");
            intent.putExtra("android.intent.extra.MIME_TYPES", new String[]{IF.IMAGE_UNSPECIFIED, "video/*"});
        } else {
            intent.setType(IF.IMAGE_UNSPECIFIED);
            intent.putExtra("android.intent.extra.MIME_TYPES", new String[]{IF.IMAGE_UNSPECIFIED});
        }
        intent.putExtra("android.intent.extra.LOCAL_ONLY", true);
        intent.addFlags(1);
        intent.addFlags(2);
        intent.addFlags(64);
        return intent;
    }
}
