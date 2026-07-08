package com.parse;

import android.app.Notification;
import android.app.PendingIntent;
import android.content.Context;
import android.graphics.Bitmap;

/* JADX INFO: loaded from: classes5.dex */
class NotificationCompat {
    public static final int FLAG_HIGH_PRIORITY = 128;
    private static final NotificationCompatImpl IMPL = new NotificationCompatPostJellyBean();
    public static final int PRIORITY_DEFAULT = 0;

    interface NotificationCompatImpl {
        Notification build(Builder builder);
    }

    NotificationCompat() {
    }

    static class NotificationCompatImplBase implements NotificationCompatImpl {
        NotificationCompatImplBase() {
        }

        @Override // com.parse.NotificationCompat.NotificationCompatImpl
        public Notification build(Builder builder) {
            Notification notification = builder.mNotification;
            notification.setLatestEventInfo(builder.mContext, builder.mContentTitle, builder.mContentText, builder.mContentIntent);
            if (builder.mPriority > 0) {
                notification.flags |= 128;
            }
            return notification;
        }
    }

    static class NotificationCompatPostJellyBean implements NotificationCompatImpl {
        private Notification.Builder postJellyBeanBuilder;

        NotificationCompatPostJellyBean() {
        }

        @Override // com.parse.NotificationCompat.NotificationCompatImpl
        public Notification build(Builder builder) {
            Notification.Builder builder2 = new Notification.Builder(builder.mContext);
            this.postJellyBeanBuilder = builder2;
            builder2.setContentTitle(builder.mContentTitle).setContentText(builder.mContentText).setTicker(builder.mNotification.tickerText).setSmallIcon(builder.mNotification.icon, builder.mNotification.iconLevel).setContentIntent(builder.mContentIntent).setDeleteIntent(builder.mNotification.deleteIntent).setAutoCancel((builder.mNotification.flags & 16) != 0).setLargeIcon(builder.mLargeIcon).setDefaults(builder.mNotification.defaults);
            if (builder.mStyle != null && (builder.mStyle instanceof Builder.BigTextStyle)) {
                Builder.BigTextStyle bigTextStyle = (Builder.BigTextStyle) builder.mStyle;
                Notification.BigTextStyle bigTextStyleBigText = new Notification.BigTextStyle(this.postJellyBeanBuilder).setBigContentTitle(bigTextStyle.mBigContentTitle).bigText(bigTextStyle.mBigText);
                if (bigTextStyle.mSummaryTextSet) {
                    bigTextStyleBigText.setSummaryText(bigTextStyle.mSummaryText);
                }
            }
            return this.postJellyBeanBuilder.build();
        }
    }

    public static class Builder {
        private static final int MAX_CHARSEQUENCE_LENGTH = 5120;
        PendingIntent mContentIntent;
        CharSequence mContentText;
        CharSequence mContentTitle;
        Context mContext;
        Bitmap mLargeIcon;
        Notification mNotification;
        int mPriority;
        Style mStyle;

        public Builder(Context context) {
            Notification notification = new Notification();
            this.mNotification = notification;
            this.mContext = context;
            notification.when = System.currentTimeMillis();
            this.mNotification.audioStreamType = -1;
            this.mPriority = 0;
        }

        public Builder setWhen(long j) {
            this.mNotification.when = j;
            return this;
        }

        public Builder setSmallIcon(int i) {
            this.mNotification.icon = i;
            return this;
        }

        public Builder setSmallIcon(int i, int i2) {
            this.mNotification.icon = i;
            this.mNotification.iconLevel = i2;
            return this;
        }

        public Builder setContentTitle(CharSequence charSequence) {
            this.mContentTitle = limitCharSequenceLength(charSequence);
            return this;
        }

        public Builder setContentText(CharSequence charSequence) {
            this.mContentText = limitCharSequenceLength(charSequence);
            return this;
        }

        public Builder setContentIntent(PendingIntent pendingIntent) {
            this.mContentIntent = pendingIntent;
            return this;
        }

        public Builder setDeleteIntent(PendingIntent pendingIntent) {
            this.mNotification.deleteIntent = pendingIntent;
            return this;
        }

        public Builder setTicker(CharSequence charSequence) {
            this.mNotification.tickerText = limitCharSequenceLength(charSequence);
            return this;
        }

        public Builder setLargeIcon(Bitmap bitmap) {
            this.mLargeIcon = bitmap;
            return this;
        }

        public Builder setAutoCancel(boolean z) {
            setFlag(16, z);
            return this;
        }

        public Builder setDefaults(int i) {
            this.mNotification.defaults = i;
            if ((i & 4) != 0) {
                this.mNotification.flags |= 1;
            }
            return this;
        }

        private void setFlag(int i, boolean z) {
            if (z) {
                Notification notification = this.mNotification;
                notification.flags = i | notification.flags;
            } else {
                Notification notification2 = this.mNotification;
                notification2.flags = (~i) & notification2.flags;
            }
        }

        public Builder setPriority(int i) {
            this.mPriority = i;
            return this;
        }

        public Builder setStyle(Style style) {
            if (this.mStyle != style) {
                this.mStyle = style;
                if (style != null) {
                    style.setBuilder(this);
                }
            }
            return this;
        }

        @Deprecated
        public Notification getNotification() {
            return NotificationCompat.IMPL.build(this);
        }

        public Notification build() {
            return NotificationCompat.IMPL.build(this);
        }

        protected static CharSequence limitCharSequenceLength(CharSequence charSequence) {
            return (charSequence != null && charSequence.length() > MAX_CHARSEQUENCE_LENGTH) ? charSequence.subSequence(0, MAX_CHARSEQUENCE_LENGTH) : charSequence;
        }

        public static abstract class Style {
            CharSequence mBigContentTitle;
            Builder mBuilder;
            CharSequence mSummaryText;
            boolean mSummaryTextSet = false;

            public void setBuilder(Builder builder) {
                if (this.mBuilder != builder) {
                    this.mBuilder = builder;
                    if (builder != null) {
                        builder.setStyle(this);
                    }
                }
            }

            public Notification build() {
                Builder builder = this.mBuilder;
                if (builder != null) {
                    return builder.build();
                }
                return null;
            }
        }

        public static class BigTextStyle extends Style {
            CharSequence mBigText;

            public BigTextStyle() {
            }

            public BigTextStyle(Builder builder) {
                setBuilder(builder);
            }

            public BigTextStyle setBigContentTitle(CharSequence charSequence) {
                this.mBigContentTitle = charSequence;
                return this;
            }

            public BigTextStyle setSummaryText(CharSequence charSequence) {
                this.mSummaryText = charSequence;
                this.mSummaryTextSet = true;
                return this;
            }

            public BigTextStyle bigText(CharSequence charSequence) {
                this.mBigText = charSequence;
                return this;
            }
        }
    }
}
