package com.elex.chatservice.view.emoj;

import android.R;
import android.content.Context;
import android.util.AttributeSet;
import android.view.View;
import android.widget.AdapterView;
import android.widget.GridView;
import android.widget.ListAdapter;
import androidx.viewpager.widget.PagerAdapter;
import androidx.viewpager.widget.ViewPager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.emoj.EmojIcon;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class EmojPagerView extends ViewPager {
    private int bigEmojiconColumns;
    private int bigEmojiconRows;
    private Context context;
    private int emojiconColumns;
    private int emojiconRows;
    private int firstGroupPageSize;
    private List<EmojGroupEntity> groupEntities;
    private int maxPageCount;
    private PagerAdapter pagerAdapter;
    private EmojPagerViewListener pagerViewListener;
    private int previousPagerPosition;
    private List<EmojIcon> totalEmojiconList;
    private List<View> viewpages;

    public interface EmojPagerViewListener {
        void onDeleteImageClicked();

        void onExpressionClicked(EmojIcon emojIcon);

        void onGroupInnerPagePostionChanged(int i, int i2);

        void onGroupMaxPageSizeChanged(int i);

        void onGroupPagePostionChangedTo(int i);

        void onGroupPositionChanged(int i, int i2);

        void onPagerViewInited(int i, int i2);
    }

    public EmojPagerView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.totalEmojiconList = new ArrayList();
        this.emojiconRows = 3;
        this.emojiconColumns = 7;
        this.bigEmojiconRows = 2;
        this.bigEmojiconColumns = 4;
        this.context = context;
    }

    public EmojPagerView(Context context) {
        this(context, null);
    }

    public void init(List<EmojGroupEntity> list, int i, int i2) {
        if (list == null) {
            throw new RuntimeException("emojiconGroupList is null");
        }
        this.groupEntities = list;
        this.emojiconColumns = i;
        this.bigEmojiconColumns = i2;
        this.maxPageCount = 0;
        this.viewpages = new ArrayList();
        for (int i3 = 0; i3 < this.groupEntities.size(); i3++) {
            EmojGroupEntity emojGroupEntity = this.groupEntities.get(i3);
            this.totalEmojiconList.addAll(emojGroupEntity.getDetails());
            List<View> groupGridViews = getGroupGridViews(emojGroupEntity);
            if (i3 == 0) {
                this.firstGroupPageSize = groupGridViews.size();
            }
            this.maxPageCount = Math.max(groupGridViews.size(), this.maxPageCount);
            this.viewpages.addAll(groupGridViews);
        }
        EmojPagerAdapter emojPagerAdapter = new EmojPagerAdapter(this.viewpages);
        this.pagerAdapter = emojPagerAdapter;
        setAdapter(emojPagerAdapter);
        addOnPageChangeListener(new EmojPagerChangeListener());
        EmojPagerViewListener emojPagerViewListener = this.pagerViewListener;
        if (emojPagerViewListener != null) {
            emojPagerViewListener.onPagerViewInited(this.maxPageCount, this.firstGroupPageSize);
        }
    }

    public void setPagerViewListener(EmojPagerViewListener emojPagerViewListener) {
        this.pagerViewListener = emojPagerViewListener;
    }

    public void setGroupPostion(int i) {
        if (getAdapter() == null || i < 0 || i >= this.groupEntities.size()) {
            return;
        }
        int pageSize = 0;
        for (int i2 = 0; i2 < i; i2++) {
            pageSize += getPageSize(this.groupEntities.get(i2));
        }
        setCurrentItem(pageSize);
    }

    public List<View> getGroupGridViews(EmojGroupEntity emojGroupEntity) {
        List<EmojIcon> details = emojGroupEntity.getDetails();
        int i = (this.emojiconColumns * this.emojiconRows) - 1;
        int size = details.size();
        EmojIcon.Type type = emojGroupEntity.getType();
        if (type == EmojIcon.Type.BIG_EMOJ) {
            i = this.bigEmojiconColumns * this.bigEmojiconRows;
        }
        int i2 = size % i == 0 ? size / i : (size / i) + 1;
        ArrayList arrayList = new ArrayList();
        if (i2 == 0) {
            arrayList.add(View.inflate(this.context, R.layout.simple_list_item_1, null));
        } else {
            for (int i3 = 0; i3 < i2; i3++) {
                View viewInflate = View.inflate(this.context, com.elex.chatservice.R.layout.emoj_icon_gridview, null);
                GridView gridView = (GridView) viewInflate.findViewById(com.elex.chatservice.R.id.gridview);
                if (type == EmojIcon.Type.BIG_EMOJ) {
                    gridView.setNumColumns(this.bigEmojiconColumns);
                } else {
                    gridView.setNumColumns(this.emojiconColumns);
                }
                ArrayList arrayList2 = new ArrayList();
                if (i3 != i2 - 1) {
                    arrayList2.addAll(details.subList(i3 * i, (i3 + 1) * i));
                } else {
                    arrayList2.addAll(details.subList(i3 * i, size));
                }
                if (type != EmojIcon.Type.BIG_EMOJ) {
                    EmojIcon emojIcon = new EmojIcon();
                    emojIcon.setEmojiText(EmojUtils.DELETE_KEY);
                    arrayList2.add(emojIcon);
                }
                final EmojGridAdapter emojGridAdapter = new EmojGridAdapter(this.context, 1, arrayList2, type);
                gridView.setAdapter((ListAdapter) emojGridAdapter);
                gridView.setOnItemClickListener(new AdapterView.OnItemClickListener() { // from class: com.elex.chatservice.view.emoj.EmojPagerView.1
                    @Override // android.widget.AdapterView.OnItemClickListener
                    public void onItemClick(AdapterView<?> adapterView, View view, int i4, long j) {
                        EmojIcon item = emojGridAdapter.getItem(i4);
                        if (EmojPagerView.this.pagerViewListener != null) {
                            String emojiText = item.getEmojiText();
                            if (emojiText == null || !emojiText.equals(EmojUtils.DELETE_KEY)) {
                                EmojPagerView.this.pagerViewListener.onExpressionClicked(item);
                            } else {
                                EmojPagerView.this.pagerViewListener.onDeleteImageClicked();
                            }
                        }
                    }
                });
                arrayList.add(viewInflate);
            }
        }
        return arrayList;
    }

    public void addEmojiconGroup(EmojGroupEntity emojGroupEntity, boolean z) {
        int pageSize = getPageSize(emojGroupEntity);
        if (pageSize > this.maxPageCount) {
            this.maxPageCount = pageSize;
            EmojPagerViewListener emojPagerViewListener = this.pagerViewListener;
            if (emojPagerViewListener != null && this.pagerAdapter != null) {
                emojPagerViewListener.onGroupMaxPageSizeChanged(pageSize);
            }
        }
        this.viewpages.addAll(getGroupGridViews(emojGroupEntity));
        PagerAdapter pagerAdapter = this.pagerAdapter;
        if (pagerAdapter == null || !z) {
            return;
        }
        pagerAdapter.notifyDataSetChanged();
    }

    public void removeEmojiconGroup(int i) {
        PagerAdapter pagerAdapter;
        if (i <= this.groupEntities.size() - 1 && (pagerAdapter = this.pagerAdapter) != null) {
            pagerAdapter.notifyDataSetChanged();
        }
    }

    public void clearAllEmojGroup() {
        this.maxPageCount = 0;
        List<View> list = this.viewpages;
        if (list != null) {
            list.clear();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int getPageSize(EmojGroupEntity emojGroupEntity) {
        List<EmojIcon> details = emojGroupEntity.getDetails();
        int i = (this.emojiconColumns * this.emojiconRows) - 1;
        int size = details.size();
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "totalSize", Integer.valueOf(size));
        if (emojGroupEntity.getType() == EmojIcon.Type.BIG_EMOJ) {
            i = this.bigEmojiconRows * this.bigEmojiconColumns;
        }
        int i2 = size % i;
        int i3 = size / i;
        return i2 == 0 ? i3 : i3 + 1;
    }

    private class EmojPagerChangeListener implements ViewPager.OnPageChangeListener {
        @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
        public void onPageScrollStateChanged(int i) {
        }

        @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
        public void onPageScrolled(int i, float f, int i2) {
        }

        private EmojPagerChangeListener() {
        }

        @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
        public void onPageSelected(int i) {
            Iterator it = EmojPagerView.this.groupEntities.iterator();
            int i2 = 0;
            int i3 = 0;
            while (true) {
                if (!it.hasNext()) {
                    break;
                }
                int pageSize = EmojPagerView.this.getPageSize((EmojGroupEntity) it.next());
                int i4 = i2 + pageSize;
                if (i4 <= i) {
                    i3++;
                    i2 = i4;
                } else if (EmojPagerView.this.previousPagerPosition - i2 < 0) {
                    if (EmojPagerView.this.pagerViewListener != null) {
                        EmojPagerView.this.pagerViewListener.onGroupPositionChanged(i3, pageSize);
                        EmojPagerView.this.pagerViewListener.onGroupPagePostionChangedTo(0);
                    }
                } else if (EmojPagerView.this.previousPagerPosition - i2 >= pageSize) {
                    if (EmojPagerView.this.pagerViewListener != null) {
                        EmojPagerView.this.pagerViewListener.onGroupPositionChanged(i3, pageSize);
                        EmojPagerView.this.pagerViewListener.onGroupPagePostionChangedTo(i - i2);
                    }
                } else if (EmojPagerView.this.pagerViewListener != null) {
                    EmojPagerView.this.pagerViewListener.onGroupInnerPagePostionChanged(EmojPagerView.this.previousPagerPosition - i2, i - i2);
                }
            }
            EmojPagerView.this.previousPagerPosition = i;
        }
    }
}
