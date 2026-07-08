package com.elex.timeline.view;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.app.ProgressDialog;
import android.content.ContentUris;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.database.Cursor;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.net.Uri;
import android.os.Bundle;
import android.provider.DocumentsContract;
import android.provider.MediaStore;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import android.widget.TextView;
import android.widget.Toast;
import androidx.activity.result.ActivityResult;
import androidx.activity.result.ActivityResultCallback;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.core.internal.view.SupportMenu;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferListener;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferState;
import com.bigkoo.pickerview.builder.OptionsPickerBuilder;
import com.bigkoo.pickerview.builder.TimePickerBuilder;
import com.bigkoo.pickerview.listener.CustomListener;
import com.bigkoo.pickerview.listener.OnOptionsSelectListener;
import com.bigkoo.pickerview.listener.OnTimeSelectChangeListener;
import com.bigkoo.pickerview.listener.OnTimeSelectListener;
import com.bigkoo.pickerview.utils.LunarCalendar;
import com.bigkoo.pickerview.view.OptionsPickerView;
import com.bigkoo.pickerview.view.TimePickerView;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.timeline.R;
import com.elex.timeline.manager.AwsManager;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.manager.HttpController;
import com.elex.timeline.manager.ImagerManager;
import com.elex.timeline.manager.TimelineCallback;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.CardBean;
import com.elex.timeline.model.UpdatePersonInfo;
import com.elex.timeline.model.User;
import com.elex.timeline.utils.CommonUtils;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.facebook.internal.security.CertificateUtil;
import com.hcg.cok.StorageAdapter;
import com.naver.glink.android.sdk.api.request.LikeRequests;
import com.soundcloud.android.crop.Crop;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;

