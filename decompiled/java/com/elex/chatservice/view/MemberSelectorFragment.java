package com.elex.chatservice.view;

import android.content.Intent;
import android.os.Bundle;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.widget.Button;
import android.widget.EditText;
import android.widget.ExpandableListView;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.CompatibleApiUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.ActionBarFragment;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MemberSelectorFragment extends ActionBarFragment {
    private static HashMap<String, ArrayList<UserInfo>> friendListDataChild = null;
    private static List<String> friendListDataHeader = null;
    public static int index = 0;
    private static Bundle instanceState = null;
    private static HashMap<String, ArrayList<UserInfo>> listDataChild = null;
    private static List<String> listDataHeader = null;
    public static int memberTab = 1;
    public static String roomName = "";
    private static HashMap<String, ArrayList<UserInfo>> searchListDataChild;
    private static List<String> searchedListDataHeader;
    private Button buttonAlliance;
    private Button buttonSearch;
    private LinearLayout buttonsLinearLayout;
    private EditText chatroom_input;
    private TextView chatroom_name;
    private LinearLayout chatroom_name_layout;
    private Button cs__cancelBtn;
    private Button cs__okBtn;
    private Button cs__quitBtn;
    private ExpandableListView expListView;
    private ExpandableListView friendListView;
    private ExpandableListAdapter friendListViewAdapter;
    private LinearLayout headerRelativeLayout;
    private ExpandableListAdapter listAdapter;
    private Button search_btn;
    private TextView search_name;
    private EditText search_name_input;
    private LinearLayout search_name_layout;
    private ExpandableListView selectedListView;
    private ExpandableListAdapter selectedListViewAdapter;
    public ArrayList<String> memberUidAdded = null;
    public ArrayList<String> memberUidRemoved = null;
    public ArrayList<String> commonMemberUidAdded = null;
    public ArrayList<String> commonMemberUidRemoved = null;

    public boolean handleBackPressed() {
        return false;
    }

    public MemberSelectorFragment() {
        resetMemberData();
    }

    @Override // androidx.fragment.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    public void saveState() {
        instanceState = new Bundle();
    }

    @Override // androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.activity = (MemberSelectorActivity) getActivity();
        return layoutInflater.inflate(ResUtil.getId(this, "layout", "cs__member_selector_fragment"), viewGroup, false);
    }

    public void notifyDataSetChanged() {
        ExpandableListView expandableListView;
        ExpandableListView expandableListView2;
        ExpandableListView expandableListView3;
        int i = 0;
        boolean z = (!(ChatServiceController.isFriendEnable || (expandableListView3 = this.selectedListView) == null || expandableListView3.getVisibility() != 8) || (ChatServiceController.isFriendEnable && (expandableListView = this.friendListView) != null && expandableListView.getVisibility() == 8)) && (expandableListView2 = this.expListView) != null && expandableListView2.getVisibility() == 0;
        try {
            ExpandableListAdapter expandableListAdapter = this.listAdapter;
            if (expandableListAdapter != null && z) {
                expandableListAdapter.notifyDataSetChanged();
                return;
            }
            if (this.selectedListViewAdapter != null && !ChatServiceController.isFriendEnable && !z) {
                this.selectedListViewAdapter.notifyDataSetChanged();
                while (i < searchedListDataHeader.size()) {
                    this.selectedListView.expandGroup(i);
                    i++;
                }
                return;
            }
            if (this.friendListViewAdapter == null || !ChatServiceController.isFriendEnable || z) {
                return;
            }
            this.friendListViewAdapter.notifyDataSetChanged();
            while (i < friendListDataHeader.size()) {
                this.friendListView.expandGroup(i);
                i++;
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    private ArrayList<String> sortRank() {
        ArrayList<String> arrayList = new ArrayList<>();
        HashMap<String, Integer> rankMap = UserManager.getInstance().getRankMap();
        if (rankMap == null) {
            return arrayList;
        }
        Set<String> setKeySet = rankMap.keySet();
        String[] strArr = new String[5];
        strArr[0] = "";
        strArr[1] = "";
        strArr[2] = "";
        strArr[3] = "";
        strArr[4] = "";
        for (int i = 5; i > 0; i--) {
            String rankLang = UserManager.getInstance().getRankLang(i);
            if (setKeySet.contains(rankLang)) {
                strArr[i - 1] = rankLang;
            }
        }
        for (int i2 = 4; i2 >= 0; i2--) {
            if (!strArr[i2].equals("")) {
                arrayList.add(strArr[i2]);
            }
        }
        return arrayList;
    }

    private void prepareListData() {
        HashMap<String, ArrayList<UserInfo>> mapDealAccountDestoryUser = dealAccountDestoryUser(UserManager.getInstance().getChatRoomMemberMap());
        if (mapDealAccountDestoryUser == null) {
            return;
        }
        listDataHeader = sortRank();
        listDataChild = mapDealAccountDestoryUser;
    }

    private void prepareJoinedListData() {
        searchedListDataHeader = new ArrayList();
        searchListDataChild = new HashMap<>();
        ArrayList<String> selctedMemberArr = UserManager.getInstance().getSelctedMemberArr(false);
        if (selctedMemberArr == null || selctedMemberArr.size() <= 0) {
            return;
        }
        String langByKey = LanguageManager.getLangByKey(LanguageKeys.TIP_SELECTED_MEMBER);
        if (langByKey.trim().equals("")) {
            langByKey = "已加入";
        }
        searchedListDataHeader.add(langByKey);
        searchListDataChild = dealAccountDestoryUser(UserManager.getInstance().getJoinedMemberMap(langByKey, selctedMemberArr));
    }

    private void prepareFriendListData() {
        friendListDataHeader = new ArrayList();
        friendListDataChild = new HashMap<>();
        ArrayList<String> friendMemberArr = UserManager.getInstance().getFriendMemberArr();
        if (friendMemberArr == null || friendMemberArr.size() <= 0) {
            return;
        }
        String langByKey = LanguageManager.getLangByKey(LanguageKeys.TITLE_FRIEND_LIST);
        if (langByKey.trim().equals("")) {
            langByKey = "Friend List";
        }
        friendListDataHeader.add(langByKey);
        friendListDataChild = dealAccountDestoryUser(UserManager.getInstance().getFriendMemberMap(langByKey, friendMemberArr));
    }

    private HashMap<String, ArrayList<UserInfo>> dealAccountDestoryUser(HashMap<String, ArrayList<UserInfo>> map) {
        if (map == null || map.isEmpty()) {
            return new HashMap<>();
        }
        HashMap<String, ArrayList<UserInfo>> map2 = new HashMap<>();
        for (Map.Entry<String, ArrayList<UserInfo>> entry : map.entrySet()) {
            ArrayList<UserInfo> value = entry.getValue();
            if (value != null && !value.isEmpty()) {
                ArrayList<UserInfo> arrayList = new ArrayList<>();
                for (UserInfo userInfo : value) {
                    if (userInfo == null || !userInfo.isAccountDestroy()) {
                        arrayList.add(userInfo);
                    }
                }
                if (!arrayList.isEmpty()) {
                    map2.put(entry.getKey(), arrayList);
                }
            }
        }
        return map2;
    }

    public void refreshSearchListData(ArrayList<UserInfo> arrayList) {
        if (arrayList == null) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "size", Integer.valueOf(arrayList.size()));
        String langByKey = LanguageManager.getLangByKey(LanguageKeys.TIP_SEARCH_RESULT);
        if (langByKey.trim().equals("")) {
            langByKey = "搜索结果";
        }
        if (arrayList.size() > 0) {
            if (!searchedListDataHeader.contains(langByKey)) {
                searchedListDataHeader.add(langByKey);
            }
            if (searchListDataChild.containsKey(langByKey)) {
                searchListDataChild.remove(langByKey);
            }
            searchListDataChild.put(langByKey, arrayList);
        } else {
            if (searchedListDataHeader.contains(langByKey)) {
                searchedListDataHeader.remove(langByKey);
            }
            if (searchListDataChild.containsKey(langByKey)) {
                searchListDataChild.remove(langByKey);
            }
        }
        ExpandableListAdapter expandableListAdapter = new ExpandableListAdapter(this.activity, this, searchedListDataHeader, searchListDataChild, false);
        this.selectedListViewAdapter = expandableListAdapter;
        this.selectedListView.setAdapter(expandableListAdapter);
        this.selectedListViewAdapter.fragment = this;
        notifyDataSetChanged();
        ArrayList<String> arrayList2 = this.commonMemberUidAdded;
        if (arrayList2 != null) {
            arrayList2.clear();
        }
        ArrayList<String> arrayList3 = this.commonMemberUidRemoved;
        if (arrayList3 != null) {
            arrayList3.clear();
        }
        onSelectionChanged();
    }

    /* JADX WARN: Removed duplicated region for block: B:13:0x002f  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void onSelectionChanged() {
        /*
            Method dump skipped, instruction units count: 285
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.MemberSelectorFragment.onSelectionChanged():void");
    }

    private void refreshSelectedState() {
        ExpandableListAdapter expandableListAdapter;
        ConcurrentHashMap<String, UserInfo> chatRoomMemberInfoMap = UserManager.getInstance().getChatRoomMemberInfoMap();
        HashMap<String, Boolean> selectStateMap = null;
        Set<String> setKeySet = (chatRoomMemberInfoMap == null || chatRoomMemberInfoMap.size() <= 0) ? null : chatRoomMemberInfoMap.keySet();
        ArrayList<String> selectMemberUidArr = UserManager.getInstance().getSelectMemberUidArr();
        if (selectMemberUidArr == null) {
            selectMemberUidArr = new ArrayList<>();
        }
        if (setKeySet == null) {
            return;
        }
        int i = memberTab;
        if (i == 1 && (expandableListAdapter = this.listAdapter) != null) {
            selectStateMap = expandableListAdapter.getSelectStateMap();
        } else if (i == 2) {
            if (ChatServiceController.isFriendEnable) {
                selectStateMap = this.friendListViewAdapter.getSelectStateMap();
            } else {
                selectStateMap = this.selectedListViewAdapter.getSelectStateMap();
            }
        }
        int i2 = 0;
        if (selectStateMap != null) {
            int i3 = 0;
            for (int i4 = 0; i4 < this.memberUidAdded.size(); i4++) {
                String str = this.memberUidAdded.get(i4);
                if (!str.equals("") && selectStateMap.containsKey(str) && !selectStateMap.get(str).booleanValue()) {
                    selectStateMap.put(str, Boolean.TRUE);
                    i3 = 1;
                }
            }
            while (i2 < this.memberUidRemoved.size()) {
                String str2 = this.memberUidRemoved.get(i2);
                if (!str2.equals("") && selectStateMap.containsKey(str2) && selectStateMap.get(str2).booleanValue()) {
                    selectStateMap.put(str2, Boolean.FALSE);
                    i3 = 1;
                }
                i2++;
            }
            Set<String> setKeySet2 = selectStateMap.keySet();
            if (setKeySet2 != null && setKeySet2.size() > 0) {
                for (String str3 : setKeySet2) {
                    if (!str3.equals("")) {
                        if (!this.memberUidAdded.contains(str3) && !this.commonMemberUidAdded.contains(str3) && !selectMemberUidArr.contains(str3) && selectStateMap.get(str3).booleanValue()) {
                            selectStateMap.put(str3, Boolean.FALSE);
                        } else if (!this.memberUidRemoved.contains(str3) && !this.commonMemberUidRemoved.contains(str3) && selectMemberUidArr.contains(str3) && !selectStateMap.get(str3).booleanValue()) {
                            selectStateMap.put(str3, Boolean.TRUE);
                        }
                        i3 = 1;
                    }
                }
            }
            i2 = i3;
        }
        if (i2 != 0) {
            notifyDataSetChanged();
        }
    }

    private int getSelectionCount() {
        Iterator<Map.Entry<String, ArrayList<UserInfo>>> it = listDataChild.entrySet().iterator();
        int i = 0;
        while (it.hasNext()) {
            ArrayList<UserInfo> value = it.next().getValue();
            for (int i2 = 0; i2 < value.size(); i2++) {
                if (value.get(i2).isSelected) {
                    i++;
                }
            }
        }
        return i;
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.headerRelativeLayout = (LinearLayout) view.findViewById(R.id.headerRelativeLayout);
        this.expListView = (ExpandableListView) view.findViewById(ResUtil.getId(this.activity, "id", "cs__myExpandableListView"));
        prepareListData();
        ExpandableListAdapter expandableListAdapter = new ExpandableListAdapter(this.activity, this, listDataHeader, listDataChild, true);
        this.listAdapter = expandableListAdapter;
        this.expListView.setAdapter(expandableListAdapter);
        for (int i = 0; i < 5; i++) {
            this.expListView.expandGroup(i);
        }
        this.selectedListView = (ExpandableListView) view.findViewById(R.id.cs__selectedListView);
        prepareJoinedListData();
        ExpandableListAdapter expandableListAdapter2 = new ExpandableListAdapter(this.activity, this, searchedListDataHeader, searchListDataChild, false);
        this.selectedListViewAdapter = expandableListAdapter2;
        this.selectedListView.setAdapter(expandableListAdapter2);
        for (int i2 = 0; i2 < searchedListDataHeader.size(); i2++) {
            this.selectedListView.expandGroup(i2);
        }
        this.friendListView = (ExpandableListView) view.findViewById(R.id.cs__friendListView);
        prepareFriendListData();
        ExpandableListAdapter expandableListAdapter3 = new ExpandableListAdapter(this.activity, this, friendListDataHeader, friendListDataChild, false);
        this.friendListViewAdapter = expandableListAdapter3;
        this.friendListView.setAdapter(expandableListAdapter3);
        for (int i3 = 0; i3 < friendListDataHeader.size(); i3++) {
            this.friendListView.expandGroup(i3);
        }
        this.expListView.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                MemberSelectorFragment.this.hideSoftKeyBoard();
                return false;
            }
        });
        this.selectedListView.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.2
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                MemberSelectorFragment.this.hideSoftKeyBoard();
                return false;
            }
        });
        this.expListView.setVisibility(0);
        this.selectedListView.setVisibility(8);
        this.friendListView.setVisibility(8);
        this.fragmentLayout.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.3
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                MemberSelectorFragment.this.hideSoftKeyBoard();
                return false;
            }
        });
        Button button = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "cs__cancelBtn"));
        this.cs__cancelBtn = button;
        button.setText(LanguageManager.getLangByKey("cancel_btn_label"));
        this.cs__cancelBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                MemberSelectorFragment.this.hideSoftKeyBoard();
                if (ChatServiceController.isCreateChatRoom) {
                    MemberSelectorFragment.this.activity.exitActivity();
                } else {
                    MemberSelectorFragment.this.activity.exitActivity();
                }
            }
        });
        Button button2 = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "cs__okBtn"));
        this.cs__okBtn = button2;
        button2.setText(LanguageManager.getLangByKey("confirm"));
        this.cs__okBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                MemberSelectorFragment.this.onConfirm();
                if (ChatServiceController.isCreateChatRoom) {
                    LogUtil.trackAction("confim_mail_receiver");
                }
            }
        });
        Button button3 = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "cs__quitBtn"));
        this.cs__quitBtn = button3;
        button3.setText(LanguageManager.getLangByKey("105344"));
        this.cs__quitBtn.setVisibility(ChatServiceController.isCreateChatRoom ? 8 : 0);
        this.cs__quitBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                MenuController.quitChatRoomConfirm(MemberSelectorFragment.this.activity, LanguageManager.getLangByKey("105350"));
            }
        });
        this.chatroom_name_layout = (LinearLayout) view.findViewById(ResUtil.getId(this.activity, "id", "chatroom_name_layout"));
        EditText editText = (EditText) view.findViewById(ResUtil.getId(this.activity, "id", "chatroom_input"));
        this.chatroom_input = editText;
        editText.setOnEditorActionListener(new TextView.OnEditorActionListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.7
            @Override // android.widget.TextView.OnEditorActionListener
            public boolean onEditorAction(TextView textView, int i4, KeyEvent keyEvent) {
                return keyEvent != null && keyEvent.getKeyCode() == 66;
            }
        });
        TextView textView = (TextView) view.findViewById(R.id.chatroom_name);
        this.chatroom_name = textView;
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_MODIFY_CHATROOM_NAME));
        LinearLayout linearLayout = (LinearLayout) view.findViewById(R.id.search_name_layout);
        this.search_name_layout = linearLayout;
        linearLayout.setVisibility(8);
        Button button4 = (Button) view.findViewById(R.id.buttonAlliance);
        this.buttonAlliance = button4;
        button4.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_ALLIANCE));
        this.buttonSearch = (Button) view.findViewById(R.id.buttonSearch);
        if (ChatServiceController.isFriendEnable) {
            this.buttonSearch.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_FRIEND));
        } else {
            this.buttonSearch.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_SEARCH));
        }
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonAlliance, true);
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonSearch, false);
        this.buttonAlliance.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.8
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                MemberSelectorFragment.this.showAlliancePage();
            }
        });
        this.buttonSearch.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.9
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                MemberSelectorFragment.this.showFriendPage();
            }
        });
        TextView textView2 = (TextView) view.findViewById(R.id.search_name);
        this.search_name = textView2;
        textView2.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_SEARCH));
        EditText editText2 = (EditText) view.findViewById(R.id.search_name_input);
        this.search_name_input = editText2;
        editText2.setOnEditorActionListener(new TextView.OnEditorActionListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.10
            @Override // android.widget.TextView.OnEditorActionListener
            public boolean onEditorAction(TextView textView3, int i4, KeyEvent keyEvent) {
                return keyEvent.getKeyCode() == 66;
            }
        });
        Button button5 = (Button) view.findViewById(R.id.search_btn);
        this.search_btn = button5;
        button5.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_SEARCH));
        this.search_btn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.11
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                MemberSelectorFragment.this.hideSoftKeyBoard();
                String string = MemberSelectorFragment.this.search_name_input.getText().toString();
                if (string.trim().equals("")) {
                    return;
                }
                JniController.getInstance().excuteJNIVoidMethod("searchPlayer", new Object[]{string.trim()});
            }
        });
        this.buttonsLinearLayout = (LinearLayout) view.findViewById(R.id.buttonsLinearLayout);
        this.fragmentLayout.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.MemberSelectorFragment.12
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                MemberSelectorFragment.this.adjustHeight();
            }
        });
        memberTab = 1;
        onSelectionChanged();
        ((MemberSelectorActivity) getActivity()).fragment = this;
    }

    @Override // androidx.fragment.app.Fragment
    public void onStop() {
        super.onStop();
        resetMemberData();
    }

    public void resetMemberData() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, new Object[0]);
        this.memberUidAdded = new ArrayList<>();
        if (!ChatServiceController.isCreateChatRoom && !ChatServiceController.isInChatRoom() && !UserManager.getInstance().getCurrentMail().opponentUid.equals("")) {
            this.memberUidAdded.add(UserManager.getInstance().getCurrentMail().opponentUid);
        }
        this.memberUidRemoved = new ArrayList<>();
        this.commonMemberUidAdded = new ArrayList<>();
        this.commonMemberUidRemoved = new ArrayList<>();
    }

    public void onBackButtonClick() {
        hideSoftKeyBoard();
    }

    public void adjustHeight() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            this.adjustSizeCompleted = true;
            return;
        }
        if (this.buttonSearch.getWidth() == 0 || this.adjustSizeCompleted || ConfigManager.scaleRatio == 0.0d || ConfigManager.scaleRatioButton == 0.0d) {
            return;
        }
        RelativeLayout.LayoutParams layoutParams = (RelativeLayout.LayoutParams) this.buttonsLinearLayout.getLayoutParams();
        layoutParams.height = (int) (ConfigManager.scaleRatioButton * 88.0d);
        this.buttonsLinearLayout.setLayoutParams(layoutParams);
        LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) this.buttonSearch.getLayoutParams();
        layoutParams2.height = (int) (ConfigManager.scaleRatioButton * 79.0d);
        this.buttonSearch.setLayoutParams(layoutParams2);
        LinearLayout.LayoutParams layoutParams3 = (LinearLayout.LayoutParams) this.buttonAlliance.getLayoutParams();
        layoutParams3.height = (int) (ConfigManager.scaleRatioButton * 79.0d);
        this.buttonAlliance.setLayoutParams(layoutParams3);
        ScaleUtil.adjustTextSize(this.buttonSearch, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.buttonAlliance, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.search_btn, ConfigManager.scaleRatio);
        this.adjustSizeCompleted = true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showAlliancePage() {
        showPage(true);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showFriendPage() {
        showPage(false);
    }

    private void showPage(boolean z) {
        hideSoftKeyBoard();
        if (ChatServiceController.isFriendEnable) {
            this.friendListView.setVisibility(z ? 8 : 0);
            this.selectedListView.setVisibility(8);
            this.chatroom_name_layout.setVisibility(0);
            this.search_name_layout.setVisibility(8);
        } else {
            this.friendListView.setVisibility(8);
            if (z) {
                this.chatroom_name_layout.setVisibility(0);
                this.search_name_layout.setVisibility(8);
                this.selectedListView.setVisibility(8);
            } else {
                this.chatroom_name_layout.setVisibility(8);
                this.headerRelativeLayout.setVisibility(0);
                this.search_name_layout.setVisibility(8);
                this.selectedListView.setVisibility(0);
            }
        }
        this.expListView.setVisibility(z ? 0 : 8);
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonAlliance, z);
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonSearch, !z);
        memberTab = z ? 1 : 2;
        onSelectionChanged();
        refreshSelectedState();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onConfirm() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "memberUidAdded.size()", Integer.valueOf(this.memberUidAdded.size()), "commonMemberUidAdded.size()", Integer.valueOf(this.commonMemberUidAdded.size()));
        roomName = this.chatroom_input.getText().toString().trim();
        hideSoftKeyBoard();
        if (ChatServiceController.isCreateChatRoom) {
            createChatroom();
        } else {
            if (!StringUtils.isNotEmpty(UserManager.getInstance().getCurrentMail().opponentUid)) {
                LogUtil.printVariablesWithFuctionName(5, LogUtil.TAG_VIEW, "condition error");
                LogUtil.trackMessage("MemberSelectorFragment.onConfirm() condition error");
                this.activity.exitActivity();
                return;
            }
            modifyChatroom();
        }
    }

    private void createChatroom() {
        String langByKey;
        if (this.memberUidAdded.size() > 0 || this.commonMemberUidAdded.size() > 0) {
            ArrayList<String> arrayList = new ArrayList<>();
            arrayList.addAll(this.memberUidAdded);
            arrayList.addAll(this.commonMemberUidAdded);
            if (arrayList.size() > 1) {
                if (!LanguageManager.getLangByKey(LanguageKeys.TIP_CHATROOM_INVITE).equals("")) {
                    langByKey = LanguageManager.getLangByKey(LanguageKeys.TIP_CHATROOM_INVITE, UserManager.getInstance().createNameStr(arrayList));
                } else {
                    langByKey = "是否邀请" + UserManager.getInstance().createNameStr(arrayList);
                }
                MenuController.showInviteChatRoomMemberConfirm(this.activity, langByKey, arrayList);
                return;
            }
            if (ChatServiceController.isNewMailListEnable) {
                ChatServiceController.isCreateChatRoom = true;
                Intent intent = new Intent();
                intent.putExtra("roomName", roomName);
                intent.putExtra("uidStr", UserManager.getInstance().createUidStr(arrayList));
                intent.putExtra("nameStr", UserManager.getInstance().createNameStr(arrayList));
                this.activity.setResult(-1, intent);
                this.activity.exitActivity();
                return;
            }
            JniController.getInstance().excuteJNIVoidMethod("selectChatRoomMember", new Object[]{roomName, UserManager.getInstance().createNameStr(arrayList), UserManager.getInstance().createUidStr(arrayList)});
            this.activity.exitActivity();
        }
    }

    private void modifyChatroom() {
        String langByKey;
        ArrayList<String> arrayList = new ArrayList<>();
        ArrayList<String> arrayList2 = new ArrayList<>();
        String str = "";
        if (this.memberUidAdded.size() > 0 || this.commonMemberUidAdded.size() > 0) {
            arrayList.addAll(this.memberUidAdded);
            arrayList.addAll(this.commonMemberUidAdded);
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "uidAdded.size()", Integer.valueOf(arrayList.size()));
            langByKey = arrayList.size() > 0 ? LanguageManager.getLangByKey(LanguageKeys.TIP_CHATROOM_INVITE, UserManager.getInstance().createNameStr(arrayList)) : "";
            if (!ChatServiceController.isInChatRoom()) {
                MenuController.showCreateChatRoomConfirm(this.activity, langByKey, arrayList);
                return;
            }
        } else {
            langByKey = "";
        }
        if (this.memberUidRemoved.size() > 0 || this.commonMemberUidRemoved.size() > 0) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "memberUidRemoved.size()", Integer.valueOf(this.memberUidRemoved.size()), "commonMemberUidRemoved.size()", Integer.valueOf(this.commonMemberUidRemoved.size()));
            arrayList2.addAll(this.memberUidRemoved);
            arrayList2.addAll(this.commonMemberUidRemoved);
            if (arrayList2.size() > 0) {
                langByKey = appendStr(langByKey, LanguageManager.getLangByKey(LanguageKeys.TIP_CHATROOM_KICK, UserManager.getInstance().createNameStr(arrayList2)));
            }
        }
        if (!roomName.equals("") && UserManager.getInstance().getCurrentMail().opponentName != null && !UserManager.getInstance().getCurrentMail().opponentName.equals(roomName)) {
            str = roomName;
            langByKey = appendStr(langByKey, LanguageManager.getLangByKey(LanguageKeys.TIP_CHATROOM_MODIFYNAME, str));
        }
        if (arrayList.size() > 0 || arrayList2.size() > 0 || StringUtils.isNotEmpty(str)) {
            MenuController.showChatRoomManagerConfirm(this.activity, langByKey, arrayList, arrayList2, str);
        }
    }

    private String appendStr(String str, String str2) {
        StringBuilder sb = new StringBuilder();
        sb.append(str);
        sb.append(StringUtils.isNotEmpty(str) ? "\n" : "");
        sb.append(str2);
        return sb.toString();
    }
}
