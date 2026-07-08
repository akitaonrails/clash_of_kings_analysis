package com.elex.chatservice.view.emoj;

import com.elex.chatservice.R;
import com.elex.chatservice.view.emoj.EmojIcon;
import java.util.Arrays;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class DefaultEmojDatas {
    public static final String DEFAULT_EMOJ_GROUP_ID = "100";
    private static int[] icons = {R.drawable.emoj15, R.drawable.emoj16, R.drawable.emoj17, R.drawable.emoj18, R.drawable.emoj19};
    private static int[] bigIcons = {R.drawable.emoj15, R.drawable.emoj16, R.drawable.emoj17, R.drawable.emoj18, R.drawable.emoj19};
    private static final EmojGroupEntity DATA = createData();

    private static EmojGroupEntity createData() {
        EmojGroupEntity emojGroupEntity = new EmojGroupEntity();
        EmojIcon[] emojIconArr = new EmojIcon[icons.length];
        int i = 0;
        while (true) {
            int[] iArr = icons;
            if (i < iArr.length) {
                EmojIcon emojIcon = new EmojIcon(iArr[i], "", EmojIcon.Type.BIG_EMOJ);
                emojIconArr[i] = emojIcon;
                emojIcon.setBigIcon(bigIcons[i]);
                emojIconArr[i].setName("");
                emojIconArr[i].setGroupId(DEFAULT_EMOJ_GROUP_ID);
                EmojIcon emojIcon2 = emojIconArr[i];
                StringBuilder sb = new StringBuilder("");
                i++;
                sb.append(i);
                emojIcon2.setId(sb.toString());
            } else {
                emojGroupEntity.setGroupId(DEFAULT_EMOJ_GROUP_ID);
                emojGroupEntity.setDetails(Arrays.asList(emojIconArr));
                emojGroupEntity.setIcon(R.drawable.emoj15);
                emojGroupEntity.setType(EmojIcon.Type.BIG_EMOJ);
                return emojGroupEntity;
            }
        }
    }

    public static EmojIcon getEmoj(String str, String str2) {
        EmojGroupEntity emojGroupEntity;
        int i;
        if (StringUtils.isEmpty(str) || (emojGroupEntity = DATA) == null || StringUtils.isEmpty(emojGroupEntity.getGroupId()) || !emojGroupEntity.getGroupId().equals(str) || emojGroupEntity.getDetails() == null || emojGroupEntity.getDetails().size() == 0 || !StringUtils.isNumeric(str2) || (i = Integer.parseInt(str2)) <= 0 || i > emojGroupEntity.getDetails().size()) {
            return null;
        }
        return emojGroupEntity.getDetails().get(i - 1);
    }

    public static EmojGroupEntity getData() {
        return DATA;
    }
}
