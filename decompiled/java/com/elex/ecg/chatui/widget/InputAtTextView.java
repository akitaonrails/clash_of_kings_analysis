package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.graphics.Paint;
import android.text.Editable;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.util.AttributeSet;
import android.util.Log;
import android.view.View;
import android.widget.AdapterView;
import android.widget.TextView;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.ecg.chatui.adapter.FriendAtAdapter;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.lib.R;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import skin.support.widget.SkinCompatAutoCompleteTextView;

/* JADX INFO: loaded from: classes3.dex */
public class InputAtTextView extends SkinCompatAutoCompleteTextView {
    private static final String TAG = "InputAtTextView";
    private FriendAtAdapter mAdapter;
    private String mBeforeText;
    private EntryList mEntryList;
    private AdapterView.OnItemClickListener mOnItemClickListener;
    private TextWatcher mTextWatcher;

    public InputAtTextView(Context context) {
        super(context);
        this.mEntryList = new EntryList();
        this.mTextWatcher = new TextWatcher() { // from class: com.elex.ecg.chatui.widget.InputAtTextView.1
            @Override // android.text.TextWatcher
            public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                InputAtTextView.this.setBeforeText(charSequence);
            }

            @Override // android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                InputAtTextView.this.onHandleTextChange(charSequence, i, i2, i3);
            }

