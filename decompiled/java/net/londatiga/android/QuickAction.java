package net.londatiga.android;

import android.content.Context;
import android.graphics.Rect;
import android.graphics.drawable.Drawable;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.PopupWindow;
import android.widget.RelativeLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import com.elex.chatservice.util.LogUtil;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes6.dex */
public class QuickAction extends PopupWindows implements PopupWindow.OnDismissListener {
    public static final int ANIM_AUTO = 5;
    public static final int ANIM_GROW_FROM_CENTER = 3;
    public static final int ANIM_GROW_FROM_LEFT = 1;
    public static final int ANIM_GROW_FROM_RIGHT = 2;
    public static final int ANIM_NONE = 6;
    public static final int ANIM_REFLECT = 4;
    public static final int HORIZONTAL = 0;
    public static final int VERTICAL = 1;
    private List<ActionItem> actionItems;
    public View currentTextView;
    private int mAnimStyle;
    private ImageView mArrowDown;
    private ImageView mArrowUp;
    private int mChildPos;
    private boolean mDidAction;
    private OnDismissListener mDismissListener;
    private LayoutInflater mInflater;
    private int mInsertPos;
    private OnActionItemClickListener mItemClickListener;
    private int mOrientation;
    private View mRootView;
    private ScrollView mScroller;
    private ViewGroup mTrack;
    public int maxItemWidth;
    private int rootWidth;
    public double scaleRatio;

    public interface OnActionItemClickListener {
        void onItemClick(QuickAction quickAction, int i, int i2);
    }

    public interface OnDismissListener {
        void onDismiss();
    }

    public QuickAction(Context context) {
        this(context, 1);
    }

    public QuickAction(Context context, int i) {
        super(context);
        this.actionItems = new ArrayList();
        this.rootWidth = 0;
        this.scaleRatio = 0.0d;
        this.mOrientation = i;
        this.mInflater = (LayoutInflater) context.getSystemService("layout_inflater");
        if (this.mOrientation == 0) {
            setRootViewId(R.layout.popup_horizontal);
        } else {
            setRootViewId(R.layout.popup_vertical);
        }
        this.mAnimStyle = 6;
        this.mChildPos = 0;
    }

    public ActionItem getActionItem(int i) {
        return this.actionItems.get(i);
    }

    public void setRootViewId(int i) {
        ViewGroup viewGroup = (ViewGroup) LayoutInflater.from(this.mContext).inflate(i, (ViewGroup) null);
        this.mRootView = viewGroup;
        this.mTrack = (ViewGroup) viewGroup.findViewById(R.id.tracks);
        this.mArrowDown = (ImageView) this.mRootView.findViewById(R.id.arrow_down);
        this.mArrowUp = (ImageView) this.mRootView.findViewById(R.id.arrow_up);
        this.mScroller = (ScrollView) this.mRootView.findViewById(R.id.scroller);
        this.mRootView.setLayoutParams(new ViewGroup.LayoutParams(-2, -2));
        setContentView(this.mRootView);
    }

    public void setAnimStyle(int i) {
        this.mAnimStyle = i;
    }

    public void setOnActionItemClickListener(OnActionItemClickListener onActionItemClickListener) {
        this.mItemClickListener = onActionItemClickListener;
    }

    public static void adjustTextSize(TextView textView, double d) {
        textView.setTextSize(0, (int) (((double) textView.getTextSize()) * d));
    }

