package net.aihelp.ui.helper;

import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import java.lang.ref.WeakReference;
import net.aihelp.common.Const;
import net.aihelp.config.AIHelpContext;
import net.aihelp.ui.cs.ConversationFragment;
import net.aihelp.utils.FileUtil;

/* JADX INFO: loaded from: classes6.dex */
public class AttachmentPicker {
    public static final int ATTACHMENT_FILE_NOT_FOUND = -1;
    public static final int ATTACHMENT_FILE_SIZE_LIMIT_EXCEEDED = -3;
    public static final int INVALID_URI = -5;
    private static final long MAX_ATTACHMENT_FILE_SIZE_LIMIT = 26214400;
    public static final int NO_APPS_TO_OPEN_ATTACHMENTS_INTENT = -4;
    public static final int UNSUPPORTED_ATTACHMENT_TYPE = -2;
    private WeakReference<ConversationFragment> attachmentPickerListenerRef;
    private Bundle extraData;
    private int pickType;

    public interface AttachmentPickerListener {
        void onPickFailure(int i, Long l);

        void onPickSuccess(AttachmentPickerFile attachmentPickerFile, Bundle bundle);
    }

    public AttachmentPicker setPickerHost(ConversationFragment conversationFragment) {
        this.attachmentPickerListenerRef = new WeakReference<>(conversationFragment);
        return this;
    }

    public void launchImagePicker(boolean z) {
        startActivityForResult(AttachmentDataProvider.getIntentForMedia(z), z ? 1 : 2);
    }

    public void onAttachmentPickRequestResult(int i, Intent intent) {
        Uri data = intent.getData();
        if (i == 1) {
            processUriForAttachment(data);
        } else {
            if (i != 2) {
                return;
            }
            Context context = AIHelpContext.getInstance().getContext();
            context.grantUriPermission(context.getPackageName(), data, 1);
            processUriForAttachment(data);
        }
    }

    private void processUriForAttachment(Uri uri) {
        if (uri != null) {
            if (FileUtil.doesFileFromUriExistAndCanRead(uri, AIHelpContext.getInstance().getContext())) {
                AttachmentPickerFile attachmentPickerFileCreatePickFileFromUri = AttachmentHelper.createPickFileFromUri(uri);
                Long l = attachmentPickerFileCreatePickFileFromUri.originalFileSize;
                long jMax = Math.max(Const.LIMIT_UPLOADING_VIDEO, MAX_ATTACHMENT_FILE_SIZE_LIMIT);
                if ((attachmentPickerFileCreatePickFileFromUri.attachmentType == 2 && l != null && l.longValue() > jMax) || (attachmentPickerFileCreatePickFileFromUri.attachmentType == 1 && l != null && l.longValue() > jMax)) {
                    sendPickFailure(-3, Long.valueOf(jMax));
                    return;
                } else {
                    sendPickSuccess(attachmentPickerFileCreatePickFileFromUri, this.extraData);
                    return;
                }
            }
            sendPickFailure(-1, null);
            return;
        }
        sendPickFailure(-5, null);
    }

    private void sendPickSuccess(AttachmentPickerFile attachmentPickerFile, Bundle bundle) {
        ConversationFragment conversationFragment = this.attachmentPickerListenerRef.get();
        if (conversationFragment != null) {
            conversationFragment.onPickSuccess(attachmentPickerFile, bundle);
        }
    }

    private void sendPickFailure(int i, Long l) {
        ConversationFragment conversationFragment = this.attachmentPickerListenerRef.get();
        if (conversationFragment != null) {
            conversationFragment.onPickFailure(i, l);
        }
    }

    private void startActivityForResult(Intent intent, int i) {
        try {
            ConversationFragment conversationFragment = this.attachmentPickerListenerRef.get();
            if (conversationFragment == null || conversationFragment.getActivity() == null) {
                return;
            }
            conversationFragment.startActivityForResult(intent, i);
        } catch (ActivityNotFoundException unused) {
            sendPickFailure(-4, null);
        }
    }

    private static final class LazyHolder {
        static final AttachmentPicker INSTANCE = new AttachmentPicker();

        private LazyHolder() {
        }
    }

    public static AttachmentPicker getInstance() {
        return LazyHolder.INSTANCE;
    }
}