            @Override // android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                Log.d(InputAtTextView.TAG, "afterTextChanged s:" + ((Object) editable));
            }
        };
        this.mOnItemClickListener = new AdapterView.OnItemClickListener() { // from class: com.elex.ecg.chatui.widget.InputAtTextView.2
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view, int i, long j) {
                InputAtTextView.this.onSelectItem(i);
            }
        };
    }

    public InputAtTextView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mEntryList = new EntryList();
        this.mTextWatcher = new TextWatcher() { // from class: com.elex.ecg.chatui.widget.InputAtTextView.1
            @Override // android.text.TextWatcher
            public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                InputAtTextView.this.setBeforeText(charSequence);
            }

            @Override // android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                InputAtTextView.this.onHandleTextChange(charSequence, i, i2, i3);
            }

            @Override // android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                Log.d(InputAtTextView.TAG, "afterTextChanged s:" + ((Object) editable));
            }
        };
        this.mOnItemClickListener = new AdapterView.OnItemClickListener() { // from class: com.elex.ecg.chatui.widget.InputAtTextView.2
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view, int i, long j) {
                InputAtTextView.this.onSelectItem(i);
            }
        };
    }

    public InputAtTextView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mEntryList = new EntryList();
        this.mTextWatcher = new TextWatcher() { // from class: com.elex.ecg.chatui.widget.InputAtTextView.1
            @Override // android.text.TextWatcher
            public void beforeTextChanged(CharSequence charSequence, int i2, int i22, int i3) {
                InputAtTextView.this.setBeforeText(charSequence);
            }

            @Override // android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i2, int i22, int i3) {
                InputAtTextView.this.onHandleTextChange(charSequence, i2, i22, i3);
            }

            @Override // android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                Log.d(InputAtTextView.TAG, "afterTextChanged s:" + ((Object) editable));
            }
        };
        this.mOnItemClickListener = new AdapterView.OnItemClickListener() { // from class: com.elex.ecg.chatui.widget.InputAtTextView.2
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view, int i2, long j) {
                InputAtTextView.this.onSelectItem(i2);
            }
        };
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
    }

    @Override // android.widget.TextView
    protected void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
        if (EmojiManager.getInstance().isSupport()) {
            Paint.FontMetrics fontMetrics = getPaint().getFontMetrics();
            float f = fontMetrics.descent - fontMetrics.ascent;
            EmojiManager.getInstance().replaceWithImages(getContext(), getText(), f, f);
        }
    }

    @Override // android.widget.EditText, android.widget.TextView
    public void setText(CharSequence charSequence, TextView.BufferType bufferType) {
        if (EmojiManager.getInstance().isSupport()) {
            if (charSequence == null) {
                charSequence = "";
            }
            SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(charSequence);
            Paint.FontMetrics fontMetrics = getPaint().getFontMetrics();
            float f = fontMetrics.descent - fontMetrics.ascent;
            EmojiManager.getInstance().replaceWithImages(getContext(), spannableStringBuilder, f, f);
            super.setText(spannableStringBuilder, bufferType);
            return;
        }
        super.setText(charSequence, bufferType);
    }

    public void setData(List<IFriend> list) {
        initFriendAtAdapter();
        setOnItemClickListener(this.mOnItemClickListener);
        removeTextChangedListener(this.mTextWatcher);
        addTextChangedListener(this.mTextWatcher);
        this.mAdapter.refreshData(list);
        setAdapter(this.mAdapter);
    }

    public void setInputAtList(List<Entry> list) {
        this.mEntryList.clear();
        this.mEntryList.addAll(list);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setBeforeText(CharSequence charSequence) {
        this.mBeforeText = charSequence == null ? "" : charSequence.toString();
    }

    private String subBeforeText(int i, int i2) {
        if (this.mBeforeText == null) {
            return null;
        }
        int beforeTextLength = getBeforeTextLength();
        if (i < 0 || i >= beforeTextLength || i2 <= i || i2 > beforeTextLength) {
            return null;
        }
        return this.mBeforeText.substring(i, i2);
    }

    private int getBeforeTextLength() {
        String str = this.mBeforeText;
        if (str == null) {
            return 0;
        }
        return str.length();
    }

    private boolean needHandler(CharSequence charSequence, int i, int i2, int i3) {
        return (i == getBeforeTextLength() && i2 == 0) ? false : true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onHandleTextChange(CharSequence charSequence, int i, int i2, int i3) {
        if (charSequence == null) {
            this.mEntryList.clear();
            return;
        }
        String string = charSequence.toString();
        if (needHandler(charSequence, i, i2, i3)) {
            onHandleEntryListChange(string, i, i2, i3);
        }
    }

    private void onHandleEntryListChange(String str, int i, int i2, int i3) {
        int iOnHandleEntryTextDelete;
        int i4 = i3 - i2;
        int[] iArrRemoveRange = this.mEntryList.removeRange(i, i2);
        if (EntryList.isRange(iArrRemoveRange) && isDeleteEntryText(i, i2) && (iOnHandleEntryTextDelete = onHandleEntryTextDelete(str, iArrRemoveRange)) > 0) {
            i4 += iOnHandleEntryTextDelete;
        }
        this.mEntryList.updateOffset(i + i2, i4);
    }

    private boolean isDeleteEntryText(int i, int i2) {
        String strSubBeforeText;
        return i2 == 1 && (strSubBeforeText = subBeforeText(i, i2 + i)) != null && strSubBeforeText.equals(" ");
    }

    private int onHandleEntryTextDelete(String str, int[] iArr) {
        int i;
        int i2;
        if (!EntryList.isRange(iArr) || (i = iArr[0]) < 0 || i >= str.length() || (i2 = iArr[1] - 1) < i || i2 > str.length()) {
            return -1;
        }
        StringBuffer stringBuffer = new StringBuffer();
        stringBuffer.append(str.substring(0, i));
        stringBuffer.append(str.substring(i2));
        setTextWithoutNotify(stringBuffer);
        return i2 - i;
    }

    private void initFriendAtAdapter() {
        if (this.mAdapter == null) {
            this.mAdapter = new FriendAtAdapter(getContext(), R.layout.ecg_chatui_friend_at_item, R.id.ecg_chatui_friends_at_item_title);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onSelectItem(int i) {
        IFriend item = this.mAdapter.getItem(i);
        if (item == null) {
            return;
        }
        String strFindLastPrefixText = findLastPrefixText("@");
        Entry entry = new Entry(item, strFindLastPrefixText.length());
        this.mEntryList.add(entry);
        StringBuffer stringBuffer = new StringBuffer();
        stringBuffer.append(strFindLastPrefixText).append(entry.getText());
        setTextWithoutNotify(stringBuffer);
    }

    private String findLastPrefixText(String str) {
        String str2 = this.mBeforeText;
        if (str2 == null) {
            return "";
        }
        return findLastPrefixText(str2, str);
    }

    private String findLastPrefixText(String str, String str2) {
        if (TextUtils.isEmpty(str2)) {
            return str;
        }
        if (TextUtils.isEmpty(str)) {
            return "";
        }
        int iFindPrefixIndex = findPrefixIndex(str, str2);
        return (iFindPrefixIndex < 0 || iFindPrefixIndex >= str.length()) ? str : str.substring(0, iFindPrefixIndex);
    }

    private int findPrefixIndex(String str, String str2) {
        if (TextUtils.isEmpty(str)) {
            return -1;
        }
        return str.lastIndexOf(str2);
    }

    private void setTextWithoutNotify(CharSequence charSequence) {
        removeTextChangedListener(this.mTextWatcher);
        setText(charSequence);
        setSelection(charSequence == null ? 0 : charSequence.length());
        if (charSequence == null) {
            this.mEntryList.clear();
        }
        addTextChangedListener(this.mTextWatcher);
    }

    public boolean hasAtList() {
        return !this.mEntryList.isEmpty();
    }

    public EntryList getAtList() {
        return this.mEntryList;
    }

    public void clearAtList() {
        this.mEntryList.clear();
    }

    public static class EntryList {
        List<Entry> entries = new ArrayList();

        public List<Entry> getEntries() {
            return this.entries;
        }

        public boolean isEmpty() {
            return this.entries.isEmpty();
        }

        public void add(Entry entry) {
            this.entries.add(entry);
        }

        void addAll(List<Entry> list) {
            list.addAll(list);
        }

        void clear() {
            this.entries.clear();
        }

        int[] removeRange(int i, int i2) {
            Iterator<Entry> it = this.entries.iterator();
            int iMin = Integer.MAX_VALUE;
            int iMax = Integer.MIN_VALUE;
            while (it.hasNext()) {
                Entry next = it.next();
                if (next != null && next.inRange(i, i2)) {
                    iMin = Math.min(iMin, next.getStart());
                    iMax = Math.max(iMax, next.getEnd());
                    it.remove();
                }
            }
            return new int[]{iMin, iMax};
        }

        static boolean isRange(int[] iArr) {
            return (iArr == null || iArr.length != 2 || iArr[0] == Integer.MAX_VALUE || iArr[1] == Integer.MIN_VALUE) ? false : true;
        }

        void updateOffset(int i, int i2) {
            for (Entry entry : this.entries) {
                if (entry != null && entry.getEnd() > i) {
                    entry.setOffset(i2);
                }
            }
        }
    }

    public static class Entry {
        private final IFriend friend;
        private final int length;
        private final String name;
        private int start;
        private final String text;

        public Entry(IFriend iFriend, int i) {
            this(iFriend, iFriend.getName(), i);
        }

        public Entry(IFriend iFriend, String str, int i) {
            this.friend = iFriend;
            String str2 = "@" + str + " ";
            this.text = str2;
            this.name = "@" + str;
            this.start = i;
            this.length = str2.length();
        }

        public IFriend getFriend() {
            return this.friend;
        }

        public String getName() {
            return this.name;
        }

        /* JADX INFO: Access modifiers changed from: private */
        public String getText() {
            return this.text;
        }

        public int getLength() {
            return this.length;
        }

        public boolean inRange(int i, int i2) {
            return i >= this.start && i + i2 <= getEnd();
        }

        public void setOffset(int i) {
            this.start += i;
        }

        public int getStart() {
            return this.start;
        }

        public int getEnd() {
            return this.start + this.length;
        }
    }
}
