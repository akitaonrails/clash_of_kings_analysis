package com.elex.chatservice.view.allianceshare;

import android.content.Context;
import android.graphics.BitmapFactory;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.ProgressBar;
import androidx.fragment.app.Fragment;
import com.alibaba.fastjson.asm.Opcodes;
import com.elex.chatservice.R;
import com.elex.chatservice.photoview.PhotoViewAttacher;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.view.allianceshare.model.AllianceShareImageData;

/* JADX INFO: loaded from: classes3.dex */
public class ImageDetailFragment extends Fragment {
    private static boolean isFromServer = true;
    private PhotoViewAttacher mAttacher;
    private AllianceShareImageData mImageData;
    private ImageView mImageView;
    private String mLocalPath;
    private ImageView mThumbImageView;
    private ProgressBar progressBar;
    private int thumbImageWidth = Opcodes.RETURN;

    public static ImageDetailFragment newInstance(AllianceShareImageData allianceShareImageData, int i) {
        ImageDetailFragment imageDetailFragment = new ImageDetailFragment();
        Bundle bundle = new Bundle();
        bundle.putSerializable("imagedata", allianceShareImageData);
        bundle.putInt("thumbImageWidth", i);
        imageDetailFragment.setArguments(bundle);
        isFromServer = true;
        return imageDetailFragment;
    }

    public static ImageDetailFragment newInstance(String str) {
        ImageDetailFragment imageDetailFragment = new ImageDetailFragment();
        Bundle bundle = new Bundle();
        bundle.putString("localPath", str);
        imageDetailFragment.setArguments(bundle);
        isFromServer = false;
        return imageDetailFragment;
    }

    @Override // androidx.fragment.app.Fragment
    public void onCreate(Bundle bundle) {
        System.out.println("ImageDetailFraget onCreate");
        super.onCreate(bundle);
        if (isFromServer) {
            this.mImageData = getArguments() != null ? (AllianceShareImageData) getArguments().getSerializable("imagedata") : null;
            this.thumbImageWidth = getArguments() != null ? getArguments().getInt("thumbImageWidth") : Opcodes.RETURN;
        } else {
            this.mLocalPath = getArguments() != null ? getArguments().getString("localPath") : "";
        }
    }

    @Override // androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        int height;
        int width;
        System.out.println("ImageDetailFraget onCreateView");
        View viewInflate = layoutInflater.inflate(R.layout.image_detail_fragment, viewGroup, false);
        this.mImageView = (ImageView) viewInflate.findViewById(R.id.image);
        ImageView imageView = (ImageView) viewInflate.findViewById(R.id.thumb_image);
        this.mThumbImageView = imageView;
        imageView.setVisibility(4);
        FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) this.mThumbImageView.getLayoutParams();
        layoutParams.width = this.thumbImageWidth;
        layoutParams.height = this.thumbImageWidth;
        this.mThumbImageView.setLayoutParams(layoutParams);
        if (isFromServer) {
            width = this.mImageData.getWidth();
            height = this.mImageData.getHeight();
        } else {
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inJustDecodeBounds = true;
            BitmapFactory.decodeFile(this.mLocalPath, options);
            int i = options.outWidth;
            height = options.outHeight;
            width = i;
        }
        PhotoViewAttacher photoViewAttacher = new PhotoViewAttacher(this.mImageView, width, height);
        this.mAttacher = photoViewAttacher;
        photoViewAttacher.setOnPhotoTapListener(new PhotoViewAttacher.OnPhotoTapListener() { // from class: com.elex.chatservice.view.allianceshare.ImageDetailFragment.1
            @Override // com.elex.chatservice.photoview.PhotoViewAttacher.OnPhotoTapListener
            public void onPhotoTap(View view, float f, float f2) {
                ImageDetailFragment.this.getActivity().finish();
            }
        });
        ProgressBar progressBar = (ProgressBar) viewInflate.findViewById(R.id.loading);
        this.progressBar = progressBar;
        progressBar.setVisibility(4);
        ((ImagePagerActivity) getActivity()).detailFragment = this;
        return viewInflate;
    }

    @Override // androidx.fragment.app.Fragment
    public void onActivityCreated(Bundle bundle) {
        super.onActivityCreated(bundle);
        if (isFromServer) {
            if (ImageUtil.isFileExist(this.mImageData.getLocalPath())) {
                this.mThumbImageView.setVisibility(4);
                ImageUtil.loadAllianeShareImage((Context) getActivity(), this.mImageView, this.mImageData.getLocalPath(), false);
                return;
            } else {
                this.mThumbImageView.setVisibility(0);
                ImageUtil.loadAllianeShareDetailThumbImage(getActivity(), this.mThumbImageView, this.mImageView, this.progressBar, this.mImageData);
                return;
            }
        }
        this.mThumbImageView.setVisibility(4);
        ImageUtil.loadAllianeShareImage((Context) getActivity(), this.mImageView, this.mLocalPath, false);
    }

    @Override // androidx.fragment.app.Fragment
    public void onDestroy() {
        System.out.println("ImageDetailFraget onDestroy");
        this.mLocalPath = null;
        this.mImageData = null;
        super.onDestroy();
    }

    @Override // androidx.fragment.app.Fragment
    public void onPause() {
        System.out.println("ImageDetailFraget onPause");
        super.onPause();
    }

    public void hideProgress() {
        if (getActivity() != null) {
            getActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.allianceshare.ImageDetailFragment.2
                @Override // java.lang.Runnable
                public void run() {
                    if (ImageDetailFragment.this.progressBar != null) {
                        ImageDetailFragment.this.progressBar.setVisibility(4);
                    }
                    if (ImageDetailFragment.this.mThumbImageView != null) {
                        ImageDetailFragment.this.mThumbImageView.setVisibility(4);
                    }
                }
            });
        }
    }

    public void onOpenDetailImageSuccessd() {
        if (getActivity() != null) {
            getActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.allianceshare.ImageDetailFragment.3
                @Override // java.lang.Runnable
                public void run() {
                    if (ImageDetailFragment.this.progressBar != null) {
                        ImageDetailFragment.this.progressBar.setVisibility(4);
                    }
                    if (ImageDetailFragment.this.mThumbImageView != null) {
                        ImageDetailFragment.this.mThumbImageView.setVisibility(4);
                    }
                }
            });
        }
    }

    public void updateAttacher() {
        PhotoViewAttacher photoViewAttacher = this.mAttacher;
        if (photoViewAttacher != null) {
            photoViewAttacher.update();
        }
    }

    public void loadDetailServerImage() {
        System.out.println("ImageDetailFragment loadDetailServerImage");
        ProgressBar progressBar = this.progressBar;
        if (progressBar != null) {
            progressBar.setVisibility(0);
        }
    }
}
