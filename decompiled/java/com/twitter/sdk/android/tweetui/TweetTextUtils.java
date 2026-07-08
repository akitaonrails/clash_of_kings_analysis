package com.twitter.sdk.android.tweetui;

import android.text.TextUtils;
import com.twitter.sdk.android.core.models.HashtagEntity;
import com.twitter.sdk.android.core.models.MediaEntity;
import com.twitter.sdk.android.core.models.MentionEntity;
import com.twitter.sdk.android.core.models.SymbolEntity;
import com.twitter.sdk.android.core.models.Tweet;
import com.twitter.sdk.android.core.models.UrlEntity;
import com.twitter.sdk.android.tweetui.internal.util.HtmlEntities;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
final class TweetTextUtils {
    private TweetTextUtils() {
    }

    static FormattedTweetText formatTweetText(Tweet tweet) {
        if (tweet == null) {
            return null;
        }
        FormattedTweetText formattedTweetText = new FormattedTweetText();
        convertEntities(formattedTweetText, tweet);
        format(formattedTweetText, tweet);
        return formattedTweetText;
    }

    static void convertEntities(FormattedTweetText formattedTweetText, Tweet tweet) {
        if (tweet.entities == null) {
            return;
        }
        List<UrlEntity> list = tweet.entities.urls;
        if (list != null) {
            Iterator<UrlEntity> it = list.iterator();
            while (it.hasNext()) {
                formattedTweetText.urlEntities.add(FormattedUrlEntity.createFormattedUrlEntity(it.next()));
            }
        }
        List<MediaEntity> list2 = tweet.entities.media;
        if (list2 != null) {
            Iterator<MediaEntity> it2 = list2.iterator();
            while (it2.hasNext()) {
                formattedTweetText.mediaEntities.add(new FormattedMediaEntity(it2.next()));
            }
        }
        List<HashtagEntity> list3 = tweet.entities.hashtags;
        if (list3 != null) {
            Iterator<HashtagEntity> it3 = list3.iterator();
            while (it3.hasNext()) {
                formattedTweetText.hashtagEntities.add(FormattedUrlEntity.createFormattedUrlEntity(it3.next()));
            }
        }
        List<MentionEntity> list4 = tweet.entities.userMentions;
        if (list4 != null) {
            Iterator<MentionEntity> it4 = list4.iterator();
            while (it4.hasNext()) {
                formattedTweetText.mentionEntities.add(FormattedUrlEntity.createFormattedUrlEntity(it4.next()));
            }
        }
        List<SymbolEntity> list5 = tweet.entities.symbols;
        if (list5 != null) {
            Iterator<SymbolEntity> it5 = list5.iterator();
            while (it5.hasNext()) {
                formattedTweetText.symbolEntities.add(FormattedUrlEntity.createFormattedUrlEntity(it5.next()));
            }
        }
    }

    static void format(FormattedTweetText formattedTweetText, Tweet tweet) {
        if (TextUtils.isEmpty(tweet.text)) {
            return;
        }
        HtmlEntities.Unescaped unescapedUnescape = HtmlEntities.HTML40.unescape(tweet.text);
        StringBuilder sb = new StringBuilder(unescapedUnescape.unescaped);
        adjustIndicesForEscapedChars(formattedTweetText.urlEntities, unescapedUnescape.indices);
        adjustIndicesForEscapedChars(formattedTweetText.mediaEntities, unescapedUnescape.indices);
        adjustIndicesForEscapedChars(formattedTweetText.hashtagEntities, unescapedUnescape.indices);
        adjustIndicesForEscapedChars(formattedTweetText.mentionEntities, unescapedUnescape.indices);
        adjustIndicesForEscapedChars(formattedTweetText.symbolEntities, unescapedUnescape.indices);
        adjustIndicesForSupplementaryChars(sb, formattedTweetText);
        formattedTweetText.text = sb.toString();
    }

    static void adjustIndicesForEscapedChars(List<? extends FormattedUrlEntity> list, List<int[]> list2) {
        if (list == null || list2 == null || list2.isEmpty()) {
            return;
        }
        int size = list2.size();
        int i = 0;
        int i2 = 0;
        for (FormattedUrlEntity formattedUrlEntity : list) {
            int i3 = i2;
            int i4 = 0;
            int i5 = i;
            while (i < size) {
                int[] iArr = list2.get(i);
                int i6 = iArr[0];
                int i7 = iArr[1];
                int i8 = i7 - i6;
                if (i7 < formattedUrlEntity.start) {
                    i3 += i8;
                    i5++;
                } else if (i7 < formattedUrlEntity.end) {
                    i4 += i8;
                }
                i++;
            }
            int i9 = i4 + i3;
            formattedUrlEntity.start -= i9;
            formattedUrlEntity.end -= i9;
            i = i5;
            i2 = i3;
        }
    }

    static void adjustIndicesForSupplementaryChars(StringBuilder sb, FormattedTweetText formattedTweetText) {
        ArrayList arrayList = new ArrayList();
        int length = sb.length() - 1;
        for (int i = 0; i < length; i++) {
            if (Character.isHighSurrogate(sb.charAt(i)) && Character.isLowSurrogate(sb.charAt(i + 1))) {
                arrayList.add(Integer.valueOf(i));
            }
        }
        adjustEntitiesWithOffsets(formattedTweetText.urlEntities, arrayList);
        adjustEntitiesWithOffsets(formattedTweetText.mediaEntities, arrayList);
        adjustEntitiesWithOffsets(formattedTweetText.hashtagEntities, arrayList);
        adjustEntitiesWithOffsets(formattedTweetText.mentionEntities, arrayList);
        adjustEntitiesWithOffsets(formattedTweetText.symbolEntities, arrayList);
    }

    static void adjustEntitiesWithOffsets(List<? extends FormattedUrlEntity> list, List<Integer> list2) {
        if (list == null || list2 == null) {
            return;
        }
        for (FormattedUrlEntity formattedUrlEntity : list) {
            int i = formattedUrlEntity.start;
            Iterator<Integer> it = list2.iterator();
            int i2 = 0;
            while (it.hasNext() && it.next().intValue() - i2 <= i) {
                i2++;
            }
            formattedUrlEntity.start += i2;
            formattedUrlEntity.end += i2;
        }
    }
}
