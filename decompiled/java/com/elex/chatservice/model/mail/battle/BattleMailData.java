package com.elex.chatservice.model.mail.battle;

import com.alibaba.fastjson.annotation.JSONField;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.model.shareExtra.ShareMsgExtra;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class BattleMailData extends MailData {
    private static final int DRAW = 1;
    private static final int LOOSE = 2;
    private static final int WIN = 0;
    private Content attualContent;
    private String contentsJson;
    private BattleMailContents detail;
    private List<BattleMailContents> knight;
    private ShareMsgExtra shareExtra;
    private int totalNum;
    private int unread;

    public BattleMailContents getDetail() {
        return this.detail;
    }

    public void setDetail(BattleMailContents battleMailContents) {
        this.detail = battleMailContents;
    }

    public Content getAttualContent() {
        return this.attualContent;
    }

    public void setAttualContent(Content content) {
        this.attualContent = content;
    }

    public List<BattleMailContents> getKnight() {
        return this.knight;
    }

    public void setKnight(List<BattleMailContents> list) {
        this.knight = list;
    }

    public int getUnread() {
        return this.unread;
    }

    public void setUnread(int i) {
        this.unread = i;
    }

    public int getTotalNum() {
        return this.totalNum;
    }

    public void setTotalNum(int i) {
        this.totalNum = i;
    }

    public String getContentsJson() {
        return this.contentsJson;
    }

    public void setContentsJson(String str) {
        this.contentsJson = str;
    }

    /* JADX WARN: Removed duplicated region for block: B:121:0x0339  */
    /* JADX WARN: Removed duplicated region for block: B:130:0x0363  */
    /* JADX WARN: Removed duplicated region for block: B:139:0x0381  */
    /* JADX WARN: Removed duplicated region for block: B:143:0x0399 A[Catch: Exception -> 0x08bb, TryCatch #0 {Exception -> 0x08bb, blocks: (B:4:0x001e, B:7:0x002f, B:9:0x003e, B:11:0x004f, B:13:0x0057, B:15:0x0063, B:17:0x0073, B:25:0x00b6, B:27:0x00be, B:29:0x00ca, B:31:0x00df, B:33:0x00e9, B:36:0x00f6, B:38:0x010a, B:41:0x011b, B:43:0x012d, B:46:0x0138, B:52:0x0145, B:55:0x014a, B:57:0x0169, B:59:0x0175, B:61:0x0185, B:68:0x01b0, B:71:0x01be, B:73:0x01ca, B:75:0x01d4, B:77:0x01f1, B:78:0x0202, B:79:0x0226, B:81:0x022e, B:84:0x023b, B:86:0x0247, B:88:0x0250, B:90:0x025a, B:91:0x0262, B:93:0x0268, B:97:0x0278, B:99:0x0288, B:101:0x0298, B:103:0x02a4, B:105:0x02ac, B:107:0x02bc, B:109:0x02c8, B:111:0x02d0, B:113:0x02e0, B:119:0x0331, B:122:0x033a, B:124:0x0346, B:126:0x0358, B:131:0x0364, B:133:0x036a, B:136:0x0371, B:140:0x0383, B:177:0x0406, B:185:0x0416, B:186:0x041e, B:188:0x042e, B:190:0x0434, B:192:0x0448, B:198:0x0481, B:213:0x04a6, B:346:0x088b, B:348:0x089a, B:221:0x0501, B:223:0x050a, B:224:0x0529, B:225:0x0548, B:228:0x0558, B:231:0x0577, B:251:0x05aa, B:270:0x066a, B:253:0x05af, B:254:0x05bd, B:255:0x05cb, B:256:0x05d9, B:257:0x05e7, B:258:0x05f5, B:259:0x0602, B:260:0x060f, B:261:0x061c, B:262:0x0629, B:263:0x0636, B:265:0x0645, B:266:0x064e, B:268:0x0659, B:269:0x0662, B:232:0x0580, B:229:0x0567, B:284:0x0696, B:292:0x06f1, B:294:0x06fa, B:295:0x0719, B:296:0x0734, B:298:0x0740, B:302:0x0761, B:304:0x0772, B:327:0x07cb, B:329:0x07d0, B:330:0x07de, B:331:0x07ec, B:332:0x07fa, B:333:0x0808, B:334:0x0816, B:335:0x0823, B:336:0x0830, B:337:0x083d, B:338:0x084a, B:339:0x0857, B:341:0x0866, B:342:0x086f, B:344:0x087a, B:345:0x0883, B:303:0x076a, B:306:0x0786, B:308:0x0795, B:307:0x078f, B:299:0x074f, B:193:0x044d, B:194:0x0452, B:196:0x045a, B:197:0x046d, B:187:0x0426, B:141:0x038d, B:143:0x0399, B:151:0x03b0, B:152:0x03ba, B:158:0x03c7, B:159:0x03d1, B:166:0x03e0, B:167:0x03ea, B:174:0x03f8, B:175:0x0402, B:129:0x0360, B:115:0x02f6, B:117:0x0302, B:62:0x0190, B:64:0x0198, B:66:0x01a4, B:50:0x0141, B:39:0x0110, B:40:0x0116, B:30:0x00da, B:18:0x0088, B:20:0x0090, B:22:0x009c, B:24:0x00b1, B:23:0x00ac, B:10:0x004a), top: B:353:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:187:0x0426 A[Catch: Exception -> 0x08bb, TryCatch #0 {Exception -> 0x08bb, blocks: (B:4:0x001e, B:7:0x002f, B:9:0x003e, B:11:0x004f, B:13:0x0057, B:15:0x0063, B:17:0x0073, B:25:0x00b6, B:27:0x00be, B:29:0x00ca, B:31:0x00df, B:33:0x00e9, B:36:0x00f6, B:38:0x010a, B:41:0x011b, B:43:0x012d, B:46:0x0138, B:52:0x0145, B:55:0x014a, B:57:0x0169, B:59:0x0175, B:61:0x0185, B:68:0x01b0, B:71:0x01be, B:73:0x01ca, B:75:0x01d4, B:77:0x01f1, B:78:0x0202, B:79:0x0226, B:81:0x022e, B:84:0x023b, B:86:0x0247, B:88:0x0250, B:90:0x025a, B:91:0x0262, B:93:0x0268, B:97:0x0278, B:99:0x0288, B:101:0x0298, B:103:0x02a4, B:105:0x02ac, B:107:0x02bc, B:109:0x02c8, B:111:0x02d0, B:113:0x02e0, B:119:0x0331, B:122:0x033a, B:124:0x0346, B:126:0x0358, B:131:0x0364, B:133:0x036a, B:136:0x0371, B:140:0x0383, B:177:0x0406, B:185:0x0416, B:186:0x041e, B:188:0x042e, B:190:0x0434, B:192:0x0448, B:198:0x0481, B:213:0x04a6, B:346:0x088b, B:348:0x089a, B:221:0x0501, B:223:0x050a, B:224:0x0529, B:225:0x0548, B:228:0x0558, B:231:0x0577, B:251:0x05aa, B:270:0x066a, B:253:0x05af, B:254:0x05bd, B:255:0x05cb, B:256:0x05d9, B:257:0x05e7, B:258:0x05f5, B:259:0x0602, B:260:0x060f, B:261:0x061c, B:262:0x0629, B:263:0x0636, B:265:0x0645, B:266:0x064e, B:268:0x0659, B:269:0x0662, B:232:0x0580, B:229:0x0567, B:284:0x0696, B:292:0x06f1, B:294:0x06fa, B:295:0x0719, B:296:0x0734, B:298:0x0740, B:302:0x0761, B:304:0x0772, B:327:0x07cb, B:329:0x07d0, B:330:0x07de, B:331:0x07ec, B:332:0x07fa, B:333:0x0808, B:334:0x0816, B:335:0x0823, B:336:0x0830, B:337:0x083d, B:338:0x084a, B:339:0x0857, B:341:0x0866, B:342:0x086f, B:344:0x087a, B:345:0x0883, B:303:0x076a, B:306:0x0786, B:308:0x0795, B:307:0x078f, B:299:0x074f, B:193:0x044d, B:194:0x0452, B:196:0x045a, B:197:0x046d, B:187:0x0426, B:141:0x038d, B:143:0x0399, B:151:0x03b0, B:152:0x03ba, B:158:0x03c7, B:159:0x03d1, B:166:0x03e0, B:167:0x03ea, B:174:0x03f8, B:175:0x0402, B:129:0x0360, B:115:0x02f6, B:117:0x0302, B:62:0x0190, B:64:0x0198, B:66:0x01a4, B:50:0x0141, B:39:0x0110, B:40:0x0116, B:30:0x00da, B:18:0x0088, B:20:0x0090, B:22:0x009c, B:24:0x00b1, B:23:0x00ac, B:10:0x004a), top: B:353:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:190:0x0434 A[Catch: Exception -> 0x08bb, TryCatch #0 {Exception -> 0x08bb, blocks: (B:4:0x001e, B:7:0x002f, B:9:0x003e, B:11:0x004f, B:13:0x0057, B:15:0x0063, B:17:0x0073, B:25:0x00b6, B:27:0x00be, B:29:0x00ca, B:31:0x00df, B:33:0x00e9, B:36:0x00f6, B:38:0x010a, B:41:0x011b, B:43:0x012d, B:46:0x0138, B:52:0x0145, B:55:0x014a, B:57:0x0169, B:59:0x0175, B:61:0x0185, B:68:0x01b0, B:71:0x01be, B:73:0x01ca, B:75:0x01d4, B:77:0x01f1, B:78:0x0202, B:79:0x0226, B:81:0x022e, B:84:0x023b, B:86:0x0247, B:88:0x0250, B:90:0x025a, B:91:0x0262, B:93:0x0268, B:97:0x0278, B:99:0x0288, B:101:0x0298, B:103:0x02a4, B:105:0x02ac, B:107:0x02bc, B:109:0x02c8, B:111:0x02d0, B:113:0x02e0, B:119:0x0331, B:122:0x033a, B:124:0x0346, B:126:0x0358, B:131:0x0364, B:133:0x036a, B:136:0x0371, B:140:0x0383, B:177:0x0406, B:185:0x0416, B:186:0x041e, B:188:0x042e, B:190:0x0434, B:192:0x0448, B:198:0x0481, B:213:0x04a6, B:346:0x088b, B:348:0x089a, B:221:0x0501, B:223:0x050a, B:224:0x0529, B:225:0x0548, B:228:0x0558, B:231:0x0577, B:251:0x05aa, B:270:0x066a, B:253:0x05af, B:254:0x05bd, B:255:0x05cb, B:256:0x05d9, B:257:0x05e7, B:258:0x05f5, B:259:0x0602, B:260:0x060f, B:261:0x061c, B:262:0x0629, B:263:0x0636, B:265:0x0645, B:266:0x064e, B:268:0x0659, B:269:0x0662, B:232:0x0580, B:229:0x0567, B:284:0x0696, B:292:0x06f1, B:294:0x06fa, B:295:0x0719, B:296:0x0734, B:298:0x0740, B:302:0x0761, B:304:0x0772, B:327:0x07cb, B:329:0x07d0, B:330:0x07de, B:331:0x07ec, B:332:0x07fa, B:333:0x0808, B:334:0x0816, B:335:0x0823, B:336:0x0830, B:337:0x083d, B:338:0x084a, B:339:0x0857, B:341:0x0866, B:342:0x086f, B:344:0x087a, B:345:0x0883, B:303:0x076a, B:306:0x0786, B:308:0x0795, B:307:0x078f, B:299:0x074f, B:193:0x044d, B:194:0x0452, B:196:0x045a, B:197:0x046d, B:187:0x0426, B:141:0x038d, B:143:0x0399, B:151:0x03b0, B:152:0x03ba, B:158:0x03c7, B:159:0x03d1, B:166:0x03e0, B:167:0x03ea, B:174:0x03f8, B:175:0x0402, B:129:0x0360, B:115:0x02f6, B:117:0x0302, B:62:0x0190, B:64:0x0198, B:66:0x01a4, B:50:0x0141, B:39:0x0110, B:40:0x0116, B:30:0x00da, B:18:0x0088, B:20:0x0090, B:22:0x009c, B:24:0x00b1, B:23:0x00ac, B:10:0x004a), top: B:353:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:194:0x0452 A[Catch: Exception -> 0x08bb, TryCatch #0 {Exception -> 0x08bb, blocks: (B:4:0x001e, B:7:0x002f, B:9:0x003e, B:11:0x004f, B:13:0x0057, B:15:0x0063, B:17:0x0073, B:25:0x00b6, B:27:0x00be, B:29:0x00ca, B:31:0x00df, B:33:0x00e9, B:36:0x00f6, B:38:0x010a, B:41:0x011b, B:43:0x012d, B:46:0x0138, B:52:0x0145, B:55:0x014a, B:57:0x0169, B:59:0x0175, B:61:0x0185, B:68:0x01b0, B:71:0x01be, B:73:0x01ca, B:75:0x01d4, B:77:0x01f1, B:78:0x0202, B:79:0x0226, B:81:0x022e, B:84:0x023b, B:86:0x0247, B:88:0x0250, B:90:0x025a, B:91:0x0262, B:93:0x0268, B:97:0x0278, B:99:0x0288, B:101:0x0298, B:103:0x02a4, B:105:0x02ac, B:107:0x02bc, B:109:0x02c8, B:111:0x02d0, B:113:0x02e0, B:119:0x0331, B:122:0x033a, B:124:0x0346, B:126:0x0358, B:131:0x0364, B:133:0x036a, B:136:0x0371, B:140:0x0383, B:177:0x0406, B:185:0x0416, B:186:0x041e, B:188:0x042e, B:190:0x0434, B:192:0x0448, B:198:0x0481, B:213:0x04a6, B:346:0x088b, B:348:0x089a, B:221:0x0501, B:223:0x050a, B:224:0x0529, B:225:0x0548, B:228:0x0558, B:231:0x0577, B:251:0x05aa, B:270:0x066a, B:253:0x05af, B:254:0x05bd, B:255:0x05cb, B:256:0x05d9, B:257:0x05e7, B:258:0x05f5, B:259:0x0602, B:260:0x060f, B:261:0x061c, B:262:0x0629, B:263:0x0636, B:265:0x0645, B:266:0x064e, B:268:0x0659, B:269:0x0662, B:232:0x0580, B:229:0x0567, B:284:0x0696, B:292:0x06f1, B:294:0x06fa, B:295:0x0719, B:296:0x0734, B:298:0x0740, B:302:0x0761, B:304:0x0772, B:327:0x07cb, B:329:0x07d0, B:330:0x07de, B:331:0x07ec, B:332:0x07fa, B:333:0x0808, B:334:0x0816, B:335:0x0823, B:336:0x0830, B:337:0x083d, B:338:0x084a, B:339:0x0857, B:341:0x0866, B:342:0x086f, B:344:0x087a, B:345:0x0883, B:303:0x076a, B:306:0x0786, B:308:0x0795, B:307:0x078f, B:299:0x074f, B:193:0x044d, B:194:0x0452, B:196:0x045a, B:197:0x046d, B:187:0x0426, B:141:0x038d, B:143:0x0399, B:151:0x03b0, B:152:0x03ba, B:158:0x03c7, B:159:0x03d1, B:166:0x03e0, B:167:0x03ea, B:174:0x03f8, B:175:0x0402, B:129:0x0360, B:115:0x02f6, B:117:0x0302, B:62:0x0190, B:64:0x0198, B:66:0x01a4, B:50:0x0141, B:39:0x0110, B:40:0x0116, B:30:0x00da, B:18:0x0088, B:20:0x0090, B:22:0x009c, B:24:0x00b1, B:23:0x00ac, B:10:0x004a), top: B:353:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:201:0x0492  */
    /* JADX WARN: Removed duplicated region for block: B:272:0x067c  */
    /* JADX WARN: Removed duplicated region for block: B:348:0x089a A[Catch: Exception -> 0x08bb, TRY_LEAVE, TryCatch #0 {Exception -> 0x08bb, blocks: (B:4:0x001e, B:7:0x002f, B:9:0x003e, B:11:0x004f, B:13:0x0057, B:15:0x0063, B:17:0x0073, B:25:0x00b6, B:27:0x00be, B:29:0x00ca, B:31:0x00df, B:33:0x00e9, B:36:0x00f6, B:38:0x010a, B:41:0x011b, B:43:0x012d, B:46:0x0138, B:52:0x0145, B:55:0x014a, B:57:0x0169, B:59:0x0175, B:61:0x0185, B:68:0x01b0, B:71:0x01be, B:73:0x01ca, B:75:0x01d4, B:77:0x01f1, B:78:0x0202, B:79:0x0226, B:81:0x022e, B:84:0x023b, B:86:0x0247, B:88:0x0250, B:90:0x025a, B:91:0x0262, B:93:0x0268, B:97:0x0278, B:99:0x0288, B:101:0x0298, B:103:0x02a4, B:105:0x02ac, B:107:0x02bc, B:109:0x02c8, B:111:0x02d0, B:113:0x02e0, B:119:0x0331, B:122:0x033a, B:124:0x0346, B:126:0x0358, B:131:0x0364, B:133:0x036a, B:136:0x0371, B:140:0x0383, B:177:0x0406, B:185:0x0416, B:186:0x041e, B:188:0x042e, B:190:0x0434, B:192:0x0448, B:198:0x0481, B:213:0x04a6, B:346:0x088b, B:348:0x089a, B:221:0x0501, B:223:0x050a, B:224:0x0529, B:225:0x0548, B:228:0x0558, B:231:0x0577, B:251:0x05aa, B:270:0x066a, B:253:0x05af, B:254:0x05bd, B:255:0x05cb, B:256:0x05d9, B:257:0x05e7, B:258:0x05f5, B:259:0x0602, B:260:0x060f, B:261:0x061c, B:262:0x0629, B:263:0x0636, B:265:0x0645, B:266:0x064e, B:268:0x0659, B:269:0x0662, B:232:0x0580, B:229:0x0567, B:284:0x0696, B:292:0x06f1, B:294:0x06fa, B:295:0x0719, B:296:0x0734, B:298:0x0740, B:302:0x0761, B:304:0x0772, B:327:0x07cb, B:329:0x07d0, B:330:0x07de, B:331:0x07ec, B:332:0x07fa, B:333:0x0808, B:334:0x0816, B:335:0x0823, B:336:0x0830, B:337:0x083d, B:338:0x084a, B:339:0x0857, B:341:0x0866, B:342:0x086f, B:344:0x087a, B:345:0x0883, B:303:0x076a, B:306:0x0786, B:308:0x0795, B:307:0x078f, B:299:0x074f, B:193:0x044d, B:194:0x0452, B:196:0x045a, B:197:0x046d, B:187:0x0426, B:141:0x038d, B:143:0x0399, B:151:0x03b0, B:152:0x03ba, B:158:0x03c7, B:159:0x03d1, B:166:0x03e0, B:167:0x03ea, B:174:0x03f8, B:175:0x0402, B:129:0x0360, B:115:0x02f6, B:117:0x0302, B:62:0x0190, B:64:0x0198, B:66:0x01a4, B:50:0x0141, B:39:0x0110, B:40:0x0116, B:30:0x00da, B:18:0x0088, B:20:0x0090, B:22:0x009c, B:24:0x00b1, B:23:0x00ac, B:10:0x004a), top: B:353:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:360:? A[RETURN, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:94:0x0271  */
    @Override // com.elex.chatservice.model.mail.MailData
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void parseContents() {
        /*
            Method dump skipped, instruction units count: 2270
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.mail.battle.BattleMailData.parseContents():void");
    }

    @JSONField(deserialize = false)
    public ShareMsgExtra getShareExtra() {
        return this.shareExtra;
    }

    @JSONField(deserialize = false)
    public void setShareExtra(ShareMsgExtra shareMsgExtra) {
        this.shareExtra = shareMsgExtra;
    }

    private String calculateKillandLoss(BattleMailContents battleMailContents) {
        UserParams defUser;
        int kill;
        int dead;
        int kill2;
        int iIntValue;
        String npcId = "";
        String uid = (battleMailContents.getAtkUser() == null || battleMailContents.getAtkUser().getUid() == null) ? "" : battleMailContents.getAtkUser().getUid();
        String currentUserId = UserManager.getInstance().getCurrentUserId();
        boolean z = true;
        int i = 0;
        if (!StringUtils.isNotEmpty(currentUserId) || !currentUserId.equals(uid)) {
            if (battleMailContents.getAtkHelper() == null || battleMailContents.getAtkHelper().size() <= 0) {
                z = false;
            } else {
                for (int i2 = 0; i2 < battleMailContents.getAtkHelper().size(); i2++) {
                    String str = battleMailContents.getAtkHelper().get(i2);
                    if (StringUtils.isNotEmpty(str) && str.equals(currentUserId)) {
                        break;
                    }
                }
                z = false;
            }
        }
        if (z) {
            defUser = battleMailContents.getAtkUser();
        } else {
            defUser = battleMailContents.getDefUser();
        }
        if (defUser != null && StringUtils.isNotEmpty(defUser.getNpcId())) {
            npcId = defUser.getNpcId();
        }
        if (StringUtils.isNotEmpty(npcId)) {
            if (battleMailContents.getDefReport() == null) {
                kill2 = 0;
                return kill2 + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + i;
            }
            int size = battleMailContents.getDefReport().size();
            dead = 0;
            kill2 = 0;
            while (i < size) {
                ArmyParams armyParams = battleMailContents.getDefReport().get(i);
                if (armyParams != null) {
                    dead += armyParams.getDead();
                    armyParams.getNum();
                    armyParams.getHurt();
                    kill2 += armyParams.getKill();
                }
                i++;
            }
        } else if (z) {
            if (battleMailContents.getAtkArmyTotal() != null) {
                iIntValue = battleMailContents.getAtkArmyTotal().getKill();
                dead = battleMailContents.getAtkArmyTotal().getDead();
                battleMailContents.getAtkArmyTotal().getHurt();
                battleMailContents.getAtkArmyTotal().getNum();
            } else {
                iIntValue = 0;
                dead = 0;
            }
            List<Integer> atkGenKill = battleMailContents.getAtkGenKill();
            if (atkGenKill != null) {
                while (i < atkGenKill.size()) {
                    iIntValue += atkGenKill.get(i).intValue();
                    i++;
                }
            }
            kill2 = iIntValue;
        } else {
            if (battleMailContents.getDefArmyTotal() != null) {
                kill = battleMailContents.getDefArmyTotal().getKill();
                dead = battleMailContents.getDefArmyTotal().getDead();
                battleMailContents.getDefArmyTotal().getHurt();
                battleMailContents.getDefArmyTotal().getNum();
            } else {
                kill = 0;
                dead = 0;
            }
            List<Integer> defGenKill = battleMailContents.getDefGenKill();
            if (defGenKill != null) {
                for (int i3 = 0; i3 < defGenKill.size(); i3++) {
                    kill += defGenKill.get(i3).intValue();
                }
            }
            if (battleMailContents.getDefTowerKill() != null) {
                for (int i4 = 0; i4 < battleMailContents.getDefTowerKill().size(); i4++) {
                    TowerKillParams towerKillParams = battleMailContents.getDefTowerKill().get(i4);
                    if (towerKillParams != null) {
                        kill += towerKillParams.getKill();
                    }
                }
            }
            kill2 = kill;
            if (battleMailContents.getDefFortLost() != null) {
                while (i < battleMailContents.getDefFortLost().size()) {
                    ArmyParams armyParams2 = battleMailContents.getDefFortLost().get(i);
                    if (armyParams2 != null) {
                        kill2 += armyParams2.getKill();
                    }
                    i++;
                }
            }
        }
        i = dead;
        return kill2 + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + i;
    }
}
