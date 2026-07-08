package com.vk.sdk.api.groups.dto;

import com.facebook.appevents.integrity.IntegrityManager;
import com.google.android.gms.drive.DriveFile;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.twitter.sdk.android.BuildConfig;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: GroupsGetSettingsResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u008e\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010 \n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\b\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\bk\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BÓ\u0003\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0005\u0012\u0006\u0010\u0007\u001a\u00020\u0005\u0012\u0006\u0010\b\u001a\u00020\t\u0012\u0006\u0010\n\u001a\u00020\u000b\u0012\u0006\u0010\f\u001a\u00020\r\u0012\u0006\u0010\u000e\u001a\u00020\r\u0012\f\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\t0\u0010\u0012\u0006\u0010\u0011\u001a\u00020\u0012\u0012\u0006\u0010\u0013\u001a\u00020\t\u0012\u0006\u0010\u0014\u001a\u00020\u0015\u0012\u0006\u0010\u0016\u001a\u00020\u0017\u0012\u0006\u0010\u0018\u001a\u00020\u0019\u0012\u0006\u0010\u001a\u001a\u00020\u001b\u0012\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u001d\u0012\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010 \u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010!\u001a\u0004\u0018\u00010\r\u0012\u0016\b\u0002\u0010\"\u001a\u0010\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00050\u0010\u0018\u00010\u0010\u0012\n\b\u0002\u0010#\u001a\u0004\u0018\u00010$\u0012\n\b\u0002\u0010%\u001a\u0004\u0018\u00010$\u0012\n\b\u0002\u0010&\u001a\u0004\u0018\u00010'\u0012\n\b\u0002\u0010(\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u0005\u0012\u0010\b\u0002\u0010+\u001a\n\u0012\u0004\u0012\u00020,\u0018\u00010\u0010\u0012\n\b\u0002\u0010-\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010.\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010/\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u00100\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u00101\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u00102\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u0005\u0012\u0010\b\u0002\u00104\u001a\n\u0012\u0004\u0012\u000205\u0018\u00010\u0010\u0012\n\b\u0002\u00106\u001a\u0004\u0018\u000107\u0012\n\b\u0002\u00108\u001a\u0004\u0018\u000109\u0012\n\b\u0002\u0010:\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010;\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010<\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010=J\t\u0010y\u001a\u00020\u0003HÆ\u0003J\t\u0010z\u001a\u00020\u0012HÆ\u0003J\t\u0010{\u001a\u00020\tHÆ\u0003J\t\u0010|\u001a\u00020\u0015HÆ\u0003J\t\u0010}\u001a\u00020\u0017HÆ\u0003J\t\u0010~\u001a\u00020\u0019HÆ\u0003J\t\u0010\u007f\u001a\u00020\u001bHÆ\u0003J\f\u0010\u0080\u0001\u001a\u0004\u0018\u00010\u001dHÆ\u0003J\f\u0010\u0081\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003J\u0011\u0010\u0082\u0001\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010QJ\f\u0010\u0083\u0001\u001a\u0004\u0018\u00010\rHÆ\u0003J\n\u0010\u0084\u0001\u001a\u00020\u0005HÆ\u0003J\f\u0010\u0085\u0001\u001a\u0004\u0018\u00010\rHÆ\u0003J\u0018\u0010\u0086\u0001\u001a\u0010\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00050\u0010\u0018\u00010\u0010HÆ\u0003J\f\u0010\u0087\u0001\u001a\u0004\u0018\u00010$HÆ\u0003J\f\u0010\u0088\u0001\u001a\u0004\u0018\u00010$HÆ\u0003J\f\u0010\u0089\u0001\u001a\u0004\u0018\u00010'HÆ\u0003J\f\u0010\u008a\u0001\u001a\u0004\u0018\u00010\rHÆ\u0003J\u0011\u0010\u008b\u0001\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010QJ\u0011\u0010\u008c\u0001\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010QJ\u0012\u0010\u008d\u0001\u001a\n\u0012\u0004\u0012\u00020,\u0018\u00010\u0010HÆ\u0003J\f\u0010\u008e\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003J\n\u0010\u008f\u0001\u001a\u00020\u0005HÆ\u0003J\f\u0010\u0090\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003J\u0011\u0010\u0091\u0001\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010QJ\f\u0010\u0092\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003J\u0011\u0010\u0093\u0001\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010QJ\u0011\u0010\u0094\u0001\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010QJ\u0011\u0010\u0095\u0001\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010QJ\u0012\u0010\u0096\u0001\u001a\n\u0012\u0004\u0012\u000205\u0018\u00010\u0010HÆ\u0003J\f\u0010\u0097\u0001\u001a\u0004\u0018\u000107HÆ\u0003J\f\u0010\u0098\u0001\u001a\u0004\u0018\u000109HÆ\u0003J\f\u0010\u0099\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003J\n\u0010\u009a\u0001\u001a\u00020\u0005HÆ\u0003J\f\u0010\u009b\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003J\f\u0010\u009c\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003J\n\u0010\u009d\u0001\u001a\u00020\tHÆ\u0003J\n\u0010\u009e\u0001\u001a\u00020\u000bHÆ\u0003J\n\u0010\u009f\u0001\u001a\u00020\rHÆ\u0003J\n\u0010 \u0001\u001a\u00020\rHÆ\u0003J\u0010\u0010¡\u0001\u001a\b\u0012\u0004\u0012\u00020\t0\u0010HÆ\u0003Jü\u0003\u0010¢\u0001\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00052\b\b\u0002\u0010\u0007\u001a\u00020\u00052\b\b\u0002\u0010\b\u001a\u00020\t2\b\b\u0002\u0010\n\u001a\u00020\u000b2\b\b\u0002\u0010\f\u001a\u00020\r2\b\b\u0002\u0010\u000e\u001a\u00020\r2\u000e\b\u0002\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\t0\u00102\b\b\u0002\u0010\u0011\u001a\u00020\u00122\b\b\u0002\u0010\u0013\u001a\u00020\t2\b\b\u0002\u0010\u0014\u001a\u00020\u00152\b\b\u0002\u0010\u0016\u001a\u00020\u00172\b\b\u0002\u0010\u0018\u001a\u00020\u00192\b\b\u0002\u0010\u001a\u001a\u00020\u001b2\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u001d2\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010 \u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010!\u001a\u0004\u0018\u00010\r2\u0016\b\u0002\u0010\"\u001a\u0010\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00050\u0010\u0018\u00010\u00102\n\b\u0002\u0010#\u001a\u0004\u0018\u00010$2\n\b\u0002\u0010%\u001a\u0004\u0018\u00010$2\n\b\u0002\u0010&\u001a\u0004\u0018\u00010'2\n\b\u0002\u0010(\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u00052\u0010\b\u0002\u0010+\u001a\n\u0012\u0004\u0012\u00020,\u0018\u00010\u00102\n\b\u0002\u0010-\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010.\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010/\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u00100\u001a\u0004\u0018\u00010\t2\n\b\u0002\u00101\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u00102\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u00052\u0010\b\u0002\u00104\u001a\n\u0012\u0004\u0012\u000205\u0018\u00010\u00102\n\b\u0002\u00106\u001a\u0004\u0018\u0001072\n\b\u0002\u00108\u001a\u0004\u0018\u0001092\n\b\u0002\u0010:\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010;\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010<\u001a\u0004\u0018\u00010\tHÆ\u0001¢\u0006\u0003\u0010£\u0001J\u0016\u0010¤\u0001\u001a\u00030¥\u00012\t\u0010¦\u0001\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\n\u0010§\u0001\u001a\u00020\u0005HÖ\u0001J\n\u0010¨\u0001\u001a\u00020\tHÖ\u0001R\u0018\u0010\u001c\u001a\u0004\u0018\u00010\u001d8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b>\u0010?R\u0018\u0010\u001e\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b@\u0010AR\u0018\u0010&\u001a\u0004\u0018\u00010'8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bB\u0010CR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bD\u0010ER\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bF\u0010GR\u0016\u0010\u0006\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bH\u0010ER\u0018\u0010 \u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bI\u0010JR\u0016\u0010\u0007\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bK\u0010ER\u0016\u0010\b\u001a\u00020\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bL\u0010AR\u0016\u0010\n\u001a\u00020\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bM\u0010NR\u0018\u0010<\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bO\u0010AR\u001a\u0010)\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010R\u001a\u0004\bP\u0010QR\u0018\u0010(\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bS\u0010JR\u001a\u00102\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010R\u001a\u0004\bT\u0010QR\u0018\u0010!\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bU\u0010JR\u0018\u0010#\u001a\u0004\u0018\u00010$8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bV\u0010WR\u0016\u0010\f\u001a\u00020\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bX\u0010JR\u0016\u0010\u000e\u001a\u00020\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bY\u0010JR\u001c\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\t0\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bZ\u0010[R\u0018\u0010;\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\\\u0010AR\u0016\u0010\u0011\u001a\u00020\u00128\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b]\u0010^R\u001a\u0010*\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010R\u001a\u0004\b_\u0010QR\u001e\u0010+\u001a\n\u0012\u0004\u0012\u00020,\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b`\u0010[R\u0018\u0010-\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\ba\u0010AR\u0018\u0010.\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bb\u0010AR\u001a\u0010/\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010R\u001a\u0004\bc\u0010QR\u001a\u0010\u001f\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010R\u001a\u0004\bd\u0010QR\u0018\u00100\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\be\u0010AR\u0018\u0010%\u001a\u0004\u0018\u00010$8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bf\u0010WR$\u0010\"\u001a\u0010\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00050\u0010\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bg\u0010[R\u001a\u00101\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010R\u001a\u0004\bh\u0010QR\u001a\u00103\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010R\u001a\u0004\bi\u0010QR\u001e\u00104\u001a\n\u0012\u0004\u0012\u000205\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bj\u0010[R\u0018\u00106\u001a\u0004\u0018\u0001078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bk\u0010lR\u0016\u0010\u0013\u001a\u00020\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bm\u0010AR\u0016\u0010\u0014\u001a\u00020\u00158\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bn\u0010oR\u0018\u00108\u001a\u0004\u0018\u0001098\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bp\u0010qR\u0016\u0010\u0016\u001a\u00020\u00178\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\br\u0010sR\u0016\u0010\u0018\u001a\u00020\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bt\u0010uR\u0018\u0010:\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bv\u0010AR\u0016\u0010\u001a\u001a\u00020\u001b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bw\u0010x¨\u0006©\u0001"}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsGetSettingsResponse;", "", "audio", "Lcom/vk/sdk/api/groups/dto/GroupsGroupAudio;", "articles", "", "cityId", "countryId", "description", "", "docs", "Lcom/vk/sdk/api/groups/dto/GroupsGroupDocs;", "obsceneFilter", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "obsceneStopwords", "obsceneWords", "", "photos", "Lcom/vk/sdk/api/groups/dto/GroupsGroupPhotos;", "title", "topics", "Lcom/vk/sdk/api/groups/dto/GroupsGroupTopics;", "video", "Lcom/vk/sdk/api/groups/dto/GroupsGroupVideo;", "wall", "Lcom/vk/sdk/api/groups/dto/GroupsGroupWall;", "wiki", "Lcom/vk/sdk/api/groups/dto/GroupsGroupWiki;", "access", "Lcom/vk/sdk/api/groups/dto/GroupsGroupAccess;", IntegrityManager.INTEGRITY_TYPE_ADDRESS, "recognizePhoto", "contacts", "links", "sectionsList", "mainSection", "Lcom/vk/sdk/api/groups/dto/GroupsGroupFullSection;", "secondarySection", "ageLimits", "Lcom/vk/sdk/api/groups/dto/GroupsGroupAgeLimits;", "events", "eventGroupId", "publicCategory", "publicCategoryList", "Lcom/vk/sdk/api/groups/dto/GroupsGroupPublicCategoryList;", "publicDate", "publicDateLabel", "publicSubcategory", "rss", "startDate", "finishDate", "subject", "subjectList", "Lcom/vk/sdk/api/groups/dto/GroupsSubjectItem;", "suggestedPrivacy", "Lcom/vk/sdk/api/groups/dto/GroupsGroupSuggestedPrivacy;", BuildConfig.ARTIFACT_ID, "Lcom/vk/sdk/api/groups/dto/GroupsSettingsTwitter;", "website", "phone", "email", "(Lcom/vk/sdk/api/groups/dto/GroupsGroupAudio;IIILjava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsGroupDocs;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGroupPhotos;Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsGroupTopics;Lcom/vk/sdk/api/groups/dto/GroupsGroupVideo;Lcom/vk/sdk/api/groups/dto/GroupsGroupWall;Lcom/vk/sdk/api/groups/dto/GroupsGroupWiki;Lcom/vk/sdk/api/groups/dto/GroupsGroupAccess;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGroupFullSection;Lcom/vk/sdk/api/groups/dto/GroupsGroupFullSection;Lcom/vk/sdk/api/groups/dto/GroupsGroupAgeLimits;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGroupSuggestedPrivacy;Lcom/vk/sdk/api/groups/dto/GroupsSettingsTwitter;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V", "getAccess", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupAccess;", "getAddress", "()Ljava/lang/String;", "getAgeLimits", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupAgeLimits;", "getArticles", "()I", "getAudio", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupAudio;", "getCityId", "getContacts", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getCountryId", "getDescription", "getDocs", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupDocs;", "getEmail", "getEventGroupId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getEvents", "getFinishDate", "getLinks", "getMainSection", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupFullSection;", "getObsceneFilter", "getObsceneStopwords", "getObsceneWords", "()Ljava/util/List;", "getPhone", "getPhotos", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupPhotos;", "getPublicCategory", "getPublicCategoryList", "getPublicDate", "getPublicDateLabel", "getPublicSubcategory", "getRecognizePhoto", "getRss", "getSecondarySection", "getSectionsList", "getStartDate", "getSubject", "getSubjectList", "getSuggestedPrivacy", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupSuggestedPrivacy;", "getTitle", "getTopics", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupTopics;", "getTwitter", "()Lcom/vk/sdk/api/groups/dto/GroupsSettingsTwitter;", "getVideo", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupVideo;", "getWall", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupWall;", "getWebsite", "getWiki", "()Lcom/vk/sdk/api/groups/dto/GroupsGroupWiki;", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component24", "component25", "component26", "component27", "component28", "component29", "component3", "component30", "component31", "component32", "component33", "component34", "component35", "component36", "component37", "component38", "component39", "component4", "component40", "component41", "component5", "component6", "component7", "component8", "component9", "copy", "(Lcom/vk/sdk/api/groups/dto/GroupsGroupAudio;IIILjava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsGroupDocs;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGroupPhotos;Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsGroupTopics;Lcom/vk/sdk/api/groups/dto/GroupsGroupVideo;Lcom/vk/sdk/api/groups/dto/GroupsGroupWall;Lcom/vk/sdk/api/groups/dto/GroupsGroupWiki;Lcom/vk/sdk/api/groups/dto/GroupsGroupAccess;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGroupFullSection;Lcom/vk/sdk/api/groups/dto/GroupsGroupFullSection;Lcom/vk/sdk/api/groups/dto/GroupsGroupAgeLimits;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGroupSuggestedPrivacy;Lcom/vk/sdk/api/groups/dto/GroupsSettingsTwitter;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/vk/sdk/api/groups/dto/GroupsGetSettingsResponse;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class GroupsGetSettingsResponse {

    @SerializedName("access")
    private final GroupsGroupAccess access;

    @SerializedName(IntegrityManager.INTEGRITY_TYPE_ADDRESS)
    private final String address;

    @SerializedName("age_limits")
    private final GroupsGroupAgeLimits ageLimits;

    @SerializedName("articles")
    private final int articles;

    @SerializedName("audio")
    private final GroupsGroupAudio audio;

    @SerializedName("city_id")
    private final int cityId;

    @SerializedName("contacts")
    private final BaseBoolInt contacts;

    @SerializedName("country_id")
    private final int countryId;

    @SerializedName("description")
    private final String description;

    @SerializedName("docs")
    private final GroupsGroupDocs docs;

    @SerializedName("email")
    private final String email;

    @SerializedName("event_group_id")
    private final Integer eventGroupId;

    @SerializedName("events")
    private final BaseBoolInt events;

    @SerializedName("finish_date")
    private final Integer finishDate;

    @SerializedName("links")
    private final BaseBoolInt links;

    @SerializedName("main_section")
    private final GroupsGroupFullSection mainSection;

    @SerializedName("obscene_filter")
    private final BaseBoolInt obsceneFilter;

    @SerializedName("obscene_stopwords")
    private final BaseBoolInt obsceneStopwords;

    @SerializedName("obscene_words")
    private final List<String> obsceneWords;

    @SerializedName("phone")
    private final String phone;

    @SerializedName("photos")
    private final GroupsGroupPhotos photos;

    @SerializedName("public_category")
    private final Integer publicCategory;

    @SerializedName("public_category_list")
    private final List<GroupsGroupPublicCategoryList> publicCategoryList;

    @SerializedName("public_date")
    private final String publicDate;

    @SerializedName("public_date_label")
    private final String publicDateLabel;

    @SerializedName("public_subcategory")
    private final Integer publicSubcategory;

    @SerializedName("recognize_photo")
    private final Integer recognizePhoto;

    @SerializedName("rss")
    private final String rss;

    @SerializedName("secondary_section")
    private final GroupsGroupFullSection secondarySection;

    @SerializedName("sections_list")
    private final List<List<Integer>> sectionsList;

    @SerializedName(FirebaseAnalytics.Param.START_DATE)
    private final Integer startDate;

    @SerializedName("subject")
    private final Integer subject;

    @SerializedName("subject_list")
    private final List<GroupsSubjectItem> subjectList;

    @SerializedName("suggested_privacy")
    private final GroupsGroupSuggestedPrivacy suggestedPrivacy;

    @SerializedName("title")
    private final String title;

    @SerializedName("topics")
    private final GroupsGroupTopics topics;

    @SerializedName(BuildConfig.ARTIFACT_ID)
    private final GroupsSettingsTwitter twitter;

    @SerializedName("video")
    private final GroupsGroupVideo video;

    @SerializedName("wall")
    private final GroupsGroupWall wall;

    @SerializedName("website")
    private final String website;

    @SerializedName("wiki")
    private final GroupsGroupWiki wiki;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final GroupsGroupAudio getAudio() {
        return this.audio;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final GroupsGroupPhotos getPhotos() {
        return this.photos;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final GroupsGroupTopics getTopics() {
        return this.topics;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final GroupsGroupVideo getVideo() {
        return this.video;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final GroupsGroupWall getWall() {
        return this.wall;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final GroupsGroupWiki getWiki() {
        return this.wiki;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final GroupsGroupAccess getAccess() {
        return this.access;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final String getAddress() {
        return this.address;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final Integer getRecognizePhoto() {
        return this.recognizePhoto;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final BaseBoolInt getContacts() {
        return this.contacts;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getArticles() {
        return this.articles;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final BaseBoolInt getLinks() {
        return this.links;
    }

    public final List<List<Integer>> component21() {
        return this.sectionsList;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final GroupsGroupFullSection getMainSection() {
        return this.mainSection;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final GroupsGroupFullSection getSecondarySection() {
        return this.secondarySection;
    }

    /* JADX INFO: renamed from: component24, reason: from getter */
    public final GroupsGroupAgeLimits getAgeLimits() {
        return this.ageLimits;
    }

    /* JADX INFO: renamed from: component25, reason: from getter */
    public final BaseBoolInt getEvents() {
        return this.events;
    }

    /* JADX INFO: renamed from: component26, reason: from getter */
    public final Integer getEventGroupId() {
        return this.eventGroupId;
    }

    /* JADX INFO: renamed from: component27, reason: from getter */
    public final Integer getPublicCategory() {
        return this.publicCategory;
    }

    public final List<GroupsGroupPublicCategoryList> component28() {
        return this.publicCategoryList;
    }

    /* JADX INFO: renamed from: component29, reason: from getter */
    public final String getPublicDate() {
        return this.publicDate;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getCityId() {
        return this.cityId;
    }

    /* JADX INFO: renamed from: component30, reason: from getter */
    public final String getPublicDateLabel() {
        return this.publicDateLabel;
    }

    /* JADX INFO: renamed from: component31, reason: from getter */
    public final Integer getPublicSubcategory() {
        return this.publicSubcategory;
    }

    /* JADX INFO: renamed from: component32, reason: from getter */
    public final String getRss() {
        return this.rss;
    }

    /* JADX INFO: renamed from: component33, reason: from getter */
    public final Integer getStartDate() {
        return this.startDate;
    }

    /* JADX INFO: renamed from: component34, reason: from getter */
    public final Integer getFinishDate() {
        return this.finishDate;
    }

    /* JADX INFO: renamed from: component35, reason: from getter */
    public final Integer getSubject() {
        return this.subject;
    }

    public final List<GroupsSubjectItem> component36() {
        return this.subjectList;
    }

    /* JADX INFO: renamed from: component37, reason: from getter */
    public final GroupsGroupSuggestedPrivacy getSuggestedPrivacy() {
        return this.suggestedPrivacy;
    }

    /* JADX INFO: renamed from: component38, reason: from getter */
    public final GroupsSettingsTwitter getTwitter() {
        return this.twitter;
    }

    /* JADX INFO: renamed from: component39, reason: from getter */
    public final String getWebsite() {
        return this.website;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getCountryId() {
        return this.countryId;
    }

    /* JADX INFO: renamed from: component40, reason: from getter */
    public final String getPhone() {
        return this.phone;
    }

    /* JADX INFO: renamed from: component41, reason: from getter */
    public final String getEmail() {
        return this.email;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getDescription() {
        return this.description;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final GroupsGroupDocs getDocs() {
        return this.docs;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final BaseBoolInt getObsceneFilter() {
        return this.obsceneFilter;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final BaseBoolInt getObsceneStopwords() {
        return this.obsceneStopwords;
    }

    public final List<String> component9() {
        return this.obsceneWords;
    }

    public final GroupsGetSettingsResponse copy(GroupsGroupAudio audio, int articles, int cityId, int countryId, String description, GroupsGroupDocs docs, BaseBoolInt obsceneFilter, BaseBoolInt obsceneStopwords, List<String> obsceneWords, GroupsGroupPhotos photos, String title, GroupsGroupTopics topics, GroupsGroupVideo video, GroupsGroupWall wall, GroupsGroupWiki wiki, GroupsGroupAccess access, String address, Integer recognizePhoto, BaseBoolInt contacts, BaseBoolInt links, List<? extends List<Integer>> sectionsList, GroupsGroupFullSection mainSection, GroupsGroupFullSection secondarySection, GroupsGroupAgeLimits ageLimits, BaseBoolInt events, Integer eventGroupId, Integer publicCategory, List<GroupsGroupPublicCategoryList> publicCategoryList, String publicDate, String publicDateLabel, Integer publicSubcategory, String rss, Integer startDate, Integer finishDate, Integer subject, List<GroupsSubjectItem> subjectList, GroupsGroupSuggestedPrivacy suggestedPrivacy, GroupsSettingsTwitter twitter, String website, String phone, String email) {
        Intrinsics.checkNotNullParameter(audio, "audio");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(docs, "docs");
        Intrinsics.checkNotNullParameter(obsceneFilter, "obsceneFilter");
        Intrinsics.checkNotNullParameter(obsceneStopwords, "obsceneStopwords");
        Intrinsics.checkNotNullParameter(obsceneWords, "obsceneWords");
        Intrinsics.checkNotNullParameter(photos, "photos");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(topics, "topics");
        Intrinsics.checkNotNullParameter(video, "video");
        Intrinsics.checkNotNullParameter(wall, "wall");
        Intrinsics.checkNotNullParameter(wiki, "wiki");
        return new GroupsGetSettingsResponse(audio, articles, cityId, countryId, description, docs, obsceneFilter, obsceneStopwords, obsceneWords, photos, title, topics, video, wall, wiki, access, address, recognizePhoto, contacts, links, sectionsList, mainSection, secondarySection, ageLimits, events, eventGroupId, publicCategory, publicCategoryList, publicDate, publicDateLabel, publicSubcategory, rss, startDate, finishDate, subject, subjectList, suggestedPrivacy, twitter, website, phone, email);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof GroupsGetSettingsResponse)) {
            return false;
        }
        GroupsGetSettingsResponse groupsGetSettingsResponse = (GroupsGetSettingsResponse) other;
        return this.audio == groupsGetSettingsResponse.audio && this.articles == groupsGetSettingsResponse.articles && this.cityId == groupsGetSettingsResponse.cityId && this.countryId == groupsGetSettingsResponse.countryId && Intrinsics.areEqual(this.description, groupsGetSettingsResponse.description) && this.docs == groupsGetSettingsResponse.docs && this.obsceneFilter == groupsGetSettingsResponse.obsceneFilter && this.obsceneStopwords == groupsGetSettingsResponse.obsceneStopwords && Intrinsics.areEqual(this.obsceneWords, groupsGetSettingsResponse.obsceneWords) && this.photos == groupsGetSettingsResponse.photos && Intrinsics.areEqual(this.title, groupsGetSettingsResponse.title) && this.topics == groupsGetSettingsResponse.topics && this.video == groupsGetSettingsResponse.video && this.wall == groupsGetSettingsResponse.wall && this.wiki == groupsGetSettingsResponse.wiki && this.access == groupsGetSettingsResponse.access && Intrinsics.areEqual(this.address, groupsGetSettingsResponse.address) && Intrinsics.areEqual(this.recognizePhoto, groupsGetSettingsResponse.recognizePhoto) && this.contacts == groupsGetSettingsResponse.contacts && this.links == groupsGetSettingsResponse.links && Intrinsics.areEqual(this.sectionsList, groupsGetSettingsResponse.sectionsList) && this.mainSection == groupsGetSettingsResponse.mainSection && this.secondarySection == groupsGetSettingsResponse.secondarySection && this.ageLimits == groupsGetSettingsResponse.ageLimits && this.events == groupsGetSettingsResponse.events && Intrinsics.areEqual(this.eventGroupId, groupsGetSettingsResponse.eventGroupId) && Intrinsics.areEqual(this.publicCategory, groupsGetSettingsResponse.publicCategory) && Intrinsics.areEqual(this.publicCategoryList, groupsGetSettingsResponse.publicCategoryList) && Intrinsics.areEqual(this.publicDate, groupsGetSettingsResponse.publicDate) && Intrinsics.areEqual(this.publicDateLabel, groupsGetSettingsResponse.publicDateLabel) && Intrinsics.areEqual(this.publicSubcategory, groupsGetSettingsResponse.publicSubcategory) && Intrinsics.areEqual(this.rss, groupsGetSettingsResponse.rss) && Intrinsics.areEqual(this.startDate, groupsGetSettingsResponse.startDate) && Intrinsics.areEqual(this.finishDate, groupsGetSettingsResponse.finishDate) && Intrinsics.areEqual(this.subject, groupsGetSettingsResponse.subject) && Intrinsics.areEqual(this.subjectList, groupsGetSettingsResponse.subjectList) && this.suggestedPrivacy == groupsGetSettingsResponse.suggestedPrivacy && Intrinsics.areEqual(this.twitter, groupsGetSettingsResponse.twitter) && Intrinsics.areEqual(this.website, groupsGetSettingsResponse.website) && Intrinsics.areEqual(this.phone, groupsGetSettingsResponse.phone) && Intrinsics.areEqual(this.email, groupsGetSettingsResponse.email);
    }

    public int hashCode() {
        int iHashCode = ((((((((((((((((((((((((((((this.audio.hashCode() * 31) + this.articles) * 31) + this.cityId) * 31) + this.countryId) * 31) + this.description.hashCode()) * 31) + this.docs.hashCode()) * 31) + this.obsceneFilter.hashCode()) * 31) + this.obsceneStopwords.hashCode()) * 31) + this.obsceneWords.hashCode()) * 31) + this.photos.hashCode()) * 31) + this.title.hashCode()) * 31) + this.topics.hashCode()) * 31) + this.video.hashCode()) * 31) + this.wall.hashCode()) * 31) + this.wiki.hashCode()) * 31;
        GroupsGroupAccess groupsGroupAccess = this.access;
        int iHashCode2 = (iHashCode + (groupsGroupAccess == null ? 0 : groupsGroupAccess.hashCode())) * 31;
        String str = this.address;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        Integer num = this.recognizePhoto;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        BaseBoolInt baseBoolInt = this.contacts;
        int iHashCode5 = (iHashCode4 + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        BaseBoolInt baseBoolInt2 = this.links;
        int iHashCode6 = (iHashCode5 + (baseBoolInt2 == null ? 0 : baseBoolInt2.hashCode())) * 31;
        List<List<Integer>> list = this.sectionsList;
        int iHashCode7 = (iHashCode6 + (list == null ? 0 : list.hashCode())) * 31;
        GroupsGroupFullSection groupsGroupFullSection = this.mainSection;
        int iHashCode8 = (iHashCode7 + (groupsGroupFullSection == null ? 0 : groupsGroupFullSection.hashCode())) * 31;
        GroupsGroupFullSection groupsGroupFullSection2 = this.secondarySection;
        int iHashCode9 = (iHashCode8 + (groupsGroupFullSection2 == null ? 0 : groupsGroupFullSection2.hashCode())) * 31;
        GroupsGroupAgeLimits groupsGroupAgeLimits = this.ageLimits;
        int iHashCode10 = (iHashCode9 + (groupsGroupAgeLimits == null ? 0 : groupsGroupAgeLimits.hashCode())) * 31;
        BaseBoolInt baseBoolInt3 = this.events;
        int iHashCode11 = (iHashCode10 + (baseBoolInt3 == null ? 0 : baseBoolInt3.hashCode())) * 31;
        Integer num2 = this.eventGroupId;
        int iHashCode12 = (iHashCode11 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.publicCategory;
        int iHashCode13 = (iHashCode12 + (num3 == null ? 0 : num3.hashCode())) * 31;
        List<GroupsGroupPublicCategoryList> list2 = this.publicCategoryList;
        int iHashCode14 = (iHashCode13 + (list2 == null ? 0 : list2.hashCode())) * 31;
        String str2 = this.publicDate;
        int iHashCode15 = (iHashCode14 + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.publicDateLabel;
        int iHashCode16 = (iHashCode15 + (str3 == null ? 0 : str3.hashCode())) * 31;
        Integer num4 = this.publicSubcategory;
        int iHashCode17 = (iHashCode16 + (num4 == null ? 0 : num4.hashCode())) * 31;
        String str4 = this.rss;
        int iHashCode18 = (iHashCode17 + (str4 == null ? 0 : str4.hashCode())) * 31;
        Integer num5 = this.startDate;
        int iHashCode19 = (iHashCode18 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.finishDate;
        int iHashCode20 = (iHashCode19 + (num6 == null ? 0 : num6.hashCode())) * 31;
        Integer num7 = this.subject;
        int iHashCode21 = (iHashCode20 + (num7 == null ? 0 : num7.hashCode())) * 31;
        List<GroupsSubjectItem> list3 = this.subjectList;
        int iHashCode22 = (iHashCode21 + (list3 == null ? 0 : list3.hashCode())) * 31;
        GroupsGroupSuggestedPrivacy groupsGroupSuggestedPrivacy = this.suggestedPrivacy;
        int iHashCode23 = (iHashCode22 + (groupsGroupSuggestedPrivacy == null ? 0 : groupsGroupSuggestedPrivacy.hashCode())) * 31;
        GroupsSettingsTwitter groupsSettingsTwitter = this.twitter;
        int iHashCode24 = (iHashCode23 + (groupsSettingsTwitter == null ? 0 : groupsSettingsTwitter.hashCode())) * 31;
        String str5 = this.website;
        int iHashCode25 = (iHashCode24 + (str5 == null ? 0 : str5.hashCode())) * 31;
        String str6 = this.phone;
        int iHashCode26 = (iHashCode25 + (str6 == null ? 0 : str6.hashCode())) * 31;
        String str7 = this.email;
        return iHashCode26 + (str7 != null ? str7.hashCode() : 0);
    }

    public String toString() {
        return "GroupsGetSettingsResponse(audio=" + this.audio + ", articles=" + this.articles + ", cityId=" + this.cityId + ", countryId=" + this.countryId + ", description=" + this.description + ", docs=" + this.docs + ", obsceneFilter=" + this.obsceneFilter + ", obsceneStopwords=" + this.obsceneStopwords + ", obsceneWords=" + this.obsceneWords + ", photos=" + this.photos + ", title=" + this.title + ", topics=" + this.topics + ", video=" + this.video + ", wall=" + this.wall + ", wiki=" + this.wiki + ", access=" + this.access + ", address=" + this.address + ", recognizePhoto=" + this.recognizePhoto + ", contacts=" + this.contacts + ", links=" + this.links + ", sectionsList=" + this.sectionsList + ", mainSection=" + this.mainSection + ", secondarySection=" + this.secondarySection + ", ageLimits=" + this.ageLimits + ", events=" + this.events + ", eventGroupId=" + this.eventGroupId + ", publicCategory=" + this.publicCategory + ", publicCategoryList=" + this.publicCategoryList + ", publicDate=" + this.publicDate + ", publicDateLabel=" + this.publicDateLabel + ", publicSubcategory=" + this.publicSubcategory + ", rss=" + this.rss + ", startDate=" + this.startDate + ", finishDate=" + this.finishDate + ", subject=" + this.subject + ", subjectList=" + this.subjectList + ", suggestedPrivacy=" + this.suggestedPrivacy + ", twitter=" + this.twitter + ", website=" + this.website + ", phone=" + this.phone + ", email=" + this.email + ')';
    }

    /* JADX WARN: Multi-variable type inference failed */
    public GroupsGetSettingsResponse(GroupsGroupAudio audio, int i, int i2, int i3, String description, GroupsGroupDocs docs, BaseBoolInt obsceneFilter, BaseBoolInt obsceneStopwords, List<String> obsceneWords, GroupsGroupPhotos photos, String title, GroupsGroupTopics topics, GroupsGroupVideo video, GroupsGroupWall wall, GroupsGroupWiki wiki, GroupsGroupAccess groupsGroupAccess, String str, Integer num, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, List<? extends List<Integer>> list, GroupsGroupFullSection groupsGroupFullSection, GroupsGroupFullSection groupsGroupFullSection2, GroupsGroupAgeLimits groupsGroupAgeLimits, BaseBoolInt baseBoolInt3, Integer num2, Integer num3, List<GroupsGroupPublicCategoryList> list2, String str2, String str3, Integer num4, String str4, Integer num5, Integer num6, Integer num7, List<GroupsSubjectItem> list3, GroupsGroupSuggestedPrivacy groupsGroupSuggestedPrivacy, GroupsSettingsTwitter groupsSettingsTwitter, String str5, String str6, String str7) {
        Intrinsics.checkNotNullParameter(audio, "audio");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(docs, "docs");
        Intrinsics.checkNotNullParameter(obsceneFilter, "obsceneFilter");
        Intrinsics.checkNotNullParameter(obsceneStopwords, "obsceneStopwords");
        Intrinsics.checkNotNullParameter(obsceneWords, "obsceneWords");
        Intrinsics.checkNotNullParameter(photos, "photos");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(topics, "topics");
        Intrinsics.checkNotNullParameter(video, "video");
        Intrinsics.checkNotNullParameter(wall, "wall");
        Intrinsics.checkNotNullParameter(wiki, "wiki");
        this.audio = audio;
        this.articles = i;
        this.cityId = i2;
        this.countryId = i3;
        this.description = description;
        this.docs = docs;
        this.obsceneFilter = obsceneFilter;
        this.obsceneStopwords = obsceneStopwords;
        this.obsceneWords = obsceneWords;
        this.photos = photos;
        this.title = title;
        this.topics = topics;
        this.video = video;
        this.wall = wall;
        this.wiki = wiki;
        this.access = groupsGroupAccess;
        this.address = str;
        this.recognizePhoto = num;
        this.contacts = baseBoolInt;
        this.links = baseBoolInt2;
        this.sectionsList = list;
        this.mainSection = groupsGroupFullSection;
        this.secondarySection = groupsGroupFullSection2;
        this.ageLimits = groupsGroupAgeLimits;
        this.events = baseBoolInt3;
        this.eventGroupId = num2;
        this.publicCategory = num3;
        this.publicCategoryList = list2;
        this.publicDate = str2;
        this.publicDateLabel = str3;
        this.publicSubcategory = num4;
        this.rss = str4;
        this.startDate = num5;
        this.finishDate = num6;
        this.subject = num7;
        this.subjectList = list3;
        this.suggestedPrivacy = groupsGroupSuggestedPrivacy;
        this.twitter = groupsSettingsTwitter;
        this.website = str5;
        this.phone = str6;
        this.email = str7;
    }

    public /* synthetic */ GroupsGetSettingsResponse(GroupsGroupAudio groupsGroupAudio, int i, int i2, int i3, String str, GroupsGroupDocs groupsGroupDocs, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, List list, GroupsGroupPhotos groupsGroupPhotos, String str2, GroupsGroupTopics groupsGroupTopics, GroupsGroupVideo groupsGroupVideo, GroupsGroupWall groupsGroupWall, GroupsGroupWiki groupsGroupWiki, GroupsGroupAccess groupsGroupAccess, String str3, Integer num, BaseBoolInt baseBoolInt3, BaseBoolInt baseBoolInt4, List list2, GroupsGroupFullSection groupsGroupFullSection, GroupsGroupFullSection groupsGroupFullSection2, GroupsGroupAgeLimits groupsGroupAgeLimits, BaseBoolInt baseBoolInt5, Integer num2, Integer num3, List list3, String str4, String str5, Integer num4, String str6, Integer num5, Integer num6, Integer num7, List list4, GroupsGroupSuggestedPrivacy groupsGroupSuggestedPrivacy, GroupsSettingsTwitter groupsSettingsTwitter, String str7, String str8, String str9, int i4, int i5, DefaultConstructorMarker defaultConstructorMarker) {
        this(groupsGroupAudio, i, i2, i3, str, groupsGroupDocs, baseBoolInt, baseBoolInt2, list, groupsGroupPhotos, str2, groupsGroupTopics, groupsGroupVideo, groupsGroupWall, groupsGroupWiki, (i4 & 32768) != 0 ? null : groupsGroupAccess, (i4 & 65536) != 0 ? null : str3, (i4 & 131072) != 0 ? null : num, (i4 & 262144) != 0 ? null : baseBoolInt3, (i4 & 524288) != 0 ? null : baseBoolInt4, (i4 & 1048576) != 0 ? null : list2, (i4 & 2097152) != 0 ? null : groupsGroupFullSection, (i4 & 4194304) != 0 ? null : groupsGroupFullSection2, (i4 & 8388608) != 0 ? null : groupsGroupAgeLimits, (i4 & 16777216) != 0 ? null : baseBoolInt5, (i4 & 33554432) != 0 ? null : num2, (i4 & 67108864) != 0 ? null : num3, (i4 & 134217728) != 0 ? null : list3, (i4 & DriveFile.MODE_READ_ONLY) != 0 ? null : str4, (i4 & DriveFile.MODE_WRITE_ONLY) != 0 ? null : str5, (i4 & 1073741824) != 0 ? null : num4, (i4 & Integer.MIN_VALUE) != 0 ? null : str6, (i5 & 1) != 0 ? null : num5, (i5 & 2) != 0 ? null : num6, (i5 & 4) != 0 ? null : num7, (i5 & 8) != 0 ? null : list4, (i5 & 16) != 0 ? null : groupsGroupSuggestedPrivacy, (i5 & 32) != 0 ? null : groupsSettingsTwitter, (i5 & 64) != 0 ? null : str7, (i5 & 128) != 0 ? null : str8, (i5 & 256) != 0 ? null : str9);
    }

    public final GroupsGroupAudio getAudio() {
        return this.audio;
    }

    public final int getArticles() {
        return this.articles;
    }

    public final int getCityId() {
        return this.cityId;
    }

    public final int getCountryId() {
        return this.countryId;
    }

    public final String getDescription() {
        return this.description;
    }

    public final GroupsGroupDocs getDocs() {
        return this.docs;
    }

    public final BaseBoolInt getObsceneFilter() {
        return this.obsceneFilter;
    }

    public final BaseBoolInt getObsceneStopwords() {
        return this.obsceneStopwords;
    }

    public final List<String> getObsceneWords() {
        return this.obsceneWords;
    }

    public final GroupsGroupPhotos getPhotos() {
        return this.photos;
    }

    public final String getTitle() {
        return this.title;
    }

    public final GroupsGroupTopics getTopics() {
        return this.topics;
    }

    public final GroupsGroupVideo getVideo() {
        return this.video;
    }

    public final GroupsGroupWall getWall() {
        return this.wall;
    }

    public final GroupsGroupWiki getWiki() {
        return this.wiki;
    }

    public final GroupsGroupAccess getAccess() {
        return this.access;
    }

    public final String getAddress() {
        return this.address;
    }

    public final Integer getRecognizePhoto() {
        return this.recognizePhoto;
    }

    public final BaseBoolInt getContacts() {
        return this.contacts;
    }

    public final BaseBoolInt getLinks() {
        return this.links;
    }

    public final List<List<Integer>> getSectionsList() {
        return this.sectionsList;
    }

    public final GroupsGroupFullSection getMainSection() {
        return this.mainSection;
    }

    public final GroupsGroupFullSection getSecondarySection() {
        return this.secondarySection;
    }

    public final GroupsGroupAgeLimits getAgeLimits() {
        return this.ageLimits;
    }

    public final BaseBoolInt getEvents() {
        return this.events;
    }

    public final Integer getEventGroupId() {
        return this.eventGroupId;
    }

    public final Integer getPublicCategory() {
        return this.publicCategory;
    }

    public final List<GroupsGroupPublicCategoryList> getPublicCategoryList() {
        return this.publicCategoryList;
    }

    public final String getPublicDate() {
        return this.publicDate;
    }

    public final String getPublicDateLabel() {
        return this.publicDateLabel;
    }

    public final Integer getPublicSubcategory() {
        return this.publicSubcategory;
    }

    public final String getRss() {
        return this.rss;
    }

    public final Integer getStartDate() {
        return this.startDate;
    }

    public final Integer getFinishDate() {
        return this.finishDate;
    }

    public final Integer getSubject() {
        return this.subject;
    }

    public final List<GroupsSubjectItem> getSubjectList() {
        return this.subjectList;
    }

    public final GroupsGroupSuggestedPrivacy getSuggestedPrivacy() {
        return this.suggestedPrivacy;
    }

    public final GroupsSettingsTwitter getTwitter() {
        return this.twitter;
    }

    public final String getWebsite() {
        return this.website;
    }

    public final String getPhone() {
        return this.phone;
    }

    public final String getEmail() {
        return this.email;
    }
}
