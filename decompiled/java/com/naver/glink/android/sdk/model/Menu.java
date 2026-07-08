package com.naver.glink.android.sdk.model;

import android.os.Parcel;
import android.os.Parcelable;

/* JADX INFO: loaded from: classes5.dex */
public class Menu extends BaseModel implements Parcelable {
    public static final int ALL_MENU_ID = 0;
    public static final Parcelable.Creator<Menu> CREATOR = new Parcelable.Creator<Menu>() { // from class: com.naver.glink.android.sdk.model.Menu.1
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public Menu createFromParcel(Parcel parcel) {
            Menu menu = new Menu();
            menu.menuId = parcel.readInt();
            menu.menuName = parcel.readString();
            menu.hasNewArticle = parcel.readByte() != 0;
            return menu;
        }

        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public Menu[] newArray(int i) {
            return new Menu[i];
        }
    };
    public static final int INVALID_MENU_ID = -1;
    private boolean hasNewArticle;
    private int menuId;
    private String menuName;

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    public static Menu allMenu(String str) {
        Menu menu = new Menu();
        menu.menuId = 0;
        menu.menuName = str;
        return menu;
    }

    public int getMenuId() {
        return this.menuId;
    }

    public String getMenuName() {
        return this.menuName;
    }

    public boolean isHasNewArticle() {
        return this.hasNewArticle;
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeInt(this.menuId);
        parcel.writeString(this.menuName);
        parcel.writeByte(this.hasNewArticle ? (byte) 1 : (byte) 0);
    }
}
