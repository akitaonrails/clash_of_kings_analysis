package com.vk.sdk.api.video.dto;

import com.elex.chatservice.net.WebSocketManager;
import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.facebook.share.internal.ShareConstants;
import com.google.android.gms.drive.DriveFile;
import com.google.gson.annotations.SerializedName;
import com.twitter.sdk.android.core.internal.VineCardUtils;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.audio.dto.AudioArtist;
import com.vk.sdk.api.audio.dto.AudioGenre;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.base.dto.BaseLikes;
import com.vk.sdk.api.base.dto.BasePropertyExists;
import com.vk.sdk.api.base.dto.BaseRepostsInfo;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: VideoVideoFull.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000}\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\r\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0002\b\u0007\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0003\b\u0081\u0001\b\u0086\b\u0018\u00002\u00020\u0001:\u0004Æ\u0001Ç\u0001B«\u0005\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\t\u0012\u0010\b\u0002\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u001a\u0018\u00010\u0019\u0012\u0010\b\u0002\u0010\u001b\u001a\n\u0012\u0004\u0012\u00020\u001a\u0018\u00010\u0019\u0012\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010 \u0012\n\b\u0002\u0010!\u001a\u0004\u0018\u00010 \u0012\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010#\u001a\u0004\u0018\u00010$\u0012\n\b\u0002\u0010%\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010&\u001a\u0004\u0018\u00010'\u0012\n\b\u0002\u0010(\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010+\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010,\u001a\u0004\u0018\u00010'\u0012\n\b\u0002\u0010-\u001a\u0004\u0018\u00010.\u0012\n\b\u0002\u0010/\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u00100\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u00101\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u00102\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u00103\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u00104\u001a\u0004\u0018\u000105\u0012\n\b\u0002\u00106\u001a\u0004\u0018\u00010'\u0012\n\b\u0002\u00107\u001a\u0004\u0018\u00010'\u0012\n\b\u0002\u00108\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u00109\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010:\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010;\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010<\u001a\u0004\u0018\u00010=\u0012\n\b\u0002\u0010>\u001a\u0004\u0018\u00010?\u0012\n\b\u0002\u0010@\u001a\u0004\u0018\u00010\u000b\u0012\u0010\b\u0002\u0010A\u001a\n\u0012\u0004\u0012\u00020B\u0018\u00010\u0019\u0012\u0010\b\u0002\u0010C\u001a\n\u0012\u0004\u0012\u00020B\u0018\u00010\u0019\u0012\n\b\u0002\u0010D\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010E\u001a\u0004\u0018\u00010\t\u0012\u0010\b\u0002\u0010F\u001a\n\u0012\u0004\u0012\u00020G\u0018\u00010\u0019¢\u0006\u0002\u0010HJ\f\u0010\u008a\u0001\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\f\u0010\u008b\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010\u008c\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010\u008d\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010\u008e\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u0011\u0010\u008f\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\u0011\u0010\u0090\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\f\u0010\u0091\u0001\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u0011\u0010\u0092\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\u0012\u0010\u0093\u0001\u001a\n\u0012\u0004\u0012\u00020\u001a\u0018\u00010\u0019HÆ\u0003J\u0012\u0010\u0094\u0001\u001a\n\u0012\u0004\u0012\u00020\u001a\u0018\u00010\u0019HÆ\u0003J\f\u0010\u0095\u0001\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0011\u0010\u0096\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\u0011\u0010\u0097\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\u0011\u0010\u0098\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\f\u0010\u0099\u0001\u001a\u0004\u0018\u00010 HÆ\u0003J\f\u0010\u009a\u0001\u001a\u0004\u0018\u00010 HÆ\u0003J\f\u0010\u009b\u0001\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u0011\u0010\u009c\u0001\u001a\u0004\u0018\u00010$HÆ\u0003¢\u0006\u0002\u0010iJ\f\u0010\u009d\u0001\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\f\u0010\u009e\u0001\u001a\u0004\u0018\u00010'HÆ\u0003J\f\u0010\u009f\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010 \u0001\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\f\u0010¡\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010¢\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010£\u0001\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\f\u0010¤\u0001\u001a\u0004\u0018\u00010'HÆ\u0003J\f\u0010¥\u0001\u001a\u0004\u0018\u00010.HÆ\u0003J\u0011\u0010¦\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\u0011\u0010§\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\u0011\u0010¨\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\f\u0010©\u0001\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u0011\u0010ª\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\u0011\u0010«\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\f\u0010¬\u0001\u001a\u0004\u0018\u000105HÆ\u0003J\f\u0010\u00ad\u0001\u001a\u0004\u0018\u00010'HÆ\u0003J\f\u0010®\u0001\u001a\u0004\u0018\u00010'HÆ\u0003J\u0011\u0010¯\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\f\u0010°\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u0011\u0010±\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\f\u0010²\u0001\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\f\u0010³\u0001\u001a\u0004\u0018\u00010=HÆ\u0003J\f\u0010´\u0001\u001a\u0004\u0018\u00010?HÆ\u0003J\f\u0010µ\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010¶\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u0012\u0010·\u0001\u001a\n\u0012\u0004\u0012\u00020B\u0018\u00010\u0019HÆ\u0003J\u0012\u0010¸\u0001\u001a\n\u0012\u0004\u0012\u00020B\u0018\u00010\u0019HÆ\u0003J\f\u0010¹\u0001\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u0011\u0010º\u0001\u001a\u0004\u0018\u00010\tHÆ\u0003¢\u0006\u0002\u0010NJ\u0012\u0010»\u0001\u001a\n\u0012\u0004\u0012\u00020G\u0018\u00010\u0019HÆ\u0003J\f\u0010¼\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010½\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010¾\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\f\u0010¿\u0001\u001a\u0004\u0018\u00010\u000bHÆ\u0003J¶\u0005\u0010À\u0001\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u001a\u0018\u00010\u00192\u0010\b\u0002\u0010\u001b\u001a\n\u0012\u0004\u0012\u00020\u001a\u0018\u00010\u00192\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010 2\n\b\u0002\u0010!\u001a\u0004\u0018\u00010 2\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010#\u001a\u0004\u0018\u00010$2\n\b\u0002\u0010%\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010&\u001a\u0004\u0018\u00010'2\n\b\u0002\u0010(\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010+\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010,\u001a\u0004\u0018\u00010'2\n\b\u0002\u0010-\u001a\u0004\u0018\u00010.2\n\b\u0002\u0010/\u001a\u0004\u0018\u00010\t2\n\b\u0002\u00100\u001a\u0004\u0018\u00010\t2\n\b\u0002\u00101\u001a\u0004\u0018\u00010\t2\n\b\u0002\u00102\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00103\u001a\u0004\u0018\u00010\t2\n\b\u0002\u00104\u001a\u0004\u0018\u0001052\n\b\u0002\u00106\u001a\u0004\u0018\u00010'2\n\b\u0002\u00107\u001a\u0004\u0018\u00010'2\n\b\u0002\u00108\u001a\u0004\u0018\u00010\t2\n\b\u0002\u00109\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010:\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010;\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010<\u001a\u0004\u0018\u00010=2\n\b\u0002\u0010>\u001a\u0004\u0018\u00010?2\n\b\u0002\u0010@\u001a\u0004\u0018\u00010\u000b2\u0010\b\u0002\u0010A\u001a\n\u0012\u0004\u0012\u00020B\u0018\u00010\u00192\u0010\b\u0002\u0010C\u001a\n\u0012\u0004\u0012\u00020B\u0018\u00010\u00192\n\b\u0002\u0010D\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010E\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u0010F\u001a\n\u0012\u0004\u0012\u00020G\u0018\u00010\u0019HÆ\u0001¢\u0006\u0003\u0010Á\u0001J\u0015\u0010Â\u0001\u001a\u00020$2\t\u0010Ã\u0001\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\n\u0010Ä\u0001\u001a\u00020\tHÖ\u0001J\n\u0010Å\u0001\u001a\u00020\u0007HÖ\u0001R\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bI\u0010JR\u0018\u0010)\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bK\u0010LR\u001a\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\bM\u0010NR\u001a\u00103\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\bP\u0010NR\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bQ\u0010LR\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bR\u0010LR\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bS\u0010LR\u0018\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bT\u0010LR\u0018\u0010\f\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bU\u0010LR\u0018\u0010\r\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bV\u0010LR\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bW\u0010LR\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bX\u0010LR\u001a\u0010\u0014\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\bY\u0010NR\u001a\u00101\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\bZ\u0010NR\u0018\u00102\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b[\u0010JR\u0018\u0010(\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\\\u0010LR\u001a\u0010\u0015\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\b]\u0010NR\u0018\u0010\u0016\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b^\u0010JR\u001a\u0010\u0017\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\b_\u0010NR\u001e\u0010C\u001a\n\u0012\u0004\u0012\u00020B\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b`\u0010aR\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bb\u0010cR\u001e\u0010\u001b\u001a\n\u0012\u0004\u0012\u00020\u001a\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bd\u0010aR\u001e\u0010F\u001a\n\u0012\u0004\u0012\u00020G\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\be\u0010aR\u001a\u0010\u001d\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\bf\u0010NR\u001a\u0010\u001e\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\bg\u0010NR\u001e\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u001a\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bh\u0010aR\u0018\u0010@\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b@\u0010LR\u001a\u0010#\u001a\u0004\u0018\u00010$8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010j\u001a\u0004\b#\u0010iR\u0018\u0010\u0013\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010LR\u0018\u0010*\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b*\u0010LR\u0018\u0010<\u001a\u0004\u0018\u00010=8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bk\u0010lR\u0018\u00106\u001a\u0004\u0018\u00010'8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bm\u0010nR\u0018\u00109\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bo\u0010LR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bp\u0010qR\u001a\u00108\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\br\u0010NR\u0018\u00104\u001a\u0004\u0018\u0001058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bs\u0010tR\u001a\u00100\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\bu\u0010NR\u001e\u0010A\u001a\n\u0012\u0004\u0012\u00020B\u0018\u00010\u00198\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bv\u0010aR\u0018\u0010\u001f\u001a\u0004\u0018\u00010 8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bw\u0010xR\u0018\u0010;\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\by\u0010JR\u0018\u0010%\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bz\u0010JR\u0018\u0010&\u001a\u0004\u0018\u00010'8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b{\u0010nR\u001a\u0010E\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010O\u001a\u0004\b|\u0010NR\u0018\u0010,\u001a\u0004\u0018\u00010'8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b}\u0010nR\u0018\u0010>\u001a\u0004\u0018\u00010?8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b~\u0010\u007fR\u001b\u0010:\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\u000b\n\u0002\u0010O\u001a\u0005\b\u0080\u0001\u0010NR\u0019\u0010D\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\t\n\u0000\u001a\u0005\b\u0081\u0001\u0010JR\u0019\u0010\"\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\t\n\u0000\u001a\u0005\b\u0082\u0001\u0010JR\u0019\u0010+\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\t\n\u0000\u001a\u0005\b\u0083\u0001\u0010JR\u001a\u0010-\u001a\u0004\u0018\u00010.8\u0006X\u0087\u0004¢\u0006\n\n\u0000\u001a\u0006\b\u0084\u0001\u0010\u0085\u0001R\u0019\u00107\u001a\u0004\u0018\u00010'8\u0006X\u0087\u0004¢\u0006\t\n\u0000\u001a\u0005\b\u0086\u0001\u0010nR\u0019\u0010!\u001a\u0004\u0018\u00010 8\u0006X\u0087\u0004¢\u0006\t\n\u0000\u001a\u0005\b\u0087\u0001\u0010xR\u001b\u0010/\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\u000b\n\u0002\u0010O\u001a\u0005\b\u0088\u0001\u0010NR\u001b\u0010\u001c\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\u000b\n\u0002\u0010O\u001a\u0005\b\u0089\u0001\u0010N¨\u0006È\u0001"}, d2 = {"Lcom/vk/sdk/api/video/dto/VideoVideoFull;", "", "files", "Lcom/vk/sdk/api/video/dto/VideoVideoFiles;", "liveSettings", "Lcom/vk/sdk/api/video/dto/VideoLiveSettings;", "accessKey", "", "addingDate", "", "canComment", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "canEdit", "canLike", "canRepost", "canSubscribe", "canAddToFaves", "canAdd", "canAttachLink", "isPrivate", "comments", "date", "description", "duration", "image", "", "Lcom/vk/sdk/api/video/dto/VideoVideoImage;", "firstFrame", ViewHierarchyConstants.DIMENSION_WIDTH_KEY, ViewHierarchyConstants.DIMENSION_HEIGHT_KEY, "id", "ownerId", "Lcom/vk/dto/common/id/UserId;", "userId", "title", "isFavorite", "", VineCardUtils.PLAYER_CARD, "processing", "Lcom/vk/sdk/api/base/dto/BasePropertyExists;", "converting", "added", "isSubscribed", "trackCode", "repeat", "type", "Lcom/vk/sdk/api/video/dto/VideoVideoFull$Type;", "views", "localViews", "contentRestricted", "contentRestrictedMessage", "balance", "liveStatus", "Lcom/vk/sdk/api/video/dto/VideoVideoFull$LiveStatus;", WebSocketManager.GROUP_LIVE, "upcoming", "liveStartTime", "liveNotify", "spectators", "platform", "likes", "Lcom/vk/sdk/api/base/dto/BaseLikes;", "reposts", "Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;", "isExplicit", "mainArtists", "Lcom/vk/sdk/api/audio/dto/AudioArtist;", "featuredArtists", "subtitle", "releaseDate", "genres", "Lcom/vk/sdk/api/audio/dto/AudioGenre;", "(Lcom/vk/sdk/api/video/dto/VideoVideoFiles;Lcom/vk/sdk/api/video/dto/VideoLiveSettings;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Lcom/vk/sdk/api/video/dto/VideoVideoFull$Type;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/video/dto/VideoVideoFull$LiveStatus;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLikes;Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;Ljava/util/List;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;)V", "getAccessKey", "()Ljava/lang/String;", "getAdded", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getAddingDate", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getBalance", "getCanAdd", "getCanAddToFaves", "getCanAttachLink", "getCanComment", "getCanEdit", "getCanLike", "getCanRepost", "getCanSubscribe", "getComments", "getContentRestricted", "getContentRestrictedMessage", "getConverting", "getDate", "getDescription", "getDuration", "getFeaturedArtists", "()Ljava/util/List;", "getFiles", "()Lcom/vk/sdk/api/video/dto/VideoVideoFiles;", "getFirstFrame", "getGenres", "getHeight", "getId", "getImage", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getLikes", "()Lcom/vk/sdk/api/base/dto/BaseLikes;", "getLive", "()Lcom/vk/sdk/api/base/dto/BasePropertyExists;", "getLiveNotify", "getLiveSettings", "()Lcom/vk/sdk/api/video/dto/VideoLiveSettings;", "getLiveStartTime", "getLiveStatus", "()Lcom/vk/sdk/api/video/dto/VideoVideoFull$LiveStatus;", "getLocalViews", "getMainArtists", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPlatform", "getPlayer", "getProcessing", "getReleaseDate", "getRepeat", "getReposts", "()Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;", "getSpectators", "getSubtitle", "getTitle", "getTrackCode", "getType", "()Lcom/vk/sdk/api/video/dto/VideoVideoFull$Type;", "getUpcoming", "getUserId", "getViews", "getWidth", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component24", "component25", "component26", "component27", "component28", "component29", "component3", "component30", "component31", "component32", "component33", "component34", "component35", "component36", "component37", "component38", "component39", "component4", "component40", "component41", "component42", "component43", "component44", "component45", "component46", "component47", "component48", "component49", "component5", "component50", "component51", "component52", "component53", "component54", "component6", "component7", "component8", "component9", "copy", "(Lcom/vk/sdk/api/video/dto/VideoVideoFiles;Lcom/vk/sdk/api/video/dto/VideoLiveSettings;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Lcom/vk/sdk/api/video/dto/VideoVideoFull$Type;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/video/dto/VideoVideoFull$LiveStatus;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseLikes;Lcom/vk/sdk/api/base/dto/BaseRepostsInfo;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;Ljava/util/List;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;)Lcom/vk/sdk/api/video/dto/VideoVideoFull;", "equals", "other", "hashCode", "toString", "LiveStatus", "Type", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class VideoVideoFull {

    @SerializedName("access_key")
    private final String accessKey;

    @SerializedName("added")
    private final BaseBoolInt added;

    @SerializedName("adding_date")
    private final Integer addingDate;

    @SerializedName("balance")
    private final Integer balance;

    @SerializedName("can_add")
    private final BaseBoolInt canAdd;

    @SerializedName("can_add_to_faves")
    private final BaseBoolInt canAddToFaves;

    @SerializedName("can_attach_link")
    private final BaseBoolInt canAttachLink;

    @SerializedName("can_comment")
    private final BaseBoolInt canComment;

    @SerializedName("can_edit")
    private final BaseBoolInt canEdit;

    @SerializedName("can_like")
    private final BaseBoolInt canLike;

    @SerializedName("can_repost")
    private final BaseBoolInt canRepost;

    @SerializedName("can_subscribe")
    private final BaseBoolInt canSubscribe;

    @SerializedName("comments")
    private final Integer comments;

    @SerializedName("content_restricted")
    private final Integer contentRestricted;

    @SerializedName("content_restricted_message")
    private final String contentRestrictedMessage;

    @SerializedName("converting")
    private final BaseBoolInt converting;

    @SerializedName("date")
    private final Integer date;

    @SerializedName("description")
    private final String description;

    @SerializedName("duration")
    private final Integer duration;

    @SerializedName("featured_artists")
    private final List<AudioArtist> featuredArtists;

    @SerializedName("files")
    private final VideoVideoFiles files;

    @SerializedName("first_frame")
    private final List<VideoVideoImage> firstFrame;

    @SerializedName("genres")
    private final List<AudioGenre> genres;

    @SerializedName(ViewHierarchyConstants.DIMENSION_HEIGHT_KEY)
    private final Integer height;

    @SerializedName("id")
    private final Integer id;

    @SerializedName("image")
    private final List<VideoVideoImage> image;

    @SerializedName("is_explicit")
    private final BaseBoolInt isExplicit;

    @SerializedName("is_favorite")
    private final Boolean isFavorite;

    @SerializedName("is_private")
    private final BaseBoolInt isPrivate;

    @SerializedName("is_subscribed")
    private final BaseBoolInt isSubscribed;

    @SerializedName("likes")
    private final BaseLikes likes;

    @SerializedName(WebSocketManager.GROUP_LIVE)
    private final BasePropertyExists live;

    @SerializedName("live_notify")
    private final BaseBoolInt liveNotify;

    @SerializedName("live_settings")
    private final VideoLiveSettings liveSettings;

    @SerializedName("live_start_time")
    private final Integer liveStartTime;

    @SerializedName("live_status")
    private final LiveStatus liveStatus;

    @SerializedName("local_views")
    private final Integer localViews;

    @SerializedName("main_artists")
    private final List<AudioArtist> mainArtists;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("platform")
    private final String platform;

    @SerializedName(VineCardUtils.PLAYER_CARD)
    private final String player;

    @SerializedName("processing")
    private final BasePropertyExists processing;

    @SerializedName("release_date")
    private final Integer releaseDate;

    @SerializedName("repeat")
    private final BasePropertyExists repeat;

    @SerializedName("reposts")
    private final BaseRepostsInfo reposts;

    @SerializedName("spectators")
    private final Integer spectators;

    @SerializedName("subtitle")
    private final String subtitle;

    @SerializedName("title")
    private final String title;

    @SerializedName("track_code")
    private final String trackCode;

    @SerializedName("type")
    private final Type type;

    @SerializedName("upcoming")
    private final BasePropertyExists upcoming;

    @SerializedName("user_id")
    private final UserId userId;

    @SerializedName("views")
    private final Integer views;

    @SerializedName(ViewHierarchyConstants.DIMENSION_WIDTH_KEY)
    private final Integer width;

    public VideoVideoFull() {
        this(null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, -1, 4194303, null);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final VideoVideoFiles getFiles() {
        return this.files;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final BaseBoolInt getCanAddToFaves() {
        return this.canAddToFaves;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final BaseBoolInt getCanAdd() {
        return this.canAdd;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final BaseBoolInt getCanAttachLink() {
        return this.canAttachLink;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final BaseBoolInt getIsPrivate() {
        return this.isPrivate;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final Integer getComments() {
        return this.comments;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Integer getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final String getDescription() {
        return this.description;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final Integer getDuration() {
        return this.duration;
    }

    public final List<VideoVideoImage> component18() {
        return this.image;
    }

    public final List<VideoVideoImage> component19() {
        return this.firstFrame;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final VideoLiveSettings getLiveSettings() {
        return this.liveSettings;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final Integer getWidth() {
        return this.width;
    }

    /* JADX INFO: renamed from: component21, reason: from getter */
    public final Integer getHeight() {
        return this.height;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component24, reason: from getter */
    public final UserId getUserId() {
        return this.userId;
    }

    /* JADX INFO: renamed from: component25, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component26, reason: from getter */
    public final Boolean getIsFavorite() {
        return this.isFavorite;
    }

    /* JADX INFO: renamed from: component27, reason: from getter */
    public final String getPlayer() {
        return this.player;
    }

    /* JADX INFO: renamed from: component28, reason: from getter */
    public final BasePropertyExists getProcessing() {
        return this.processing;
    }

    /* JADX INFO: renamed from: component29, reason: from getter */
    public final BaseBoolInt getConverting() {
        return this.converting;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getAccessKey() {
        return this.accessKey;
    }

    /* JADX INFO: renamed from: component30, reason: from getter */
    public final BaseBoolInt getAdded() {
        return this.added;
    }

    /* JADX INFO: renamed from: component31, reason: from getter */
    public final BaseBoolInt getIsSubscribed() {
        return this.isSubscribed;
    }

    /* JADX INFO: renamed from: component32, reason: from getter */
    public final String getTrackCode() {
        return this.trackCode;
    }

    /* JADX INFO: renamed from: component33, reason: from getter */
    public final BasePropertyExists getRepeat() {
        return this.repeat;
    }

    /* JADX INFO: renamed from: component34, reason: from getter */
    public final Type getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component35, reason: from getter */
    public final Integer getViews() {
        return this.views;
    }

    /* JADX INFO: renamed from: component36, reason: from getter */
    public final Integer getLocalViews() {
        return this.localViews;
    }

    /* JADX INFO: renamed from: component37, reason: from getter */
    public final Integer getContentRestricted() {
        return this.contentRestricted;
    }

    /* JADX INFO: renamed from: component38, reason: from getter */
    public final String getContentRestrictedMessage() {
        return this.contentRestrictedMessage;
    }

    /* JADX INFO: renamed from: component39, reason: from getter */
    public final Integer getBalance() {
        return this.balance;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getAddingDate() {
        return this.addingDate;
    }

    /* JADX INFO: renamed from: component40, reason: from getter */
    public final LiveStatus getLiveStatus() {
        return this.liveStatus;
    }

    /* JADX INFO: renamed from: component41, reason: from getter */
    public final BasePropertyExists getLive() {
        return this.live;
    }

    /* JADX INFO: renamed from: component42, reason: from getter */
    public final BasePropertyExists getUpcoming() {
        return this.upcoming;
    }

    /* JADX INFO: renamed from: component43, reason: from getter */
    public final Integer getLiveStartTime() {
        return this.liveStartTime;
    }

    /* JADX INFO: renamed from: component44, reason: from getter */
    public final BaseBoolInt getLiveNotify() {
        return this.liveNotify;
    }

    /* JADX INFO: renamed from: component45, reason: from getter */
    public final Integer getSpectators() {
        return this.spectators;
    }

    /* JADX INFO: renamed from: component46, reason: from getter */
    public final String getPlatform() {
        return this.platform;
    }

    /* JADX INFO: renamed from: component47, reason: from getter */
    public final BaseLikes getLikes() {
        return this.likes;
    }

    /* JADX INFO: renamed from: component48, reason: from getter */
    public final BaseRepostsInfo getReposts() {
        return this.reposts;
    }

    /* JADX INFO: renamed from: component49, reason: from getter */
    public final BaseBoolInt getIsExplicit() {
        return this.isExplicit;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final BaseBoolInt getCanComment() {
        return this.canComment;
    }

    public final List<AudioArtist> component50() {
        return this.mainArtists;
    }

    public final List<AudioArtist> component51() {
        return this.featuredArtists;
    }

    /* JADX INFO: renamed from: component52, reason: from getter */
    public final String getSubtitle() {
        return this.subtitle;
    }

    /* JADX INFO: renamed from: component53, reason: from getter */
    public final Integer getReleaseDate() {
        return this.releaseDate;
    }

    public final List<AudioGenre> component54() {
        return this.genres;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final BaseBoolInt getCanEdit() {
        return this.canEdit;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final BaseBoolInt getCanLike() {
        return this.canLike;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final BaseBoolInt getCanRepost() {
        return this.canRepost;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final BaseBoolInt getCanSubscribe() {
        return this.canSubscribe;
    }

    public final VideoVideoFull copy(VideoVideoFiles files, VideoLiveSettings liveSettings, String accessKey, Integer addingDate, BaseBoolInt canComment, BaseBoolInt canEdit, BaseBoolInt canLike, BaseBoolInt canRepost, BaseBoolInt canSubscribe, BaseBoolInt canAddToFaves, BaseBoolInt canAdd, BaseBoolInt canAttachLink, BaseBoolInt isPrivate, Integer comments, Integer date, String description, Integer duration, List<VideoVideoImage> image, List<VideoVideoImage> firstFrame, Integer width, Integer height, Integer id, UserId ownerId, UserId userId, String title, Boolean isFavorite, String player, BasePropertyExists processing, BaseBoolInt converting, BaseBoolInt added, BaseBoolInt isSubscribed, String trackCode, BasePropertyExists repeat, Type type, Integer views, Integer localViews, Integer contentRestricted, String contentRestrictedMessage, Integer balance, LiveStatus liveStatus, BasePropertyExists live, BasePropertyExists upcoming, Integer liveStartTime, BaseBoolInt liveNotify, Integer spectators, String platform, BaseLikes likes, BaseRepostsInfo reposts, BaseBoolInt isExplicit, List<AudioArtist> mainArtists, List<AudioArtist> featuredArtists, String subtitle, Integer releaseDate, List<AudioGenre> genres) {
        return new VideoVideoFull(files, liveSettings, accessKey, addingDate, canComment, canEdit, canLike, canRepost, canSubscribe, canAddToFaves, canAdd, canAttachLink, isPrivate, comments, date, description, duration, image, firstFrame, width, height, id, ownerId, userId, title, isFavorite, player, processing, converting, added, isSubscribed, trackCode, repeat, type, views, localViews, contentRestricted, contentRestrictedMessage, balance, liveStatus, live, upcoming, liveStartTime, liveNotify, spectators, platform, likes, reposts, isExplicit, mainArtists, featuredArtists, subtitle, releaseDate, genres);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof VideoVideoFull)) {
            return false;
        }
        VideoVideoFull videoVideoFull = (VideoVideoFull) other;
        return Intrinsics.areEqual(this.files, videoVideoFull.files) && Intrinsics.areEqual(this.liveSettings, videoVideoFull.liveSettings) && Intrinsics.areEqual(this.accessKey, videoVideoFull.accessKey) && Intrinsics.areEqual(this.addingDate, videoVideoFull.addingDate) && this.canComment == videoVideoFull.canComment && this.canEdit == videoVideoFull.canEdit && this.canLike == videoVideoFull.canLike && this.canRepost == videoVideoFull.canRepost && this.canSubscribe == videoVideoFull.canSubscribe && this.canAddToFaves == videoVideoFull.canAddToFaves && this.canAdd == videoVideoFull.canAdd && this.canAttachLink == videoVideoFull.canAttachLink && this.isPrivate == videoVideoFull.isPrivate && Intrinsics.areEqual(this.comments, videoVideoFull.comments) && Intrinsics.areEqual(this.date, videoVideoFull.date) && Intrinsics.areEqual(this.description, videoVideoFull.description) && Intrinsics.areEqual(this.duration, videoVideoFull.duration) && Intrinsics.areEqual(this.image, videoVideoFull.image) && Intrinsics.areEqual(this.firstFrame, videoVideoFull.firstFrame) && Intrinsics.areEqual(this.width, videoVideoFull.width) && Intrinsics.areEqual(this.height, videoVideoFull.height) && Intrinsics.areEqual(this.id, videoVideoFull.id) && Intrinsics.areEqual(this.ownerId, videoVideoFull.ownerId) && Intrinsics.areEqual(this.userId, videoVideoFull.userId) && Intrinsics.areEqual(this.title, videoVideoFull.title) && Intrinsics.areEqual(this.isFavorite, videoVideoFull.isFavorite) && Intrinsics.areEqual(this.player, videoVideoFull.player) && this.processing == videoVideoFull.processing && this.converting == videoVideoFull.converting && this.added == videoVideoFull.added && this.isSubscribed == videoVideoFull.isSubscribed && Intrinsics.areEqual(this.trackCode, videoVideoFull.trackCode) && this.repeat == videoVideoFull.repeat && this.type == videoVideoFull.type && Intrinsics.areEqual(this.views, videoVideoFull.views) && Intrinsics.areEqual(this.localViews, videoVideoFull.localViews) && Intrinsics.areEqual(this.contentRestricted, videoVideoFull.contentRestricted) && Intrinsics.areEqual(this.contentRestrictedMessage, videoVideoFull.contentRestrictedMessage) && Intrinsics.areEqual(this.balance, videoVideoFull.balance) && this.liveStatus == videoVideoFull.liveStatus && this.live == videoVideoFull.live && this.upcoming == videoVideoFull.upcoming && Intrinsics.areEqual(this.liveStartTime, videoVideoFull.liveStartTime) && this.liveNotify == videoVideoFull.liveNotify && Intrinsics.areEqual(this.spectators, videoVideoFull.spectators) && Intrinsics.areEqual(this.platform, videoVideoFull.platform) && Intrinsics.areEqual(this.likes, videoVideoFull.likes) && Intrinsics.areEqual(this.reposts, videoVideoFull.reposts) && this.isExplicit == videoVideoFull.isExplicit && Intrinsics.areEqual(this.mainArtists, videoVideoFull.mainArtists) && Intrinsics.areEqual(this.featuredArtists, videoVideoFull.featuredArtists) && Intrinsics.areEqual(this.subtitle, videoVideoFull.subtitle) && Intrinsics.areEqual(this.releaseDate, videoVideoFull.releaseDate) && Intrinsics.areEqual(this.genres, videoVideoFull.genres);
    }

    public int hashCode() {
        VideoVideoFiles videoVideoFiles = this.files;
        int iHashCode = (videoVideoFiles == null ? 0 : videoVideoFiles.hashCode()) * 31;
        VideoLiveSettings videoLiveSettings = this.liveSettings;
        int iHashCode2 = (iHashCode + (videoLiveSettings == null ? 0 : videoLiveSettings.hashCode())) * 31;
        String str = this.accessKey;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        Integer num = this.addingDate;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        BaseBoolInt baseBoolInt = this.canComment;
        int iHashCode5 = (iHashCode4 + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        BaseBoolInt baseBoolInt2 = this.canEdit;
        int iHashCode6 = (iHashCode5 + (baseBoolInt2 == null ? 0 : baseBoolInt2.hashCode())) * 31;
        BaseBoolInt baseBoolInt3 = this.canLike;
        int iHashCode7 = (iHashCode6 + (baseBoolInt3 == null ? 0 : baseBoolInt3.hashCode())) * 31;
        BaseBoolInt baseBoolInt4 = this.canRepost;
        int iHashCode8 = (iHashCode7 + (baseBoolInt4 == null ? 0 : baseBoolInt4.hashCode())) * 31;
        BaseBoolInt baseBoolInt5 = this.canSubscribe;
        int iHashCode9 = (iHashCode8 + (baseBoolInt5 == null ? 0 : baseBoolInt5.hashCode())) * 31;
        BaseBoolInt baseBoolInt6 = this.canAddToFaves;
        int iHashCode10 = (iHashCode9 + (baseBoolInt6 == null ? 0 : baseBoolInt6.hashCode())) * 31;
        BaseBoolInt baseBoolInt7 = this.canAdd;
        int iHashCode11 = (iHashCode10 + (baseBoolInt7 == null ? 0 : baseBoolInt7.hashCode())) * 31;
        BaseBoolInt baseBoolInt8 = this.canAttachLink;
        int iHashCode12 = (iHashCode11 + (baseBoolInt8 == null ? 0 : baseBoolInt8.hashCode())) * 31;
        BaseBoolInt baseBoolInt9 = this.isPrivate;
        int iHashCode13 = (iHashCode12 + (baseBoolInt9 == null ? 0 : baseBoolInt9.hashCode())) * 31;
        Integer num2 = this.comments;
        int iHashCode14 = (iHashCode13 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.date;
        int iHashCode15 = (iHashCode14 + (num3 == null ? 0 : num3.hashCode())) * 31;
        String str2 = this.description;
        int iHashCode16 = (iHashCode15 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Integer num4 = this.duration;
        int iHashCode17 = (iHashCode16 + (num4 == null ? 0 : num4.hashCode())) * 31;
        List<VideoVideoImage> list = this.image;
        int iHashCode18 = (iHashCode17 + (list == null ? 0 : list.hashCode())) * 31;
        List<VideoVideoImage> list2 = this.firstFrame;
        int iHashCode19 = (iHashCode18 + (list2 == null ? 0 : list2.hashCode())) * 31;
        Integer num5 = this.width;
        int iHashCode20 = (iHashCode19 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.height;
        int iHashCode21 = (iHashCode20 + (num6 == null ? 0 : num6.hashCode())) * 31;
        Integer num7 = this.id;
        int iHashCode22 = (iHashCode21 + (num7 == null ? 0 : num7.hashCode())) * 31;
        UserId userId = this.ownerId;
        int iHashCode23 = (iHashCode22 + (userId == null ? 0 : userId.hashCode())) * 31;
        UserId userId2 = this.userId;
        int iHashCode24 = (iHashCode23 + (userId2 == null ? 0 : userId2.hashCode())) * 31;
        String str3 = this.title;
        int iHashCode25 = (iHashCode24 + (str3 == null ? 0 : str3.hashCode())) * 31;
        Boolean bool = this.isFavorite;
        int iHashCode26 = (iHashCode25 + (bool == null ? 0 : bool.hashCode())) * 31;
        String str4 = this.player;
        int iHashCode27 = (iHashCode26 + (str4 == null ? 0 : str4.hashCode())) * 31;
        BasePropertyExists basePropertyExists = this.processing;
        int iHashCode28 = (iHashCode27 + (basePropertyExists == null ? 0 : basePropertyExists.hashCode())) * 31;
        BaseBoolInt baseBoolInt10 = this.converting;
        int iHashCode29 = (iHashCode28 + (baseBoolInt10 == null ? 0 : baseBoolInt10.hashCode())) * 31;
        BaseBoolInt baseBoolInt11 = this.added;
        int iHashCode30 = (iHashCode29 + (baseBoolInt11 == null ? 0 : baseBoolInt11.hashCode())) * 31;
        BaseBoolInt baseBoolInt12 = this.isSubscribed;
        int iHashCode31 = (iHashCode30 + (baseBoolInt12 == null ? 0 : baseBoolInt12.hashCode())) * 31;
        String str5 = this.trackCode;
        int iHashCode32 = (iHashCode31 + (str5 == null ? 0 : str5.hashCode())) * 31;
        BasePropertyExists basePropertyExists2 = this.repeat;
        int iHashCode33 = (iHashCode32 + (basePropertyExists2 == null ? 0 : basePropertyExists2.hashCode())) * 31;
        Type type = this.type;
        int iHashCode34 = (iHashCode33 + (type == null ? 0 : type.hashCode())) * 31;
        Integer num8 = this.views;
        int iHashCode35 = (iHashCode34 + (num8 == null ? 0 : num8.hashCode())) * 31;
        Integer num9 = this.localViews;
        int iHashCode36 = (iHashCode35 + (num9 == null ? 0 : num9.hashCode())) * 31;
        Integer num10 = this.contentRestricted;
        int iHashCode37 = (iHashCode36 + (num10 == null ? 0 : num10.hashCode())) * 31;
        String str6 = this.contentRestrictedMessage;
        int iHashCode38 = (iHashCode37 + (str6 == null ? 0 : str6.hashCode())) * 31;
        Integer num11 = this.balance;
        int iHashCode39 = (iHashCode38 + (num11 == null ? 0 : num11.hashCode())) * 31;
        LiveStatus liveStatus = this.liveStatus;
        int iHashCode40 = (iHashCode39 + (liveStatus == null ? 0 : liveStatus.hashCode())) * 31;
        BasePropertyExists basePropertyExists3 = this.live;
        int iHashCode41 = (iHashCode40 + (basePropertyExists3 == null ? 0 : basePropertyExists3.hashCode())) * 31;
        BasePropertyExists basePropertyExists4 = this.upcoming;
        int iHashCode42 = (iHashCode41 + (basePropertyExists4 == null ? 0 : basePropertyExists4.hashCode())) * 31;
        Integer num12 = this.liveStartTime;
        int iHashCode43 = (iHashCode42 + (num12 == null ? 0 : num12.hashCode())) * 31;
        BaseBoolInt baseBoolInt13 = this.liveNotify;
        int iHashCode44 = (iHashCode43 + (baseBoolInt13 == null ? 0 : baseBoolInt13.hashCode())) * 31;
        Integer num13 = this.spectators;
        int iHashCode45 = (iHashCode44 + (num13 == null ? 0 : num13.hashCode())) * 31;
        String str7 = this.platform;
        int iHashCode46 = (iHashCode45 + (str7 == null ? 0 : str7.hashCode())) * 31;
        BaseLikes baseLikes = this.likes;
        int iHashCode47 = (iHashCode46 + (baseLikes == null ? 0 : baseLikes.hashCode())) * 31;
        BaseRepostsInfo baseRepostsInfo = this.reposts;
        int iHashCode48 = (iHashCode47 + (baseRepostsInfo == null ? 0 : baseRepostsInfo.hashCode())) * 31;
        BaseBoolInt baseBoolInt14 = this.isExplicit;
        int iHashCode49 = (iHashCode48 + (baseBoolInt14 == null ? 0 : baseBoolInt14.hashCode())) * 31;
        List<AudioArtist> list3 = this.mainArtists;
        int iHashCode50 = (iHashCode49 + (list3 == null ? 0 : list3.hashCode())) * 31;
        List<AudioArtist> list4 = this.featuredArtists;
        int iHashCode51 = (iHashCode50 + (list4 == null ? 0 : list4.hashCode())) * 31;
        String str8 = this.subtitle;
        int iHashCode52 = (iHashCode51 + (str8 == null ? 0 : str8.hashCode())) * 31;
        Integer num14 = this.releaseDate;
        int iHashCode53 = (iHashCode52 + (num14 == null ? 0 : num14.hashCode())) * 31;
        List<AudioGenre> list5 = this.genres;
        return iHashCode53 + (list5 != null ? list5.hashCode() : 0);
    }

    public String toString() {
        return "VideoVideoFull(files=" + this.files + ", liveSettings=" + this.liveSettings + ", accessKey=" + this.accessKey + ", addingDate=" + this.addingDate + ", canComment=" + this.canComment + ", canEdit=" + this.canEdit + ", canLike=" + this.canLike + ", canRepost=" + this.canRepost + ", canSubscribe=" + this.canSubscribe + ", canAddToFaves=" + this.canAddToFaves + ", canAdd=" + this.canAdd + ", canAttachLink=" + this.canAttachLink + ", isPrivate=" + this.isPrivate + ", comments=" + this.comments + ", date=" + this.date + ", description=" + this.description + ", duration=" + this.duration + ", image=" + this.image + ", firstFrame=" + this.firstFrame + ", width=" + this.width + ", height=" + this.height + ", id=" + this.id + ", ownerId=" + this.ownerId + ", userId=" + this.userId + ", title=" + this.title + ", isFavorite=" + this.isFavorite + ", player=" + this.player + ", processing=" + this.processing + ", converting=" + this.converting + ", added=" + this.added + ", isSubscribed=" + this.isSubscribed + ", trackCode=" + this.trackCode + ", repeat=" + this.repeat + ", type=" + this.type + ", views=" + this.views + ", localViews=" + this.localViews + ", contentRestricted=" + this.contentRestricted + ", contentRestrictedMessage=" + this.contentRestrictedMessage + ", balance=" + this.balance + ", liveStatus=" + this.liveStatus + ", live=" + this.live + ", upcoming=" + this.upcoming + ", liveStartTime=" + this.liveStartTime + ", liveNotify=" + this.liveNotify + ", spectators=" + this.spectators + ", platform=" + this.platform + ", likes=" + this.likes + ", reposts=" + this.reposts + ", isExplicit=" + this.isExplicit + ", mainArtists=" + this.mainArtists + ", featuredArtists=" + this.featuredArtists + ", subtitle=" + this.subtitle + ", releaseDate=" + this.releaseDate + ", genres=" + this.genres + ')';
    }

    public VideoVideoFull(VideoVideoFiles videoVideoFiles, VideoLiveSettings videoLiveSettings, String str, Integer num, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, BaseBoolInt baseBoolInt3, BaseBoolInt baseBoolInt4, BaseBoolInt baseBoolInt5, BaseBoolInt baseBoolInt6, BaseBoolInt baseBoolInt7, BaseBoolInt baseBoolInt8, BaseBoolInt baseBoolInt9, Integer num2, Integer num3, String str2, Integer num4, List<VideoVideoImage> list, List<VideoVideoImage> list2, Integer num5, Integer num6, Integer num7, UserId userId, UserId userId2, String str3, Boolean bool, String str4, BasePropertyExists basePropertyExists, BaseBoolInt baseBoolInt10, BaseBoolInt baseBoolInt11, BaseBoolInt baseBoolInt12, String str5, BasePropertyExists basePropertyExists2, Type type, Integer num8, Integer num9, Integer num10, String str6, Integer num11, LiveStatus liveStatus, BasePropertyExists basePropertyExists3, BasePropertyExists basePropertyExists4, Integer num12, BaseBoolInt baseBoolInt13, Integer num13, String str7, BaseLikes baseLikes, BaseRepostsInfo baseRepostsInfo, BaseBoolInt baseBoolInt14, List<AudioArtist> list3, List<AudioArtist> list4, String str8, Integer num14, List<AudioGenre> list5) {
        this.files = videoVideoFiles;
        this.liveSettings = videoLiveSettings;
        this.accessKey = str;
        this.addingDate = num;
        this.canComment = baseBoolInt;
        this.canEdit = baseBoolInt2;
        this.canLike = baseBoolInt3;
        this.canRepost = baseBoolInt4;
        this.canSubscribe = baseBoolInt5;
        this.canAddToFaves = baseBoolInt6;
        this.canAdd = baseBoolInt7;
        this.canAttachLink = baseBoolInt8;
        this.isPrivate = baseBoolInt9;
        this.comments = num2;
        this.date = num3;
        this.description = str2;
        this.duration = num4;
        this.image = list;
        this.firstFrame = list2;
        this.width = num5;
        this.height = num6;
        this.id = num7;
        this.ownerId = userId;
        this.userId = userId2;
        this.title = str3;
        this.isFavorite = bool;
        this.player = str4;
        this.processing = basePropertyExists;
        this.converting = baseBoolInt10;
        this.added = baseBoolInt11;
        this.isSubscribed = baseBoolInt12;
        this.trackCode = str5;
        this.repeat = basePropertyExists2;
        this.type = type;
        this.views = num8;
        this.localViews = num9;
        this.contentRestricted = num10;
        this.contentRestrictedMessage = str6;
        this.balance = num11;
        this.liveStatus = liveStatus;
        this.live = basePropertyExists3;
        this.upcoming = basePropertyExists4;
        this.liveStartTime = num12;
        this.liveNotify = baseBoolInt13;
        this.spectators = num13;
        this.platform = str7;
        this.likes = baseLikes;
        this.reposts = baseRepostsInfo;
        this.isExplicit = baseBoolInt14;
        this.mainArtists = list3;
        this.featuredArtists = list4;
        this.subtitle = str8;
        this.releaseDate = num14;
        this.genres = list5;
    }

    public /* synthetic */ VideoVideoFull(VideoVideoFiles videoVideoFiles, VideoLiveSettings videoLiveSettings, String str, Integer num, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, BaseBoolInt baseBoolInt3, BaseBoolInt baseBoolInt4, BaseBoolInt baseBoolInt5, BaseBoolInt baseBoolInt6, BaseBoolInt baseBoolInt7, BaseBoolInt baseBoolInt8, BaseBoolInt baseBoolInt9, Integer num2, Integer num3, String str2, Integer num4, List list, List list2, Integer num5, Integer num6, Integer num7, UserId userId, UserId userId2, String str3, Boolean bool, String str4, BasePropertyExists basePropertyExists, BaseBoolInt baseBoolInt10, BaseBoolInt baseBoolInt11, BaseBoolInt baseBoolInt12, String str5, BasePropertyExists basePropertyExists2, Type type, Integer num8, Integer num9, Integer num10, String str6, Integer num11, LiveStatus liveStatus, BasePropertyExists basePropertyExists3, BasePropertyExists basePropertyExists4, Integer num12, BaseBoolInt baseBoolInt13, Integer num13, String str7, BaseLikes baseLikes, BaseRepostsInfo baseRepostsInfo, BaseBoolInt baseBoolInt14, List list3, List list4, String str8, Integer num14, List list5, int i, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : videoVideoFiles, (i & 2) != 0 ? null : videoLiveSettings, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : num, (i & 16) != 0 ? null : baseBoolInt, (i & 32) != 0 ? null : baseBoolInt2, (i & 64) != 0 ? null : baseBoolInt3, (i & 128) != 0 ? null : baseBoolInt4, (i & 256) != 0 ? null : baseBoolInt5, (i & 512) != 0 ? null : baseBoolInt6, (i & 1024) != 0 ? null : baseBoolInt7, (i & 2048) != 0 ? null : baseBoolInt8, (i & 4096) != 0 ? null : baseBoolInt9, (i & 8192) != 0 ? null : num2, (i & 16384) != 0 ? null : num3, (i & 32768) != 0 ? null : str2, (i & 65536) != 0 ? null : num4, (i & 131072) != 0 ? null : list, (i & 262144) != 0 ? null : list2, (i & 524288) != 0 ? null : num5, (i & 1048576) != 0 ? null : num6, (i & 2097152) != 0 ? null : num7, (i & 4194304) != 0 ? null : userId, (i & 8388608) != 0 ? null : userId2, (i & 16777216) != 0 ? null : str3, (i & 33554432) != 0 ? null : bool, (i & 67108864) != 0 ? null : str4, (i & 134217728) != 0 ? null : basePropertyExists, (i & DriveFile.MODE_READ_ONLY) != 0 ? null : baseBoolInt10, (i & DriveFile.MODE_WRITE_ONLY) != 0 ? null : baseBoolInt11, (i & 1073741824) != 0 ? null : baseBoolInt12, (i & Integer.MIN_VALUE) != 0 ? null : str5, (i2 & 1) != 0 ? null : basePropertyExists2, (i2 & 2) != 0 ? null : type, (i2 & 4) != 0 ? null : num8, (i2 & 8) != 0 ? null : num9, (i2 & 16) != 0 ? null : num10, (i2 & 32) != 0 ? null : str6, (i2 & 64) != 0 ? null : num11, (i2 & 128) != 0 ? null : liveStatus, (i2 & 256) != 0 ? null : basePropertyExists3, (i2 & 512) != 0 ? null : basePropertyExists4, (i2 & 1024) != 0 ? null : num12, (i2 & 2048) != 0 ? null : baseBoolInt13, (i2 & 4096) != 0 ? null : num13, (i2 & 8192) != 0 ? null : str7, (i2 & 16384) != 0 ? null : baseLikes, (i2 & 32768) != 0 ? null : baseRepostsInfo, (i2 & 65536) != 0 ? null : baseBoolInt14, (i2 & 131072) != 0 ? null : list3, (i2 & 262144) != 0 ? null : list4, (i2 & 524288) != 0 ? null : str8, (i2 & 1048576) != 0 ? null : num14, (i2 & 2097152) != 0 ? null : list5);
    }

    public final VideoVideoFiles getFiles() {
        return this.files;
    }

    public final VideoLiveSettings getLiveSettings() {
        return this.liveSettings;
    }

    public final String getAccessKey() {
        return this.accessKey;
    }

    public final Integer getAddingDate() {
        return this.addingDate;
    }

    public final BaseBoolInt getCanComment() {
        return this.canComment;
    }

    public final BaseBoolInt getCanEdit() {
        return this.canEdit;
    }

    public final BaseBoolInt getCanLike() {
        return this.canLike;
    }

    public final BaseBoolInt getCanRepost() {
        return this.canRepost;
    }

    public final BaseBoolInt getCanSubscribe() {
        return this.canSubscribe;
    }

    public final BaseBoolInt getCanAddToFaves() {
        return this.canAddToFaves;
    }

    public final BaseBoolInt getCanAdd() {
        return this.canAdd;
    }

    public final BaseBoolInt getCanAttachLink() {
        return this.canAttachLink;
    }

    public final BaseBoolInt isPrivate() {
        return this.isPrivate;
    }

    public final Integer getComments() {
        return this.comments;
    }

    public final Integer getDate() {
        return this.date;
    }

    public final String getDescription() {
        return this.description;
    }

    public final Integer getDuration() {
        return this.duration;
    }

    public final List<VideoVideoImage> getImage() {
        return this.image;
    }

    public final List<VideoVideoImage> getFirstFrame() {
        return this.firstFrame;
    }

    public final Integer getWidth() {
        return this.width;
    }

    public final Integer getHeight() {
        return this.height;
    }

    public final Integer getId() {
        return this.id;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final UserId getUserId() {
        return this.userId;
    }

    public final String getTitle() {
        return this.title;
    }

    public final Boolean isFavorite() {
        return this.isFavorite;
    }

    public final String getPlayer() {
        return this.player;
    }

    public final BasePropertyExists getProcessing() {
        return this.processing;
    }

    public final BaseBoolInt getConverting() {
        return this.converting;
    }

    public final BaseBoolInt getAdded() {
        return this.added;
    }

    public final BaseBoolInt isSubscribed() {
        return this.isSubscribed;
    }

    public final String getTrackCode() {
        return this.trackCode;
    }

    public final BasePropertyExists getRepeat() {
        return this.repeat;
    }

    public final Type getType() {
        return this.type;
    }

    public final Integer getViews() {
        return this.views;
    }

    public final Integer getLocalViews() {
        return this.localViews;
    }

    public final Integer getContentRestricted() {
        return this.contentRestricted;
    }

    public final String getContentRestrictedMessage() {
        return this.contentRestrictedMessage;
    }

    public final Integer getBalance() {
        return this.balance;
    }

    public final LiveStatus getLiveStatus() {
        return this.liveStatus;
    }

    public final BasePropertyExists getLive() {
        return this.live;
    }

    public final BasePropertyExists getUpcoming() {
        return this.upcoming;
    }

    public final Integer getLiveStartTime() {
        return this.liveStartTime;
    }

    public final BaseBoolInt getLiveNotify() {
        return this.liveNotify;
    }

    public final Integer getSpectators() {
        return this.spectators;
    }

    public final String getPlatform() {
        return this.platform;
    }

    public final BaseLikes getLikes() {
        return this.likes;
    }

    public final BaseRepostsInfo getReposts() {
        return this.reposts;
    }

    public final BaseBoolInt isExplicit() {
        return this.isExplicit;
    }

    public final List<AudioArtist> getMainArtists() {
        return this.mainArtists;
    }

    public final List<AudioArtist> getFeaturedArtists() {
        return this.featuredArtists;
    }

    public final String getSubtitle() {
        return this.subtitle;
    }

    public final Integer getReleaseDate() {
        return this.releaseDate;
    }

    public final List<AudioGenre> getGenres() {
        return this.genres;
    }

    /* JADX INFO: compiled from: VideoVideoFull.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0007\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\t¨\u0006\n"}, d2 = {"Lcom/vk/sdk/api/video/dto/VideoVideoFull$Type;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", ShareConstants.VIDEO_URL, "MUSIC_VIDEO", "MOVIE", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum Type {
        VIDEO("video"),
        MUSIC_VIDEO("music_video"),
        MOVIE("movie");

        private final String value;

        Type(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }

    /* JADX INFO: compiled from: VideoVideoFull.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000b¨\u0006\f"}, d2 = {"Lcom/vk/sdk/api/video/dto/VideoVideoFull$LiveStatus;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "WAITING", "STARTED", "FINISHED", "FAILED", "UPCOMING", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum LiveStatus {
        WAITING("waiting"),
        STARTED("started"),
        FINISHED("finished"),
        FAILED("failed"),
        UPCOMING("upcoming");

        private final String value;

        LiveStatus(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }
}
