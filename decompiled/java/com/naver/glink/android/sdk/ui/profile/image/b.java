package com.naver.glink.android.sdk.ui.profile.image;

import android.app.Dialog;
import android.app.DialogFragment;
import android.content.DialogInterface;
import android.graphics.Bitmap;
import android.os.AsyncTask;
import android.os.Bundle;
import android.os.Environment;
import android.os.Handler;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.view.WindowManager;
import android.widget.Toast;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.j;
import com.naver.glink.android.sdk.ui.profile.image.ImageEditView;
import java.io.File;

/* JADX INFO: compiled from: ImageEditDialogFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class b extends DialogFragment {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private ImageEditView f442a;
    private String b;
    private int c;
    private int d;
    private View e;
    private View f;
    private View g;
    private View h;
    private View i;
    private View j;
    private View k;
    private View l;
    private ImageEditView.ImageType m;
    private a n;

    /* JADX INFO: compiled from: ImageEditDialogFragment.java */
    public interface a {
        void a();

        void a(String str);
    }

    public static b a(String str, a aVar) {
        Bundle bundle = new Bundle();
        b bVar = new b();
        bVar.setArguments(bundle);
        bVar.b = str;
        bVar.n = aVar;
        return bVar;
    }

    @Override // android.app.DialogFragment
    public Dialog onCreateDialog(Bundle bundle) {
        Dialog dialogOnCreateDialog = super.onCreateDialog(bundle);
        dialogOnCreateDialog.getWindow().requestFeature(1);
        dialogOnCreateDialog.getWindow().addFlags(16777216);
        if (this.b != null) {
            return dialogOnCreateDialog;
        }
        dismissAllowingStateLoss();
        return null;
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStart() {
        super.onStart();
        if (getDialog() == null) {
            return;
        }
        WindowManager.LayoutParams attributes = getDialog().getWindow().getAttributes();
        attributes.width = -1;
        attributes.height = -1;
        getDialog().getWindow().setAttributes(attributes);
        getDialog().getWindow().addFlags(1024);
        getDialog().getWindow().setBackgroundDrawableResource(R.color.viewer_bg);
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_image_edit, viewGroup, false);
    }

    @Override // android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        ImageEditView.ImageType imageTypeFindImageType = ImageEditView.ImageType.findImageType(ImageEditView.b);
        this.m = imageTypeFindImageType;
        this.c = imageTypeFindImageType.getAspectX();
        this.d = this.m.getAspectY();
        this.e = view.findViewById(R.id.layoutBg);
        this.f = view.findViewById(R.id.layoutImageEdit);
        ImageEditView imageEditView = (ImageEditView) view.findViewById(R.id.imgDrawingPicture);
        this.f442a = imageEditView;
        imageEditView.setType(this.m);
        this.e.setVisibility(4);
        this.g = view.findViewById(R.id.tvSetCrop);
        this.h = view.findViewById(R.id.tvDoCrop);
        this.i = view.findViewById(R.id.tvCancelCrop);
        this.j = view.findViewById(R.id.tvSave);
        this.k = view.findViewById(R.id.tvClose);
        this.l = view.findViewById(R.id.tvRotate);
        final View viewFindViewById = view.findViewById(R.id.layoutBottomCropMenu);
        final View viewFindViewById2 = view.findViewById(R.id.layoutBottomMenu);
        final View viewFindViewById3 = view.findViewById(R.id.layoutTopMenu);
        this.g.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.image.b.1
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view2) {
                if (b.this.f442a.f()) {
                    b.this.f442a.setEditMode(3001);
                    viewFindViewById.setVisibility(0);
                    viewFindViewById2.setVisibility(8);
                    viewFindViewById3.setVisibility(4);
                    return;
                }
                Toast.makeText(b.this.getActivity(), b.this.getString(R.string.photo_upload_error), 0).show();
            }
        });
        this.h.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.image.b.2
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view2) {
                b.this.f442a.b();
                viewFindViewById.setVisibility(8);
                viewFindViewById2.setVisibility(0);
                viewFindViewById3.setVisibility(0);
                b.this.j.setVisibility(0);
                b.this.f442a.setEditMode(2000);
            }
        });
        this.i.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.image.b.3
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view2) {
                if (!b.this.f442a.d()) {
                    b.this.dismiss();
                    return;
                }
                viewFindViewById.setVisibility(8);
                viewFindViewById2.setVisibility(0);
                viewFindViewById3.setVisibility(0);
                b.this.f442a.setEditMode(2000);
            }
        });
        this.j.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.image.b.4
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view2) {
                if (b.this.f442a.d()) {
                    b.this.c();
                } else {
                    b.this.a();
                }
            }
        });
        this.k.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.image.b.5
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view2) {
                b.this.dismiss();
            }
        });
        this.l.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.image.b.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                b.this.f442a.a();
            }
        });
        if (bundle == null) {
            this.f442a.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.naver.glink.android.sdk.ui.profile.image.b.7
                @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
                public void onGlobalLayout() {
                    b.this.f442a.getViewTreeObserver().removeGlobalOnLayoutListener(this);
                    b.this.f442a.setCropRectAspects(b.this.c, b.this.d);
                    b bVar = b.this;
                    bVar.a(bVar.b);
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(String str) {
        Bitmap bitmapA = com.naver.glink.android.sdk.ui.profile.image.a.a(getActivity(), str);
        if (bitmapA == null) {
            Toast.makeText(getActivity(), getString(R.string.photo_upload_error), 0).show();
            dismiss();
        } else {
            a(bitmapA);
            this.f442a.e();
            this.f.invalidate();
            new Handler().postDelayed(new Runnable() { // from class: com.naver.glink.android.sdk.ui.profile.image.b.8
                @Override // java.lang.Runnable
                public void run() {
                    b.this.e.setVisibility(0);
                    b.this.g.performClick();
                }
            }, 500L);
        }
    }

    private void a(Bitmap bitmap) {
        this.f442a.setBitmap(bitmap);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void c() {
        new AsyncTaskC0095b().execute(new Void[0]);
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.profile.image.b$b, reason: collision with other inner class name */
    /* JADX INFO: compiled from: ImageEditDialogFragment.java */
    class AsyncTaskC0095b extends AsyncTask<Void, Integer, String> {
        private Bitmap b;

        AsyncTaskC0095b() {
        }

        @Override // android.os.AsyncTask
        protected void onPreExecute() {
            super.onPreExecute();
            this.b = b.this.f442a.getMergedBitmap();
        }

        /* JADX INFO: Access modifiers changed from: protected */
        @Override // android.os.AsyncTask
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public String doInBackground(Void... voidArr) throws Throwable {
            if (this.b == null) {
                return null;
            }
            File file = new File(Environment.getExternalStorageDirectory().getAbsolutePath() + File.separator + com.naver.glink.android.sdk.ui.profile.image.a.b);
            if (!file.exists()) {
                file.mkdirs();
            }
            String str = b.this.b;
            com.naver.glink.android.sdk.ui.profile.image.a.a(str, this.b);
            return str;
        }

        /* JADX INFO: Access modifiers changed from: protected */
        @Override // android.os.AsyncTask
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public void onPostExecute(String str) {
            super.onPostExecute(str);
            if (b.this.n != null) {
                b.this.n.a(str);
            }
            b.this.dismiss();
        }
    }

    public void a() {
        dismiss();
        a aVar = this.n;
        if (aVar != null) {
            aVar.a();
        }
    }

    public void b() {
        dismiss();
        a aVar = this.n;
        if (aVar != null) {
            aVar.a();
        }
    }

    @Override // android.app.DialogFragment, android.content.DialogInterface.OnDismissListener
    public void onDismiss(DialogInterface dialogInterface) {
        super.onDismiss(dialogInterface);
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onDestroyView() {
        super.onDestroyView();
        this.f442a.g();
    }
}