/* JADX INFO: loaded from: classes3.dex */
public class PersonCenterEditActivity extends BaseActivity {
    private String backfilename;
    long backgroundver;
    private ImageView backgroung_img;
    private Long birthday;
    private String city;
    private String filename;
    private ImageView head;
    private String headfilename;
    long headver;
    private Uri imageUri;
    private String interest;
    private String motto;
    protected MyTitleBar myTitleBar;
    private String nation;
    private String nikename;
    ProgressDialog pDialog;
    private ActivityResultLauncher<Intent> pickPhotoLauncher;
    public boolean pictype;
    private TimePickerView pvCustomLunar;
    private OptionsPickerView pvCustomOptions;
    private TimePickerView pvCustomTime;
    private TimePickerView pvTime;
    private ActivityResultLauncher<Intent> requestCropLauncher;
    ActivityResultCallback<ActivityResult> requestCropPhotoCallback;
    private String server;
    private Long serverId;
    private Long sex;
    private TextView tv_avatar;
    private TextView tv_birthday;
    private TextView tv_city;
    private TextView tv_like;
    private TextView tv_motto;
    private TextView tv_nation;
    private TextView tv_nikename;
    private TextView tv_server;
    private TextView tv_sex;
    private TextView tv_status;
    private User user;
    private ArrayList<CardBean> cardItem = new ArrayList<>();
    ActivityResultCallback<ActivityResult> pickPhotoCallback = new ActivityResultCallback() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda0
        @Override // androidx.activity.result.ActivityResultCallback
        public final void onActivityResult(Object obj) {
            this.f$0.m394lambda$new$0$comelextimelineviewPersonCenterEditActivity((ActivityResult) obj);
        }
    };
    ActivityResultContracts.StartActivityForResult contractsForChosePhoto = new ActivityResultContracts.StartActivityForResult();

    static /* synthetic */ void lambda$initLunarPicker$16(Date date, View view) {
    }

    public PersonCenterEditActivity() {
        ActivityResultCallback<ActivityResult> activityResultCallback = new ActivityResultCallback() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda11
            @Override // androidx.activity.result.ActivityResultCallback
            public final void onActivityResult(Object obj) {
                this.f$0.m395lambda$new$1$comelextimelineviewPersonCenterEditActivity((ActivityResult) obj);
            }
        };
        this.requestCropPhotoCallback = activityResultCallback;
        this.requestCropLauncher = registerForActivityResult(this.contractsForChosePhoto, activityResultCallback);
        this.pickPhotoLauncher = registerForActivityResult(this.contractsForChosePhoto, this.pickPhotoCallback);
    }

    /* JADX INFO: renamed from: lambda$new$0$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m394lambda$new$0$comelextimelineviewPersonCenterEditActivity(ActivityResult activityResult) {
        if (activityResult.getResultCode() == -1) {
            Intent data = activityResult.getData();
            if (data != null) {
                beginCrop(data.getData());
                return;
            }
            return;
        }
        Crop.showImagePickerError(this);
    }

    /* JADX INFO: renamed from: lambda$new$1$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m395lambda$new$1$comelextimelineviewPersonCenterEditActivity(ActivityResult activityResult) {
        handleCrop(activityResult.getResultCode(), activityResult.getData());
    }

    @Override // com.elex.timeline.view.BaseActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.edit_person_detail);
        MyTitleBar myTitleBar = (MyTitleBar) findViewById(R.id.main_title_bar);
        this.myTitleBar = myTitleBar;
        myTitleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_PROFILE_EDIT));
        this.myTitleBar.setLeftImageResource(R.drawable.back);
        this.myTitleBar.setLeftClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda2
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m396xeaecdf48(view);
            }
        });
        this.myTitleBar.setRightText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SAVE));
        this.myTitleBar.setRightClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda3
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m397xea767949(view);
            }
        });
        ((TextView) findViewById(R.id.headphoto_tv)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_HEADPHOTO));
        ((TextView) findViewById(R.id.background_tv)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_BACKGROUND));
        ((TextView) findViewById(R.id.nickname_tips)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_NICKNAME));
        ((TextView) findViewById(R.id.age_tips)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_AGE));
        ((TextView) findViewById(R.id.sex_tips)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SEX));
        ((TextView) findViewById(R.id.nation_tips)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_NATION));
        ((TextView) findViewById(R.id.city_tips)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_CITY));
        ((TextView) findViewById(R.id.sign_tips)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SIGN));
        ((TextView) findViewById(R.id.emotion_tips)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_EMOTION_STATE));
        ((TextView) findViewById(R.id.hobby_tips)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_HOBBY));
        ((TextView) findViewById(R.id.server_tips)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SERVER));
        ((TextView) findViewById(R.id.tv_avatar_box)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_HEAD_BOX));
        initdata();
    }

    /* JADX INFO: renamed from: lambda$onCreate$2$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m396xeaecdf48(View view) {
        finish();
    }

    /* JADX INFO: renamed from: lambda$onCreate$3$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m397xea767949(View view) {
        showDialg(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_UPLOAD));
        this.pictype = false;
        uploadPersonData();
    }

    private void initdata() {
        this.user = UserManager.getInstance().user;
        ((RelativeLayout) findViewById(R.id.relative_head)).setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda6
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m388xf4e28a89(view);
            }
        });
        this.head = (ImageView) findViewById(R.id.head);
        this.backgroung_img = (ImageView) findViewById(R.id.backgroung_img);
        this.tv_nikename = (TextView) findViewById(R.id.tv_nikename);
        this.tv_motto = (TextView) findViewById(R.id.tv_motto);
        this.tv_like = (TextView) findViewById(R.id.tv_like);
        this.tv_server = (TextView) findViewById(R.id.tv_server);
        this.tv_birthday = (TextView) findViewById(R.id.tv_birthday);
        this.tv_sex = (TextView) findViewById(R.id.tv_sex);
        this.tv_nation = (TextView) findViewById(R.id.tv_nation);
        this.tv_city = (TextView) findViewById(R.id.tv_city);
        this.tv_status = (TextView) findViewById(R.id.tv_status);
        this.tv_avatar = (TextView) findViewById(R.id.tv_avatar_box);
        RelativeLayout relativeLayout = (RelativeLayout) findViewById(R.id.rl_bg);
        RelativeLayout relativeLayout2 = (RelativeLayout) findViewById(R.id.rl_nikename);
        RelativeLayout relativeLayout3 = (RelativeLayout) findViewById(R.id.rl_birthday);
        RelativeLayout relativeLayout4 = (RelativeLayout) findViewById(R.id.rl_sex);
        RelativeLayout relativeLayout5 = (RelativeLayout) findViewById(R.id.rl_nation);
        RelativeLayout relativeLayout6 = (RelativeLayout) findViewById(R.id.rl_city);
        RelativeLayout relativeLayout7 = (RelativeLayout) findViewById(R.id.rl_motto);
        RelativeLayout relativeLayout8 = (RelativeLayout) findViewById(R.id.rl_intest);
        RelativeLayout relativeLayout9 = (RelativeLayout) findViewById(R.id.rl_server);
        RelativeLayout relativeLayout10 = (RelativeLayout) findViewById(R.id.rl_status);
        RelativeLayout relativeLayout11 = (RelativeLayout) findViewById(R.id.rl_avatar_box);
        initOldData();
        initTimePicker();
        initCustomTimePicker();
        initLunarPicker();
        initCustomOptionPicker();
        relativeLayout2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda9
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m389xf46c248a(view);
            }
        });
        relativeLayout4.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda10
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m390xf3f5be8b(view);
            }
        });
        relativeLayout6.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda12
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m391xf37f588c(view);
            }
        });
        relativeLayout5.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda13
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m392xf308f28d(view);
            }
        });
        relativeLayout3.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda14
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m393xf2928c8e(view);
            }
        });
        relativeLayout10.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda15
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m382x5c5fb5ae(view);
            }
        });
        relativeLayout7.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda16
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m383x5be94faf(view);
            }
        });
        relativeLayout9.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda17
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m384x5b72e9b0(view);
            }
        });
        relativeLayout8.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda18
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m385x5afc83b1(view);
            }
        });
        relativeLayout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda7
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m386x5a861db2(view);
            }
        });
        relativeLayout11.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda8
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m387x5a0fb7b3(view);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$initdata$4$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m388xf4e28a89(View view) {
        this.pictype = false;
        Crop.pickImage(this.pickPhotoLauncher);
    }

    /* JADX INFO: renamed from: lambda$initdata$5$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m389xf46c248a(View view) {
        showDialog(this.tv_nikename);
    }

    /* JADX INFO: renamed from: lambda$initdata$6$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m390xf3f5be8b(View view) {
        this.pvCustomOptions.show();
    }

    /* JADX INFO: renamed from: lambda$initdata$7$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m391xf37f588c(View view) {
        showDialog(this.tv_city);
    }

    /* JADX INFO: renamed from: lambda$initdata$8$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m392xf308f28d(View view) {
        showDialog(this.tv_nation);
    }

    /* JADX INFO: renamed from: lambda$initdata$9$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m393xf2928c8e(View view) {
        this.pvCustomTime.show();
    }

    /* JADX INFO: renamed from: lambda$initdata$10$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m382x5c5fb5ae(View view) {
        showDialog(this.tv_status);
    }

    /* JADX INFO: renamed from: lambda$initdata$11$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m383x5be94faf(View view) {
        showDialog(this.tv_motto);
    }

    /* JADX INFO: renamed from: lambda$initdata$12$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m384x5b72e9b0(View view) {
        showDialog(this.tv_server);
    }

    /* JADX INFO: renamed from: lambda$initdata$13$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m385x5afc83b1(View view) {
        showDialog(this.tv_like);
    }

    /* JADX INFO: renamed from: lambda$initdata$14$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m386x5a861db2(View view) {
        this.pictype = true;
        Crop.pickImage(this.pickPhotoLauncher);
    }

    /* JADX INFO: renamed from: lambda$initdata$15$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m387x5a0fb7b3(View view) {
        AvatarSelectActivity.showActivity(this);
    }

    private void showDialg(String str) {
        if (this.pDialog == null) {
            this.pDialog = new ProgressDialog(this);
        }
        this.pDialog.setMessage(str);
        this.pDialog.show();
    }

    private void initOldData() {
        if (this.user == null) {
            ImagerManager.getInstance().loadRound(this, "", this.head, R.drawable.default_headphoto);
        } else {
            ImagerManager.getInstance().loadRound(this, CommonUtils.getHeadPic(this.user), this.head, R.drawable.default_headphoto);
        }
        ImagerManager.getInstance().load(this, 1, this.user.getUid() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + this.user.getBackgroundPicVer() + ".jpg", this.backgroung_img);
        this.tv_nikename.setText(this.user.getNickName());
        this.tv_motto.setText(this.user.getMotto());
        this.tv_status.setText(this.user.getLifestatus());
        this.tv_like.setText(this.user.getHobby());
        this.tv_server.setText(this.user.getServerId());
        this.tv_birthday.setText(new SimpleDateFormat("yyyy-MM-dd").format(Long.valueOf(this.user.getBirthday())));
        if (this.user.getGender() == 0) {
            this.tv_sex.setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SEX_MALE));
        } else if (this.user.getGender() == 1) {
            this.tv_sex.setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SEX_FEMALE));
        }
        this.tv_nation.setText(this.user.getNation());
        this.tv_city.setText(this.user.getRegion());
    }

    private void initLunarPicker() {
        Calendar calendar = Calendar.getInstance();
        Calendar calendar2 = Calendar.getInstance();
        calendar2.set(1940, 1, 23);
        Calendar calendar3 = Calendar.getInstance();
        calendar3.set(2040, 2, 28);
        this.pvCustomLunar = new TimePickerBuilder(this, new OnTimeSelectListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda25
            @Override // com.bigkoo.pickerview.listener.OnTimeSelectListener
            public final void onTimeSelect(Date date, View view) {
                PersonCenterEditActivity.lambda$initLunarPicker$16(date, view);
            }
        }).setDate(calendar).setRangDate(calendar2, calendar3).setLayoutRes(R.layout.pickerview_custom_lunar, new AnonymousClass1()).setType(new boolean[]{true, true, true, false, false, false}).isCenterLabel(false).setDividerColor(SupportMenu.CATEGORY_MASK).build();
    }

    /* JADX INFO: renamed from: com.elex.timeline.view.PersonCenterEditActivity$1, reason: invalid class name */
    class AnonymousClass1 implements CustomListener {
        AnonymousClass1() {
        }

        @Override // com.bigkoo.pickerview.listener.CustomListener
        public void customLayout(final View view) {
            TextView textView = (TextView) view.findViewById(R.id.tv_finish);
            ImageView imageView = (ImageView) view.findViewById(R.id.iv_cancel);
            textView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity.1.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    PersonCenterEditActivity.this.pvCustomLunar.returnData();
                    PersonCenterEditActivity.this.pvCustomLunar.dismiss();
                }
            });
            imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$1$$ExternalSyntheticLambda0
                @Override // android.view.View.OnClickListener
                public final void onClick(View view2) {
                    this.f$0.m398xd4011213(view2);
                }
            });
            ((CheckBox) view.findViewById(R.id.cb_lunar)).setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$1$$ExternalSyntheticLambda1
                @Override // android.widget.CompoundButton.OnCheckedChangeListener
                public final void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                    this.f$0.m399x178c2fd4(view, compoundButton, z);
                }
            });
        }

        /* JADX INFO: renamed from: lambda$customLayout$0$com-elex-timeline-view-PersonCenterEditActivity$1, reason: not valid java name */
        /* synthetic */ void m398xd4011213(View view) {
            PersonCenterEditActivity.this.pvCustomLunar.dismiss();
        }

        /* JADX INFO: renamed from: lambda$customLayout$1$com-elex-timeline-view-PersonCenterEditActivity$1, reason: not valid java name */
        /* synthetic */ void m399x178c2fd4(View view, CompoundButton compoundButton, boolean z) {
            PersonCenterEditActivity.this.pvCustomLunar.setLunarCalendar(!PersonCenterEditActivity.this.pvCustomLunar.isLunarCalendar());
            setTimePickerChildWeight(view, z ? 0.8f : 1.0f, z ? 1.0f : 1.1f);
        }

        private void setTimePickerChildWeight(View view, float f, float f2) {
            ViewGroup viewGroup = (ViewGroup) view.findViewById(R.id.timepicker);
            View childAt = viewGroup.getChildAt(0);
            LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) childAt.getLayoutParams();
            layoutParams.weight = f;
            childAt.setLayoutParams(layoutParams);
            for (int i = 1; i < viewGroup.getChildCount(); i++) {
                View childAt2 = viewGroup.getChildAt(i);
                LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) childAt2.getLayoutParams();
                layoutParams2.weight = f2;
                childAt2.setLayoutParams(layoutParams2);
            }
        }
    }

    private void initTimePicker() {
        TimePickerView timePickerViewBuild = new TimePickerBuilder(this, new OnTimeSelectListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda21
            @Override // com.bigkoo.pickerview.listener.OnTimeSelectListener
            public final void onTimeSelect(Date date, View view) {
                Log.i("pvTime", "onTimeSelect");
            }
        }).setTimeSelectChangeListener(new OnTimeSelectChangeListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda22
            @Override // com.bigkoo.pickerview.listener.OnTimeSelectChangeListener
            public final void onTimeSelectChanged(Date date) {
                Log.i("pvTime", "onTimeSelectChanged");
            }
        }).setType(new boolean[]{true, true, true, true, true, true}).isDialog(true).build();
        this.pvTime = timePickerViewBuild;
        Dialog dialog = timePickerViewBuild.getDialog();
        if (dialog != null) {
            FrameLayout.LayoutParams layoutParams = new FrameLayout.LayoutParams(-1, -2, 80);
            layoutParams.leftMargin = 0;
            layoutParams.rightMargin = 0;
            this.pvTime.getDialogContainerLayout().setLayoutParams(layoutParams);
            Window window = dialog.getWindow();
            if (window != null) {
                window.setWindowAnimations(R.style.picker_view_slide_anim);
                window.setGravity(80);
            }
        }
    }

    private void initCustomTimePicker() {
        Calendar calendar = Calendar.getInstance();
        Calendar calendar2 = Calendar.getInstance();
        calendar2.set(LunarCalendar.MIN_YEAR, 1, 23);
        Calendar calendar3 = Calendar.getInstance();
        calendar3.setTimeInMillis(System.currentTimeMillis());
        this.pvCustomTime = new TimePickerBuilder(this, new OnTimeSelectListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda19
            @Override // com.bigkoo.pickerview.listener.OnTimeSelectListener
            public final void onTimeSelect(Date date, View view) {
                this.f$0.m378xc8af2375(date, view);
            }
        }).setDate(calendar).setRangDate(calendar2, calendar3).setLayoutRes(R.layout.pickerview_custom_time, new CustomListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda20
            @Override // com.bigkoo.pickerview.listener.CustomListener
            public final void customLayout(View view) {
                this.f$0.m381xbd95938d(view);
            }
        }).setContentTextSize(18).setType(new boolean[]{true, true, true, false, false, false}).setLabel("", "", "", "", "", "").setLineSpacingMultiplier(1.2f).setTextXOffset(0, 0, 0, 40, 0, -40).isCenterLabel(false).setDividerColor(-14373475).build();
    }

    /* JADX INFO: renamed from: lambda$initCustomTimePicker$19$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m378xc8af2375(Date date, View view) {
        this.tv_birthday.setText(getTime(date));
        this.birthday = Long.valueOf(date.getTime());
    }

    /* JADX INFO: renamed from: lambda$initCustomTimePicker$22$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m381xbd95938d(View view) {
        TextView textView = (TextView) view.findViewById(R.id.tv_finish);
        ImageView imageView = (ImageView) view.findViewById(R.id.iv_cancel);
        textView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda4
            @Override // android.view.View.OnClickListener
            public final void onClick(View view2) {
                this.f$0.m379xbe825f8b(view2);
            }
        });
        imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda5
            @Override // android.view.View.OnClickListener
            public final void onClick(View view2) {
                this.f$0.m380xbe0bf98c(view2);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$initCustomTimePicker$20$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m379xbe825f8b(View view) {
        this.pvCustomTime.returnData();
        this.pvCustomTime.dismiss();
    }

    /* JADX INFO: renamed from: lambda$initCustomTimePicker$21$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m380xbe0bf98c(View view) {
        this.pvCustomTime.dismiss();
    }

    private void initCustomOptionPicker() {
        this.pvCustomOptions = new OptionsPickerBuilder(this, new OnOptionsSelectListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda23
            @Override // com.bigkoo.pickerview.listener.OnOptionsSelectListener
            public final void onOptionsSelect(int i, int i2, int i3, View view) {
                this.f$0.m373xdc9e0c66(i, i2, i3, view);
            }
        }).setLayoutRes(R.layout.pickerview_custom_options, new CustomListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda24
            @Override // com.bigkoo.pickerview.listener.CustomListener
            public final void customLayout(View view) {
                this.f$0.m377xdac4746a(view);
            }
        }).isDialog(true).build();
        getCardData();
        this.pvCustomOptions.setPicker(this.cardItem);
    }

    /* JADX INFO: renamed from: lambda$initCustomOptionPicker$23$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m373xdc9e0c66(int i, int i2, int i3, View view) {
        this.tv_sex.setText(this.cardItem.get(i).getPickerViewText());
    }

    /* JADX INFO: renamed from: lambda$initCustomOptionPicker$27$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m377xdac4746a(View view) {
        TextView textView = (TextView) view.findViewById(R.id.tv_finish);
        textView.setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_CONFIRM));
        TextView textView2 = (TextView) view.findViewById(R.id.tv_add);
        ImageView imageView = (ImageView) view.findViewById(R.id.iv_cancel);
        textView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda27
            @Override // android.view.View.OnClickListener
            public final void onClick(View view2) {
                this.f$0.m374xdc27a667(view2);
            }
        });
        imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda28
            @Override // android.view.View.OnClickListener
            public final void onClick(View view2) {
                this.f$0.m375xdbb14068(view2);
            }
        });
        textView2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda1
            @Override // android.view.View.OnClickListener
            public final void onClick(View view2) {
                this.f$0.m376xdb3ada69(view2);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$initCustomOptionPicker$24$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m374xdc27a667(View view) {
        this.pvCustomOptions.returnData();
        this.pvCustomOptions.dismiss();
    }

    /* JADX INFO: renamed from: lambda$initCustomOptionPicker$25$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m375xdbb14068(View view) {
        this.pvCustomOptions.dismiss();
    }

    /* JADX INFO: renamed from: lambda$initCustomOptionPicker$26$com-elex-timeline-view-PersonCenterEditActivity, reason: not valid java name */
    /* synthetic */ void m376xdb3ada69(View view) {
        getCardData();
        this.pvCustomOptions.setPicker(this.cardItem);
    }

    private String getTime(Date date) {
        Log.d("getTime()", "choice date millis: " + date.getTime());
        return new SimpleDateFormat("yyyy-MM-dd").format(date);
    }

    private void getCardData() {
        this.cardItem.add(new CardBean(0, LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SEX_MALE)));
        this.cardItem.add(new CardBean(1, LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SEX_FEMALE)));
    }

    private void showDialog(final TextView textView) {
        View viewInflate = LayoutInflater.from(this).inflate(R.layout.layout_edittext, (ViewGroup) null);
        final EditText editText = (EditText) viewInflate.findViewById(R.id.editText);
        if (this.tv_server == textView) {
            editText.setInputType(2);
        }
        new AlertDialog.Builder(this).setView(viewInflate).setPositiveButton(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_CONFIRM), new DialogInterface.OnClickListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity$$ExternalSyntheticLambda26
            @Override // android.content.DialogInterface.OnClickListener
            public final void onClick(DialogInterface dialogInterface, int i) {
                textView.setText(editText.getText().toString());
            }
        }).create().show();
    }

    private void uploadPersonData() {
        UpdatePersonInfo updatePersonInfo = new UpdatePersonInfo();
        updatePersonInfo.setUid(UserManager.getInstance().user.getUid());
        HashMap map = new HashMap();
        if (!ECGUtils.timeLineReviewEnable()) {
            long j = this.backgroundver;
            if (j != 0) {
                map.put("backgroundPicVer", Long.valueOf(j));
            }
            long j2 = this.headver;
            if (j2 != 0) {
                map.put("headPicVer", Long.valueOf(j2));
            }
        }
        if (this.tv_nikename.getText().toString() != null && !this.tv_nikename.getText().toString().equals("")) {
            map.put("nickName", this.tv_nikename.getText().toString());
        }
        if (this.tv_birthday.getText().toString() != null) {
            map.put("birthday", this.birthday);
        }
        if (this.tv_sex.getText().toString() != null) {
            if (this.tv_sex.getText().toString().equals(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SEX_MALE))) {
                map.put("gender", 0);
            } else if (this.tv_sex.getText().toString().equals(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_SEX_FEMALE))) {
                map.put("gender", 1);
            }
        }
        if (this.tv_nation.getText().toString() != null && !this.tv_nation.getText().toString().equals("")) {
            map.put("nation", this.tv_nation.getText().toString());
        }
        if (this.tv_city.getText().toString() != null && !this.tv_city.getText().toString().equals("")) {
            map.put("city", this.tv_city.getText().toString());
        }
        if (this.tv_motto.getText().toString() != null && !this.tv_motto.getText().toString().equals("")) {
            map.put("motto", this.tv_motto.getText().toString());
        }
        if (this.tv_status.getText().toString() != null && !this.tv_motto.getText().toString().equals("")) {
            map.put("lifestatus", this.tv_status.getText().toString());
        }
        if (this.tv_like.getText().toString() != null && !this.tv_like.getText().toString().equals("")) {
            map.put(LikeRequests.LIKE_REACTION_TYPE, this.tv_like.getText().toString());
        }
        if (this.tv_server.getText().toString() != null && !this.tv_server.getText().toString().equals("")) {
            map.put("serverId", this.tv_server.getText().toString());
        }
        Log.e("@@map", map.toString());
        updatePersonInfo.setUserInfoMap(map);
        HttpController.getInstance().updateUser(updatePersonInfo, new TimelineCallback() { // from class: com.elex.timeline.view.PersonCenterEditActivity.2
            @Override // com.elex.timeline.manager.TimelineCallback
            public void onSuccess(String str) {
                Log.e("@@data", str);
                PersonCenterEditActivity.this.pDialog.dismiss();
                PersonCenterEditActivity.this.finish();
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFailed(int i, String str) {
                Log.e("@@data", "fail");
                PersonCenterEditActivity.this.pDialog.dismiss();
                PersonCenterEditActivity.this.finish();
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFinish() {
                Log.e("@@data", "finish");
            }
        });
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        if (i == 1) {
            Uri uriFromFile = Uri.fromFile(new File(StorageAdapter.getExternalStorageDirectory(), "/image/image.jpg"));
            this.imageUri = uriFromFile;
            beginCrop(uriFromFile);
        }
        super.onActivityResult(i, i2, intent);
    }

    private void beginCrop(Uri uri) {
        Uri uriFromFile = Uri.fromFile(new File(getCacheDir(), System.currentTimeMillis() + "cropped"));
        if (this.pictype) {
            Crop.of(uri, uriFromFile).withAspect(2, 1).start(this.requestCropLauncher, this);
        } else {
            Crop.of(uri, uriFromFile).asSquare().start(this.requestCropLauncher, this);
        }
    }

    private void handleCrop(int i, final Intent intent) {
        if (i != -1) {
            if (i == 404) {
                Toast.makeText(this, Crop.getError(intent).getMessage(), 0).show();
                return;
            }
            return;
        }
        Crop.getOutput(intent);
        if (!this.pictype) {
            if (UserManager.getInstance().user.getHeadPicVer() != 0) {
                this.headver = UserManager.getInstance().user.getHeadPicVer() + 1;
            } else {
                this.headver = 1L;
            }
            this.filename = "userhead/" + UserManager.getInstance().user.getUid() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + this.headver + ".jpg";
            AwsManager.getInstance(this).uploadImage(0, new File(getImageAbsolutePath(this, Crop.getOutput(intent))), this.filename, new TransferListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity.3
                @Override // com.amazonaws.mobileconnectors.s3.transferutility.TransferListener
                public void onError(int i2, Exception exc) {
                }

                @Override // com.amazonaws.mobileconnectors.s3.transferutility.TransferListener
                public void onStateChanged(int i2, TransferState transferState) {
                }

                @Override // com.amazonaws.mobileconnectors.s3.transferutility.TransferListener
                public void onProgressChanged(int i2, long j, long j2) {
                    if (j == j2) {
                        ImagerManager.getInstance().loadRound(PersonCenterEditActivity.this, Crop.getOutput(intent), PersonCenterEditActivity.this.head, R.drawable.default_headphoto);
                        if (ECGUtils.timeLineReviewEnable()) {
                            FirebaseManager.getInstance(PersonCenterEditActivity.this.getApplicationContext()).updateUserHead(PersonCenterEditActivity.this.headver);
                        }
                    }
                }
            });
            return;
        }
        if (UserManager.getInstance().user.getBackgroundPicVer() != 0) {
            this.backgroundver = UserManager.getInstance().user.getBackgroundPicVer() + 1;
        } else {
            this.backgroundver = 1L;
        }
        this.backfilename = "background/" + UserManager.getInstance().user.getUid() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + this.backgroundver + ".jpg";
        AwsManager.getInstance(this).uploadImage(1, new File(getImageAbsolutePath(this, Crop.getOutput(intent))), this.backfilename, new TransferListener() { // from class: com.elex.timeline.view.PersonCenterEditActivity.4
            @Override // com.amazonaws.mobileconnectors.s3.transferutility.TransferListener
            public void onError(int i2, Exception exc) {
            }

            @Override // com.amazonaws.mobileconnectors.s3.transferutility.TransferListener
            public void onStateChanged(int i2, TransferState transferState) {
            }

            @Override // com.amazonaws.mobileconnectors.s3.transferutility.TransferListener
            public void onProgressChanged(int i2, long j, long j2) {
                if (j == j2) {
                    ImagerManager.getInstance().load(PersonCenterEditActivity.this, Crop.getOutput(intent), PersonCenterEditActivity.this.backgroung_img, R.drawable.default_headphoto);
                    if (ECGUtils.timeLineReviewEnable()) {
                        FirebaseManager.getInstance(PersonCenterEditActivity.this.getApplicationContext()).updateUserBg(PersonCenterEditActivity.this.backgroundver);
                    }
                }
            }
        });
    }

    public static Bitmap getLocalBitmap(String str) {
        try {
            return BitmapFactory.decodeStream(new FileInputStream(str));
        } catch (FileNotFoundException e) {
            e.printStackTrace();
            return null;
        }
    }

    public static String getImageAbsolutePath(Activity activity, Uri uri) {
        Uri uri2 = null;
        if (activity != null && uri != null) {
            if (DocumentsContract.isDocumentUri(activity, uri)) {
                if (isExternalStorageDocument(uri)) {
                    String[] strArrSplit = DocumentsContract.getDocumentId(uri).split(CertificateUtil.DELIMITER);
                    if ("primary".equalsIgnoreCase(strArrSplit[0])) {
                        return StorageAdapter.getExternalStorageDirectory() + "/" + strArrSplit[1];
                    }
                } else {
                    if (isDownloadsDocument(uri)) {
                        return getDataColumn(activity, ContentUris.withAppendedId(Uri.parse("content://downloads/public_downloads"), Long.parseLong(DocumentsContract.getDocumentId(uri))), null, null);
                    }
                    if (isMediaDocument(uri)) {
                        String[] strArrSplit2 = DocumentsContract.getDocumentId(uri).split(CertificateUtil.DELIMITER);
                        String str = strArrSplit2[0];
                        if ("image".equals(str)) {
                            uri2 = MediaStore.Images.Media.EXTERNAL_CONTENT_URI;
                        } else if ("video".equals(str)) {
                            uri2 = MediaStore.Video.Media.EXTERNAL_CONTENT_URI;
                        } else if ("audio".equals(str)) {
                            uri2 = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI;
                        }
                        return getDataColumn(activity, uri2, "_id=?", new String[]{strArrSplit2[1]});
                    }
                }
            } else {
                if ("content".equalsIgnoreCase(uri.getScheme())) {
                    if (isGooglePhotosUri(uri)) {
                        return uri.getLastPathSegment();
                    }
                    return getDataColumn(activity, uri, null, null);
                }
                if ("file".equalsIgnoreCase(uri.getScheme())) {
                    return uri.getPath();
                }
            }
        }
        return null;
    }

    public static synchronized String getDataColumn(Context context, Uri uri, String str, String[] strArr) {
        Cursor cursor = null;
        try {
            Cursor cursorQuery = context.getContentResolver().query(uri, new String[]{"_data"}, str, strArr, null);
            if (cursorQuery != null) {
                try {
                    if (cursorQuery.moveToFirst()) {
                        String string = cursorQuery.getString(cursorQuery.getColumnIndexOrThrow("_data"));
                        if (cursorQuery != null) {
                            cursorQuery.close();
                        }
                        return string;
                    }
                } catch (Throwable th) {
                    th = th;
                    cursor = cursorQuery;
                    if (cursor != null) {
                        cursor.close();
                    }
                    throw th;
                }
            }
            if (cursorQuery != null) {
                cursorQuery.close();
            }
            return null;
        } catch (Throwable th2) {
            th = th2;
        }
    }

    public static boolean isExternalStorageDocument(Uri uri) {
        return "com.android.externalstorage.documents".equals(uri.getAuthority());
    }

    public static boolean isDownloadsDocument(Uri uri) {
        return "com.android.providers.downloads.documents".equals(uri.getAuthority());
    }

    public static boolean isMediaDocument(Uri uri) {
        return "com.android.providers.media.documents".equals(uri.getAuthority());
    }

    public static boolean isGooglePhotosUri(Uri uri) {
        return "com.google.android.apps.photos.content".equals(uri.getAuthority());
    }
}
