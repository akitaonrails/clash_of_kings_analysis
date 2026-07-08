package com.elex.chatservice.view;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseExpandableListAdapter;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.ImageView;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ResUtil;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ExpandableListAdapter extends BaseExpandableListAdapter {
    private Context _context;
    private HashMap<String, ArrayList<UserInfo>> _listDataChild;
    private List<String> _listDataHeader;
    public MemberSelectorFragment fragment;
    private LayoutInflater inflater;
    private ArrayList<String> memberUidArray;
    private HashMap<String, Boolean> selectStateMap;

    @Override // android.widget.ExpandableListAdapter
    public long getChildId(int i, int i2) {
        return i2;
    }

    @Override // android.widget.ExpandableListAdapter
    public long getGroupId(int i) {
        return i;
    }

    @Override // android.widget.ExpandableListAdapter
    public boolean hasStableIds() {
        return false;
    }

    @Override // android.widget.ExpandableListAdapter
    public boolean isChildSelectable(int i, int i2) {
        return true;
    }

    public ExpandableListAdapter(Context context, MemberSelectorFragment memberSelectorFragment, List<String> list, HashMap<String, ArrayList<UserInfo>> map, boolean z) {
        this.fragment = null;
        this._context = context;
        this._listDataHeader = list;
        this._listDataChild = map;
        this.inflater = (LayoutInflater) context.getSystemService("layout_inflater");
        this.fragment = memberSelectorFragment;
        ArrayList<String> selectMemberUidArr = UserManager.getInstance().getSelectMemberUidArr();
        this.memberUidArray = selectMemberUidArr;
        if (selectMemberUidArr == null) {
            this.memberUidArray = new ArrayList<>();
        }
        for (int i = 0; i < this.memberUidArray.size(); i++) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "memberUidArray " + i, this.memberUidArray.get(i));
        }
        LogUtil.printVariables(2, LogUtil.TAG_VIEW, "isAllianceMember", Boolean.valueOf(z));
        resetSelectStateMap(z);
    }

    public void setSelectState(String str, Boolean bool) {
        HashMap<String, Boolean> map = this.selectStateMap;
        if (map != null) {
            map.put(str, bool);
        }
    }

    public HashMap<String, Boolean> getSelectStateMap() {
        return this.selectStateMap;
    }

    private void resetSelectStateMap(boolean z) {
        String langByKey;
        ArrayList<String> selctedMemberArr;
        ArrayList<UserInfo> arrayList;
        this.selectStateMap = new HashMap<>();
        int i = 0;
        if (z) {
            ConcurrentHashMap<String, UserInfo> chatRoomMemberInfoMap = UserManager.getInstance().getChatRoomMemberInfoMap();
            if (chatRoomMemberInfoMap != null && chatRoomMemberInfoMap.size() > 0) {
                for (String str : chatRoomMemberInfoMap.keySet()) {
                    if (!str.equals("")) {
                        this.selectStateMap.put(str, Boolean.FALSE);
                    }
                }
            }
            ArrayList<String> arrayList2 = this.memberUidArray;
            if (arrayList2 == null || arrayList2.size() <= 0) {
                return;
            }
            while (i < this.memberUidArray.size()) {
                String str2 = this.memberUidArray.get(i);
                if (this.selectStateMap.containsKey(str2)) {
                    this.selectStateMap.put(str2, Boolean.TRUE);
                }
                i++;
            }
            if (ChatServiceController.isCreateChatRoom || ChatServiceController.isInChatRoom() || UserManager.getInstance().getCurrentMail().opponentUid.equals("") || !this.selectStateMap.containsKey(UserManager.getInstance().getCurrentMail().opponentUid)) {
                return;
            }
            this.selectStateMap.put(UserManager.getInstance().getCurrentMail().opponentUid, Boolean.TRUE);
            return;
        }
        if (ChatServiceController.isFriendEnable) {
            langByKey = LanguageManager.getLangByKey(LanguageKeys.TITLE_FRIEND_LIST);
            if (StringUtils.isEmpty(langByKey)) {
                langByKey = "好友列表";
            }
        } else {
            langByKey = LanguageManager.getLangByKey(LanguageKeys.TIP_SEARCH_RESULT);
            if (StringUtils.isEmpty(langByKey)) {
                langByKey = "搜索结果";
            }
        }
        ArrayList<String> selectMemberUidArr = UserManager.getInstance().getSelectMemberUidArr();
        if (selectMemberUidArr == null) {
            selectMemberUidArr = new ArrayList<>();
        }
        if (this._listDataChild.containsKey(langByKey) && (arrayList = this._listDataChild.get(langByKey)) != null && arrayList.size() > 0) {
            for (int i2 = 0; i2 < arrayList.size(); i2++) {
                UserInfo userInfo = arrayList.get(i2);
                if (userInfo != null) {
                    String str3 = userInfo.uid;
                    if (!str3.equals("")) {
                        if (selectMemberUidArr.contains(str3) || this.fragment.memberUidAdded.contains(str3)) {
                            this.selectStateMap.put(str3, Boolean.TRUE);
                        } else {
                            this.selectStateMap.put(str3, Boolean.FALSE);
                        }
                    }
                }
            }
        }
        if (ChatServiceController.isFriendEnable || (selctedMemberArr = UserManager.getInstance().getSelctedMemberArr(false)) == null || selctedMemberArr.size() <= 0) {
            return;
        }
        while (i < selctedMemberArr.size()) {
            String str4 = selctedMemberArr.get(i);
            if (!str4.equals("")) {
                this.selectStateMap.put(str4, Boolean.TRUE);
            }
            i++;
        }
    }

    @Override // android.widget.ExpandableListAdapter
    public Object getChild(int i, int i2) {
        String str;
        ArrayList<UserInfo> arrayList;
        if (this._listDataHeader.size() <= 0 || i >= this._listDataHeader.size() || this._listDataChild == null || (str = this._listDataHeader.get(i)) == null || str.equals("") || (arrayList = this._listDataChild.get(str)) == null || arrayList.size() <= i2) {
            return null;
        }
        return arrayList.get(i2);
    }

    class OnUserCheckedChangeListener implements CompoundButton.OnCheckedChangeListener {
        private UserHolder mHolder;

        public OnUserCheckedChangeListener(UserHolder userHolder) {
            this.mHolder = userHolder;
        }

        @Override // android.widget.CompoundButton.OnCheckedChangeListener
        public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
            String string = this.mHolder.checkBox.getTag().toString();
            if (string.equals("")) {
                return;
            }
            String[] strArrSplit = string.split(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
            UserInfo userInfo = (UserInfo) ExpandableListAdapter.this.getChild(Integer.parseInt(strArrSplit[0]), Integer.parseInt(strArrSplit[1]));
            if (userInfo == null) {
                return;
            }
            ConcurrentHashMap<String, UserInfo> chatRoomMemberInfoMap = UserManager.getInstance().getChatRoomMemberInfoMap();
            Set<String> setKeySet = (chatRoomMemberInfoMap == null || chatRoomMemberInfoMap.size() <= 0) ? null : chatRoomMemberInfoMap.keySet();
            if (z) {
                if (((Boolean) ExpandableListAdapter.this.selectStateMap.get(userInfo.uid)).booleanValue()) {
                    return;
                }
                ExpandableListAdapter.this.selectStateMap.put(userInfo.uid, Boolean.TRUE);
                MemberSelectorFragment memberSelectorFragment = ExpandableListAdapter.this.fragment;
                if (MemberSelectorFragment.memberTab == 1) {
                    if (!ExpandableListAdapter.this.memberUidArray.contains(userInfo.uid) && !ExpandableListAdapter.this.fragment.memberUidAdded.contains(userInfo.uid)) {
                        ExpandableListAdapter.this.fragment.memberUidAdded.add(userInfo.uid);
                    }
                    if (ExpandableListAdapter.this.fragment.memberUidRemoved.contains(userInfo.uid)) {
                        ExpandableListAdapter.this.fragment.memberUidRemoved.remove(userInfo.uid);
                    }
                } else {
                    MemberSelectorFragment memberSelectorFragment2 = ExpandableListAdapter.this.fragment;
                    if (MemberSelectorFragment.memberTab == 2) {
                        if (setKeySet != null && setKeySet.contains(userInfo.uid)) {
                            if (ExpandableListAdapter.this.fragment.memberUidRemoved.contains(userInfo.uid)) {
                                ExpandableListAdapter.this.fragment.memberUidRemoved.remove(userInfo.uid);
                            }
                        } else if (ExpandableListAdapter.this.fragment.commonMemberUidRemoved.contains(userInfo.uid)) {
                            ExpandableListAdapter.this.fragment.commonMemberUidRemoved.remove(userInfo.uid);
                        }
                        if (!ExpandableListAdapter.this.memberUidArray.contains(userInfo.uid)) {
                            if (setKeySet != null && setKeySet.contains(userInfo.uid)) {
                                if (!ExpandableListAdapter.this.fragment.memberUidAdded.contains(userInfo.uid)) {
                                    ExpandableListAdapter.this.fragment.memberUidAdded.add(userInfo.uid);
                                }
                            } else if (!ExpandableListAdapter.this.fragment.commonMemberUidAdded.contains(userInfo.uid)) {
                                ExpandableListAdapter.this.fragment.commonMemberUidAdded.add(userInfo.uid);
                            }
                        }
                    }
                }
                ExpandableListAdapter.this.fragment.onSelectionChanged();
                return;
            }
            if (((Boolean) ExpandableListAdapter.this.selectStateMap.get(userInfo.uid)).booleanValue()) {
                ExpandableListAdapter.this.selectStateMap.put(userInfo.uid, Boolean.FALSE);
                MemberSelectorFragment memberSelectorFragment3 = ExpandableListAdapter.this.fragment;
                if (MemberSelectorFragment.memberTab == 1) {
                    if (ExpandableListAdapter.this.fragment.memberUidAdded.contains(userInfo.uid)) {
                        ExpandableListAdapter.this.fragment.memberUidAdded.remove(userInfo.uid);
                    }
                    if (ExpandableListAdapter.this.memberUidArray.contains(userInfo.uid) && !ExpandableListAdapter.this.fragment.memberUidRemoved.contains(userInfo.uid)) {
                        ExpandableListAdapter.this.fragment.memberUidRemoved.add(userInfo.uid);
                    }
                } else {
                    MemberSelectorFragment memberSelectorFragment4 = ExpandableListAdapter.this.fragment;
                    if (MemberSelectorFragment.memberTab == 2) {
                        if (setKeySet != null && setKeySet.contains(userInfo.uid)) {
                            if (ExpandableListAdapter.this.fragment.memberUidAdded.contains(userInfo.uid)) {
                                ExpandableListAdapter.this.fragment.memberUidAdded.remove(userInfo.uid);
                            }
                        } else if (ExpandableListAdapter.this.fragment.commonMemberUidAdded.contains(userInfo.uid)) {
                            ExpandableListAdapter.this.fragment.commonMemberUidAdded.remove(userInfo.uid);
                        }
                        if (ExpandableListAdapter.this.memberUidArray.contains(userInfo.uid)) {
                            if (setKeySet != null && setKeySet.contains(userInfo.uid)) {
                                if (!ExpandableListAdapter.this.fragment.memberUidRemoved.contains(userInfo.uid)) {
                                    ExpandableListAdapter.this.fragment.memberUidRemoved.add(userInfo.uid);
                                }
                            } else if (!ExpandableListAdapter.this.fragment.commonMemberUidRemoved.contains(userInfo.uid)) {
                                ExpandableListAdapter.this.fragment.commonMemberUidRemoved.add(userInfo.uid);
                            }
                        }
                    }
                }
                ExpandableListAdapter.this.fragment.onSelectionChanged();
            }
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:38:0x00c9 A[PHI: r10
      0x00c9: PHI (r10v4 java.lang.String) = (r10v3 java.lang.String), (r10v3 java.lang.String), (r10v9 java.lang.String) binds: [B:21:0x0064, B:23:0x0068, B:35:0x00c4] A[DONT_GENERATE, DONT_INLINE]] */
    @Override // android.widget.ExpandableListAdapter
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public android.view.View getChildView(int r8, int r9, boolean r10, android.view.View r11, android.view.ViewGroup r12) {
        /*
            Method dump skipped, instruction units count: 403
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.ExpandableListAdapter.getChildView(int, int, boolean, android.view.View, android.view.ViewGroup):android.view.View");
    }

    @Override // android.widget.ExpandableListAdapter
    public int getChildrenCount(int i) {
        String str;
        ArrayList<UserInfo> arrayList;
        if (this._listDataHeader.size() <= 0 || i >= this._listDataHeader.size() || this._listDataChild == null || (str = this._listDataHeader.get(i)) == null || str.equals("") || (arrayList = this._listDataChild.get(str)) == null) {
            return 0;
        }
        return arrayList.size();
    }

    @Override // android.widget.ExpandableListAdapter
    public Object getGroup(int i) {
        List<String> list = this._listDataHeader;
        if (list != null) {
            return list.get(i);
        }
        return null;
    }

    @Override // android.widget.ExpandableListAdapter
    public int getGroupCount() {
        List<String> list = this._listDataHeader;
        if (list != null) {
            return list.size();
        }
        return 0;
    }

    @Override // android.widget.ExpandableListAdapter
    public View getGroupView(int i, boolean z, View view, ViewGroup viewGroup) {
        if (getGroup(i) == null) {
            return null;
        }
        String str = (String) getGroup(i);
        if (view == null) {
            view = ((LayoutInflater) this._context.getSystemService("layout_inflater")).inflate(ResUtil.getId(this._context, "layout", "list_group"), (ViewGroup) null);
        }
        TextView textView = (TextView) view.findViewById(ResUtil.getId(this._context, "id", "lblListHeader"));
        textView.setTypeface(null, 1);
        textView.setText(str);
        return view;
    }

    public class UserHolder {
        public CheckBox checkBox;
        public ImageView headImage;
        public TextView userName;

        public UserHolder() {
        }

        public void findView(View view) {
            this.headImage = (ImageView) view.findViewById(R.id.headImage);
            this.userName = (TextView) view.findViewById(R.id.lblListItem);
            this.checkBox = (CheckBox) view.findViewById(R.id.checkBox);
            view.setTag(this);
        }
    }
}
