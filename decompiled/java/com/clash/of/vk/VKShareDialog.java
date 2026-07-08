package com.clash.of.vk;

import android.app.Activity;
import android.app.Dialog;
import android.app.DialogFragment;
import android.content.Context;
import android.content.DialogInterface;
import android.graphics.Bitmap;
import android.graphics.Point;
import android.net.Uri;
import android.os.Bundle;
import android.os.Parcel;
import android.os.Parcelable;
import android.util.Log;
import android.view.Display;
import android.view.View;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;
import androidx.core.content.FileProvider;
import com.clash.of.vk.photo.VKUploadImage;
import com.vk.api.sdk.VK;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import org.hcg.IF.IF;
import org.hcg.IF.R;

/* JADX INFO: loaded from: classes.dex */
public class VKShareDialog extends DialogFragment {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private static final String SHARE_IMAGES_KEY = "ShareImages";
    private static final String SHARE_LINK_KEY = "ShareLink";
    private static final int SHARE_PHOTO_MARGIN_LEFT = 10;
    private static final String SHARE_TEXT_KEY = "ShareText";
    private VKUploadImage[] mAttachmentImages;
    private UploadingLink mAttachmentLink;
    private CharSequence mAttachmentText;
    private VKShareDialogListener mListener;
    private LinearLayout mPhotoLayout;
    private HorizontalScrollView mPhotoScroll;
    private Button mSendButton;
    private ProgressBar mSendProgress;
    private EditText mShareTextField;
    View.OnClickListener sendButtonPress = new View.OnClickListener() { // from class: com.clash.of.vk.VKShareDialog.1
        @Override // android.view.View.OnClickListener
        public void onClick(View view) {
            VKShareDialog.this.setIsLoading(true);
            VKShareDialog vKShareDialog = VKShareDialog.this;
            List<? extends Uri> urisFromAttachmentImages = vKShareDialog.getUrisFromAttachmentImages(vKShareDialog.mAttachmentImages);
            if (urisFromAttachmentImages == null || !VK.isLoggedIn()) {
                if (VKShareDialog.this.mListener != null) {
                    VKShareDialog.this.mListener.onVkShareCancel();
                }
                StringBuilder sb = new StringBuilder("share failed for: 有照片吗：=");
                sb.append(urisFromAttachmentImages == null ? "没有" : "有");
                sb.append("///vk是否登陆:");
                sb.append(VK.isLoggedIn() ? "登陆" : "没有登陆");
                Log.e("VkShare", sb.toString());
                VKShareDialog.this.dismiss();
                return;
            }
            VkUtils.INSTANCE.sharePost(urisFromAttachmentImages, VKShareDialog.this.mShareTextField.getText().toString(), new VkSharePostListener() { // from class: com.clash.of.vk.VKShareDialog.1.1
                @Override // com.clash.of.vk.VkSharePostListener
                public void onSuccess(int i) {
                    VKShareDialog.this.setIsLoading(false);
                    if (VKShareDialog.this.mListener != null) {
                        VKShareDialog.this.mListener.onVkShareComplete(i);
                    }
                    VKShareDialog.this.dismiss();
                }

                @Override // com.clash.of.vk.VkSharePostListener
                public void fail(String str) {
                    VKShareDialog.this.setIsLoading(false);
                }
            });
        }
    };

    public interface VKShareDialogListener {
        void onVkShareCancel();

        void onVkShareComplete(int i);
    }

    public VKShareDialog setAttachmentImages(VKUploadImage[] vKUploadImageArr) {
        this.mAttachmentImages = vKUploadImageArr;
        return this;
    }

    public VKShareDialog setText(CharSequence charSequence) {
        this.mAttachmentText = charSequence;
        return this;
    }

    public VKShareDialog setAttachmentLink(String str, String str2) {
        this.mAttachmentLink = new UploadingLink(str, str2);
        return this;
    }

    public VKShareDialog setShareDialogListener(VKShareDialogListener vKShareDialogListener) {
        this.mListener = vKShareDialogListener;
        return this;
    }

