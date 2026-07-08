package com.elex.chatservice.view;

import android.content.Context;
import android.graphics.drawable.GradientDrawable;
import android.text.SpannableStringBuilder;
import android.text.style.ForegroundColorSpan;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.Filter;
import android.widget.Filterable;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.viewholder.ViewHolderHelper;
import com.elex.chatservice.util.FixedAspectRatioFrameLayout;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.RoundImageView;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public abstract class FilteredArrayAdapter<T> extends BaseAdapter implements Filterable {
    protected MyActionBarActivity mActivity;
    protected int mDropDownResource;
    protected FilteredArrayAdapter<T>.CustomFilter mFilter;
    protected LayoutInflater mInflater;
    protected List<T> mObjects;
    protected ArrayList<T> mOriginalValues;
    protected int mResource;
    protected final Object mLock = new Object();
    protected int mFieldId = 0;
    protected boolean mNotifyOnChange = true;

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    protected abstract boolean isFilterCondition(T t, String str);

    public FilteredArrayAdapter(MyActionBarActivity myActionBarActivity, int i) {
        init(myActionBarActivity, i, 0, new ArrayList());
    }

    public FilteredArrayAdapter(MyActionBarActivity myActionBarActivity, int i, int i2) {
        init(myActionBarActivity, i, i2, new ArrayList());
    }

    public FilteredArrayAdapter(MyActionBarActivity myActionBarActivity, int i, T[] tArr) {
        init(myActionBarActivity, i, 0, Arrays.asList(tArr));
    }

    public FilteredArrayAdapter(MyActionBarActivity myActionBarActivity, int i, int i2, T[] tArr) {
        init(myActionBarActivity, i, i2, Arrays.asList(tArr));
    }

    public FilteredArrayAdapter(MyActionBarActivity myActionBarActivity, int i, List<T> list) {
        init(myActionBarActivity, i, 0, list);
    }

    public FilteredArrayAdapter(MyActionBarActivity myActionBarActivity, int i, int i2, List<T> list) {
        init(myActionBarActivity, i, i2, list);
    }

    public void add(T t) {
        synchronized (this.mLock) {
            ArrayList<T> arrayList = this.mOriginalValues;
            if (arrayList != null) {
                arrayList.add(t);
            } else {
                this.mObjects.add(t);
            }
        }
        if (this.mNotifyOnChange) {
            notifyDataSetChanged();
        }
    }

    public void addAll(Collection<? extends T> collection) {
        synchronized (this.mLock) {
            ArrayList<T> arrayList = this.mOriginalValues;
            if (arrayList != null) {
                arrayList.addAll(collection);
            } else {
                this.mObjects.addAll(collection);
            }
        }
        if (this.mNotifyOnChange) {
            notifyDataSetChanged();
        }
    }

    public void addAll(T... tArr) {
        synchronized (this.mLock) {
            ArrayList<T> arrayList = this.mOriginalValues;
            if (arrayList != null) {
                Collections.addAll(arrayList, tArr);
            } else {
                Collections.addAll(this.mObjects, tArr);
            }
        }
        if (this.mNotifyOnChange) {
            notifyDataSetChanged();
        }
    }

    public void insert(T t, int i) {
        synchronized (this.mLock) {
            ArrayList<T> arrayList = this.mOriginalValues;
            if (arrayList != null) {
                arrayList.add(i, t);
            } else {
                this.mObjects.add(i, t);
            }
        }
        if (this.mNotifyOnChange) {
            notifyDataSetChanged();
        }
    }

    public void remove(T t) {
        synchronized (this.mLock) {
            ArrayList<T> arrayList = this.mOriginalValues;
            if (arrayList != null) {
                arrayList.remove(t);
            } else {
                this.mObjects.remove(t);
            }
        }
        if (this.mNotifyOnChange) {
            notifyDataSetChanged();
        }
    }

    public void clear() {
        synchronized (this.mLock) {
            ArrayList<T> arrayList = this.mOriginalValues;
            if (arrayList != null) {
                arrayList.clear();
            } else {
                this.mObjects.clear();
            }
        }
        if (this.mNotifyOnChange) {
            notifyDataSetChanged();
        }
    }

    public void sort(Comparator<? super T> comparator) {
        synchronized (this.mLock) {
            ArrayList<T> arrayList = this.mOriginalValues;
            if (arrayList != null) {
                Collections.sort(arrayList, comparator);
            } else {
                Collections.sort(this.mObjects, comparator);
            }
        }
        if (this.mNotifyOnChange) {
            notifyDataSetChanged();
        }
    }

    @Override // android.widget.BaseAdapter
    public void notifyDataSetChanged() {
        super.notifyDataSetChanged();
        this.mNotifyOnChange = true;
    }

    public void setNotifyOnChange(boolean z) {
        this.mNotifyOnChange = z;
    }

    private void init(MyActionBarActivity myActionBarActivity, int i, int i2, List<T> list) {
        this.mActivity = myActionBarActivity;
        if (myActionBarActivity != null) {
            this.mInflater = (LayoutInflater) myActionBarActivity.getSystemService("layout_inflater");
        }
        this.mDropDownResource = i;
        this.mResource = i;
        this.mObjects = list;
        this.mFieldId = i2;
    }

    public void refreshData(List<T> list) {
        this.mObjects = list;
        notifyDataSetChanged();
    }

    public Context getContext() {
        return this.mActivity;
    }

    @Override // android.widget.Adapter
    public int getCount() {
        List<T> list = this.mObjects;
        if (list == null) {
            return 0;
        }
        return list.size();
    }

    @Override // android.widget.Adapter
    public T getItem(int i) {
        return this.mObjects.get(i);
    }

    public int getPosition(T t) {
        return this.mObjects.indexOf(t);
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        return createViewFromResource(i, view, viewGroup, this.mResource);
    }

    private void adjustSize(View view) {
        if (view == null || !ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d || this.mActivity == null) {
            return;
        }
        int iDip2px = (int) (((double) ScaleUtil.dip2px(30.0f)) * ConfigManager.scaleRatio * this.mActivity.getScreenCorrectionFactor());
        FixedAspectRatioFrameLayout fixedAspectRatioFrameLayout = (FixedAspectRatioFrameLayout) ViewHolderHelper.get(view, R.id.user_pic_layout);
        if (fixedAspectRatioFrameLayout != null) {
            RelativeLayout.LayoutParams layoutParams = (RelativeLayout.LayoutParams) fixedAspectRatioFrameLayout.getLayoutParams();
            layoutParams.width = iDip2px;
            layoutParams.height = iDip2px;
            fixedAspectRatioFrameLayout.setLayoutParams(layoutParams);
        }
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.nameLabel);
        if (textView != null) {
            ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        }
    }

    private View createViewFromResource(int i, View view, ViewGroup viewGroup, int i2) {
        UserInfo userInfo;
        String nPCName;
        MyActionBarActivity myActionBarActivity;
        if (view == null) {
            view = this.mInflater.inflate(R.layout.cs__autocomplete_item, viewGroup, false);
            adjustSize(view);
        }
        RoundImageView roundImageView = (RoundImageView) ViewHolderHelper.get(view, R.id.user_icon);
        if (roundImageView != null) {
            GradientDrawable gradientDrawable = (GradientDrawable) roundImageView.getBackground();
            if (gradientDrawable != null) {
                gradientDrawable.setColor(MailManager.ITEM_BG_COLOR_MESSAGE);
            }
            UserInfo userInfo2 = (UserInfo) getItem(i);
            if (userInfo2 != null && (myActionBarActivity = this.mActivity) != null) {
                ImageUtil.setHeadImage(myActionBarActivity, userInfo2.headPic, roundImageView, userInfo2);
            }
        }
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.nameLabel);
        if (textView != null && (userInfo = (UserInfo) getItem(i)) != null) {
            if (userInfo.isNpc()) {
                nPCName = LanguageManager.getNPCName();
            } else if (StringUtils.isNotEmpty(userInfo.userName)) {
                nPCName = userInfo.userName;
            } else {
                nPCName = userInfo.uid;
            }
            if (!userInfo.isNpc() && StringUtils.isNotEmpty(ChatFragmentNew.currentAtText) && StringUtils.isNotEmpty(nPCName)) {
                SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(nPCName);
                int iIndexOf = nPCName.indexOf(ChatFragmentNew.currentAtText);
                if (iIndexOf >= 0) {
                    spannableStringBuilder.setSpan(new ForegroundColorSpan(-16270846), iIndexOf, ChatFragmentNew.currentAtText.length() + iIndexOf, 33);
                    textView.setText(spannableStringBuilder);
                } else {
                    textView.setText(nPCName);
                }
            } else {
                textView.setText(nPCName);
            }
        }
        return view;
    }

    protected String stringifyItem(T t) {
        return t.toString();
    }

    public void setDropDownViewResource(int i) {
        this.mDropDownResource = i;
    }

    @Override // android.widget.BaseAdapter, android.widget.SpinnerAdapter
    public View getDropDownView(int i, View view, ViewGroup viewGroup) {
        return createViewFromResource(i, view, viewGroup, this.mDropDownResource);
    }

    @Override // android.widget.Filterable
    public Filter getFilter() {
        if (this.mFilter == null) {
            this.mFilter = new CustomFilter();
        }
        return this.mFilter;
    }

    private class CustomFilter extends Filter {
        private CustomFilter() {
        }

        /* JADX WARN: Multi-variable type inference failed */
        @Override // android.widget.Filter
        protected Filter.FilterResults performFiltering(CharSequence charSequence) {
            ArrayList arrayList;
            ArrayList arrayList2;
            Filter.FilterResults filterResults = new Filter.FilterResults();
            if (FilteredArrayAdapter.this.mOriginalValues == null) {
                synchronized (FilteredArrayAdapter.this.mLock) {
                    FilteredArrayAdapter.this.mOriginalValues = new ArrayList<>(FilteredArrayAdapter.this.mObjects);
                }
            }
            if (charSequence == null || charSequence.length() == 0) {
                synchronized (FilteredArrayAdapter.this.mLock) {
                    arrayList = new ArrayList(FilteredArrayAdapter.this.mOriginalValues);
                }
                filterResults.values = arrayList;
                filterResults.count = arrayList.size();
            } else {
                String string = charSequence.toString();
                synchronized (FilteredArrayAdapter.this.mLock) {
                    arrayList2 = new ArrayList(FilteredArrayAdapter.this.mOriginalValues);
                }
                ArrayList arrayList3 = new ArrayList();
                for (Object obj : arrayList2) {
                    if (FilteredArrayAdapter.this.isFilterCondition(obj, string)) {
                        arrayList3.add(obj);
                    }
                }
                filterResults.values = arrayList3;
                filterResults.count = arrayList3.size();
            }
            return filterResults;
        }

        @Override // android.widget.Filter
        protected void publishResults(CharSequence charSequence, Filter.FilterResults filterResults) {
            FilteredArrayAdapter.this.mObjects = (List) filterResults.values;
            if (filterResults.count > 0) {
                FilteredArrayAdapter.this.notifyDataSetChanged();
            } else {
                FilteredArrayAdapter.this.notifyDataSetInvalidated();
            }
        }
    }
}