    public void addActionItem(ActionItem actionItem) {
        View viewInflate;
        try {
            this.actionItems.add(actionItem);
            String title = actionItem.getTitle();
            Drawable icon = actionItem.getIcon();
            if (this.mOrientation == 0) {
                viewInflate = LayoutInflater.from(this.mContext).inflate(R.layout.action_item_horizontal, (ViewGroup) null);
            } else {
                viewInflate = LayoutInflater.from(this.mContext).inflate(R.layout.action_item_vertical, (ViewGroup) null);
            }
            ImageView imageView = (ImageView) viewInflate.findViewById(R.id.iv_icon);
            TextView textView = (TextView) viewInflate.findViewById(R.id.tv_title);
            if (this.scaleRatio > 0.0d && !actionItem.adjustSizeCompleted) {
                adjustTextSize(textView, this.scaleRatio);
                actionItem.adjustSizeCompleted = true;
            }
            if (icon != null) {
                imageView.setImageDrawable(icon);
            } else {
                imageView.setVisibility(8);
            }
            if (title != null) {
                textView.setText(title);
            } else {
                textView.setVisibility(8);
            }
            final int i = this.mChildPos;
            final int actionId = actionItem.getActionId();
            viewInflate.setOnClickListener(new View.OnClickListener() { // from class: net.londatiga.android.QuickAction.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (QuickAction.this.mItemClickListener != null) {
                        QuickAction.this.mItemClickListener.onItemClick(QuickAction.this, i, actionId);
                    }
                    if (QuickAction.this.getActionItem(i).isSticky()) {
                        return;
                    }
                    QuickAction.this.mDidAction = true;
                    QuickAction.this.dismiss();
                }
            });
            viewInflate.setFocusable(true);
            viewInflate.setClickable(true);
            if (this.mOrientation == 0 && this.mChildPos != 0) {
                View viewInflate2 = LayoutInflater.from(this.mContext).inflate(R.layout.horiz_separator, (ViewGroup) null);
                viewInflate2.setLayoutParams(new RelativeLayout.LayoutParams(-2, -1));
                viewInflate2.setPadding(5, 0, 5, 0);
                this.mTrack.addView(viewInflate2, this.mInsertPos);
                this.mInsertPos++;
            }
            if (this.mOrientation == 1 && this.mChildPos != 0 && this.maxItemWidth > 0) {
                View viewInflate3 = LayoutInflater.from(this.mContext).inflate(R.layout.vertical_separator, (ViewGroup) null);
                viewInflate3.setLayoutParams(new RelativeLayout.LayoutParams(this.maxItemWidth, -2));
                viewInflate3.setPadding(0, 1, 0, 1);
                this.mTrack.addView(viewInflate3, this.mInsertPos);
                this.mInsertPos++;
            }
            this.mTrack.addView(viewInflate, this.mInsertPos);
            this.mChildPos++;
            this.mInsertPos++;
        } catch (Exception unused) {
            Log.e(LogUtil.TAG_VIEW, "addActionItem benkui");
        }
    }

    public boolean isWiderThanScreen() {
        this.mRootView.measure(-2, -2);
        return ((double) this.mRootView.getMeasuredWidth()) >= ((double) this.mWindowManager.getDefaultDisplay().getWidth()) * 0.8d;
    }

    public int getMaxItemWidth() {
        int iMax = 0;
        for (int i = 0; i < this.mTrack.getChildCount(); i++) {
            View childAt = this.mTrack.getChildAt(i);
            childAt.measure(-2, -2);
            iMax = Math.max(iMax, childAt.getMeasuredWidth());
        }
        return iMax;
    }

    public void show(View view) {
        int iCenterX;
        int iCenterX2;
        int i;
        preShow();
        this.mDidAction = false;
        int[] iArr = new int[2];
        view.getLocationOnScreen(iArr);
        int i2 = iArr[0];
        Rect rect = new Rect(i2, iArr[1], view.getWidth() + i2, iArr[1] + view.getHeight());
        this.mRootView.measure(-2, -2);
        int measuredHeight = this.mRootView.getMeasuredHeight();
        if (this.rootWidth == 0) {
            this.rootWidth = this.mRootView.getMeasuredWidth();
        }
        int width = this.mWindowManager.getDefaultDisplay().getWidth();
        int height = this.mWindowManager.getDefaultDisplay().getHeight();
        if (rect.left + this.rootWidth > width) {
            iCenterX = rect.left - (this.rootWidth - view.getWidth());
            if (iCenterX < 0) {
                iCenterX = 0;
            }
            iCenterX2 = rect.centerX();
        } else {
            if (view.getWidth() > this.rootWidth) {
                iCenterX = rect.centerX() - (this.rootWidth / 2);
            } else {
                iCenterX = rect.left;
            }
            iCenterX2 = rect.centerX();
        }
        int i3 = iCenterX2 - iCenterX;
        int i4 = rect.top;
        int i5 = height - rect.bottom;
        boolean z = i4 > i5;
        if (!z) {
            int i6 = rect.bottom - 5;
            if (measuredHeight > i5) {
                this.mScroller.getLayoutParams().height = i5;
            }
            i = i6;
        } else if (measuredHeight > i4) {
            this.mScroller.getLayoutParams().height = i4 - view.getHeight();
            i = 15;
        } else {
            i = (rect.top - measuredHeight) - 5;
        }
        showArrow(z ? R.id.arrow_down : R.id.arrow_up, i3);
        setAnimationStyle(width, rect.centerX(), z);
        this.mWindow.showAtLocation(view, 0, iCenterX, i);
    }

    private void setAnimationStyle(int i, int i2, boolean z) {
        int measuredWidth = i2 - (this.mArrowUp.getMeasuredWidth() / 2);
        int i3 = this.mAnimStyle;
        if (i3 == 1) {
            this.mWindow.setAnimationStyle(z ? R.style.Animations_PopUpMenu_Left : R.style.Animations_PopDownMenu_Left);
            return;
        }
        if (i3 == 2) {
            this.mWindow.setAnimationStyle(z ? R.style.Animations_PopUpMenu_Right : R.style.Animations_PopDownMenu_Right);
            return;
        }
        if (i3 == 3) {
            this.mWindow.setAnimationStyle(z ? R.style.Animations_PopUpMenu_Center : R.style.Animations_PopDownMenu_Center);
            return;
        }
        if (i3 == 4) {
            this.mWindow.setAnimationStyle(z ? R.style.Animations_PopUpMenu_Reflect : R.style.Animations_PopDownMenu_Reflect);
            return;
        }
        if (i3 != 5) {
            return;
        }
        int i4 = i / 4;
        if (measuredWidth <= i4) {
            this.mWindow.setAnimationStyle(z ? R.style.Animations_PopUpMenu_Left : R.style.Animations_PopDownMenu_Left);
        } else if (measuredWidth > i4 && measuredWidth < i4 * 3) {
            this.mWindow.setAnimationStyle(z ? R.style.Animations_PopUpMenu_Center : R.style.Animations_PopDownMenu_Center);
        } else {
            this.mWindow.setAnimationStyle(z ? R.style.Animations_PopUpMenu_Right : R.style.Animations_PopDownMenu_Right);
        }
    }

    private void showArrow(int i, int i2) {
        ImageView imageView = i == R.id.arrow_up ? this.mArrowUp : this.mArrowDown;
        ImageView imageView2 = i == R.id.arrow_up ? this.mArrowDown : this.mArrowUp;
        int measuredWidth = this.mArrowUp.getMeasuredWidth();
        imageView.setVisibility(0);
        ((ViewGroup.MarginLayoutParams) imageView.getLayoutParams()).leftMargin = i2 - (measuredWidth / 2);
        imageView2.setVisibility(4);
    }

    public void setOnDismissListener(OnDismissListener onDismissListener) {
        setOnDismissListener(this);
        this.mDismissListener = onDismissListener;
    }

    @Override // net.londatiga.android.PopupWindows, android.widget.PopupWindow.OnDismissListener
    public void onDismiss() {
        OnDismissListener onDismissListener;
        if (this.mDidAction || (onDismissListener = this.mDismissListener) == null) {
            return;
        }
        onDismissListener.onDismiss();
    }
}