    @Override // android.app.DialogFragment
    public Dialog onCreateDialog(Bundle bundle) {
        Activity activity = getActivity();
        View viewInflate = View.inflate(activity, R.layout.vk_share_dialog, null);
        this.mSendButton = (Button) viewInflate.findViewById(R.id.sendButton);
        this.mSendProgress = (ProgressBar) viewInflate.findViewById(R.id.sendProgress);
        this.mPhotoLayout = (LinearLayout) viewInflate.findViewById(R.id.imagesContainer);
        this.mShareTextField = (EditText) viewInflate.findViewById(R.id.shareText);
        this.mPhotoScroll = (HorizontalScrollView) viewInflate.findViewById(R.id.imagesScrollView);
        LinearLayout linearLayout = (LinearLayout) viewInflate.findViewById(R.id.attachmentLinkLayout);
        this.mSendButton.setOnClickListener(this.sendButtonPress);
        if (bundle != null) {
            this.mShareTextField.setText(bundle.getString(SHARE_TEXT_KEY));
            this.mAttachmentLink = (UploadingLink) bundle.getParcelable(SHARE_LINK_KEY);
            this.mAttachmentImages = (VKUploadImage[]) bundle.getParcelableArray(SHARE_IMAGES_KEY);
        } else {
            CharSequence charSequence = this.mAttachmentText;
            if (charSequence != null) {
                this.mShareTextField.setText(charSequence);
            }
        }
        this.mPhotoLayout.removeAllViews();
        VKUploadImage[] vKUploadImageArr = this.mAttachmentImages;
        if (vKUploadImageArr != null) {
            for (VKUploadImage vKUploadImage : vKUploadImageArr) {
                addBitmapToPreview(vKUploadImage.mImageData);
            }
            this.mPhotoLayout.setVisibility(0);
        }
        if (this.mAttachmentLink != null) {
            TextView textView = (TextView) linearLayout.findViewById(R.id.linkTitle);
            textView.setText(this.mAttachmentLink.linkTitle);
            linearLayout.setVisibility(0);
        } else {
            linearLayout.setVisibility(8);
        }
        Dialog dialog = new Dialog(activity);
        dialog.requestWindowFeature(1);
        dialog.setContentView(viewInflate);
        dialog.setCancelable(true);
        return dialog;
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStart() {
        super.onStart();
        Display defaultDisplay = ((WindowManager) getActivity().getSystemService("window")).getDefaultDisplay();
        Point point = new Point();
        defaultDisplay.getSize(point);
        int dimensionPixelSize = point.x - (getResources().getDimensionPixelSize(R.dimen.vk_share_dialog_view_padding) * 2);
        WindowManager.LayoutParams layoutParams = new WindowManager.LayoutParams();
        layoutParams.copyFrom(getDialog().getWindow().getAttributes());
        layoutParams.height = -2;
        layoutParams.width = dimensionPixelSize;
        getDialog().getWindow().setAttributes(layoutParams);
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putString(SHARE_TEXT_KEY, this.mShareTextField.getText().toString());
        UploadingLink uploadingLink = this.mAttachmentLink;
        if (uploadingLink != null) {
            bundle.putParcelable(SHARE_LINK_KEY, uploadingLink);
        }
        VKUploadImage[] vKUploadImageArr = this.mAttachmentImages;
        if (vKUploadImageArr != null) {
            bundle.putParcelableArray(SHARE_IMAGES_KEY, vKUploadImageArr);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setIsLoading(boolean z) {
        if (z) {
            this.mSendButton.setVisibility(8);
            this.mSendProgress.setVisibility(0);
            this.mShareTextField.setEnabled(false);
            this.mPhotoLayout.setEnabled(false);
            return;
        }
        this.mSendButton.setVisibility(0);
        this.mSendProgress.setVisibility(8);
        this.mShareTextField.setEnabled(true);
        this.mPhotoLayout.setEnabled(true);
    }

    private void addBitmapToPreview(Bitmap bitmap) {
        if (getActivity() == null || bitmap == null) {
            return;
        }
        ImageView imageView = new ImageView(getActivity());
        imageView.setImageBitmap(bitmap);
        imageView.setAdjustViewBounds(true);
        LinearLayout.LayoutParams layoutParams = new LinearLayout.LayoutParams(-2, -2);
        layoutParams.setMargins(this.mPhotoLayout.getChildCount() > 0 ? 10 : 0, 0, 0, 0);
        this.mPhotoLayout.addView(imageView, layoutParams);
        this.mPhotoLayout.invalidate();
        this.mPhotoScroll.invalidate();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public List<Uri> getUrisFromAttachmentImages(VKUploadImage[] vKUploadImageArr) {
        if (vKUploadImageArr == null || vKUploadImageArr.length == 0) {
            return null;
        }
        ArrayList arrayList = new ArrayList();
        for (VKUploadImage vKUploadImage : vKUploadImageArr) {
            arrayList.add(saveImage(IF.getContext(), vKUploadImage.mImageData));
        }
        return arrayList;
    }

    public static Uri saveImage(Context context, Bitmap bitmap) {
        File file = new File(context.getFilesDir(), "images");
        try {
            file.mkdirs();
            File file2 = new File(file, "shared_image.png");
            FileOutputStream fileOutputStream = new FileOutputStream(file2);
            bitmap.compress(Bitmap.CompressFormat.PNG, 90, fileOutputStream);
            fileOutputStream.flush();
            fileOutputStream.close();
            return FileProvider.getUriForFile(context, "com.hcg.cok.gp.fileprovider", file2);
        } catch (IOException e) {
            Log.d("Screenshort", "IOException while trying to write file for sharing: " + e.getMessage());
            return null;
        }
    }

    @Override // android.app.DialogFragment, android.content.DialogInterface.OnCancelListener
    public void onCancel(DialogInterface dialogInterface) {
        super.onCancel(dialogInterface);
        VKShareDialogListener vKShareDialogListener = this.mListener;
        if (vKShareDialogListener != null) {
            vKShareDialogListener.onVkShareCancel();
        }
    }

    private static class UploadingLink implements Parcelable {
        public static final Parcelable.Creator<UploadingLink> CREATOR = new Parcelable.Creator<UploadingLink>() { // from class: com.clash.of.vk.VKShareDialog.UploadingLink.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // android.os.Parcelable.Creator
            public UploadingLink createFromParcel(Parcel parcel) {
                return new UploadingLink(parcel);
            }

            /* JADX WARN: Can't rename method to resolve collision */
            @Override // android.os.Parcelable.Creator
            public UploadingLink[] newArray(int i) {
                return new UploadingLink[i];
            }
        };
        public String linkTitle;
        public String linkUrl;

        @Override // android.os.Parcelable
        public int describeContents() {
            return 0;
        }

        public UploadingLink(String str, String str2) {
            this.linkTitle = str;
            this.linkUrl = str2;
        }

        @Override // android.os.Parcelable
        public void writeToParcel(Parcel parcel, int i) {
            parcel.writeString(this.linkTitle);
            parcel.writeString(this.linkUrl);
        }

        private UploadingLink(Parcel parcel) {
            this.linkTitle = parcel.readString();
            this.linkUrl = parcel.readString();
        }
    }
}
