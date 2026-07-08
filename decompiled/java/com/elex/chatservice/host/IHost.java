package com.elex.chatservice.host;

/* JADX INFO: loaded from: classes3.dex */
public interface IHost {
    void addEventToFaceBook(String str);

    void banPlayerByIndex(String str, int i, String str2);

    void banPlayerNoticeByIndex(String str, int i, String str2);

    void callXCApi();

    boolean canTransalteByLua();

    void changeMailListSwitch(boolean z);

    void changeNickName();

    boolean checkDynamicResource(String str);

    void completeInitDatabase();

    void createChatRoom(String str, String str2, String str3, String str4, int i);

    void createChatSession();

    void deleteAllianceShare(String str, String str2, String str3, String str4, int i, String str5);

    void deleteAllianceShareNotice(String str);

    void deleteMutiChatMail(String str, int i);

    void deleteMutiMail(String str, String str2);

    void deleteMutiMailFromServer(String str);

    void deleteSingleMail(int i, int i2, String str, String str2);

    void fbShare(String str, String str2);

    void getAllianceMember();

    Object[] getChatInfoArray(int i, String str);

    Object[] getChatLangArray();

    void getChatRoomMsgRecord(String str, int i, int i2);

    byte[] getCommonPic(String str, String str2);

    String getCustomHeadPic(String str);

    String getCustomHeadPicUrl(String str, int i);

    String getExpressionPrice(String str);

    int getHornBanedTime();

    String getLang(String str);

    String getLang1ByKey(String str, String str2);

    String getLang2ByKey(String str, String str2, String str3);

    String getLang3ByKey(String str, String str2, String str3, String str4);

    String getLang4ByKey(String str, String str2, String str3, String str4, String str5);

    String getLang5ByKey(String str, String str2, String str3, String str4, String str5, String str6);

    void getLatestChatMessage();

    Object[] getMailDataArray(int i);

    void getMsgBySeqId(int i, int i2, int i3, String str);

    void getMultiUserInfo(String str);

    String getNameById(String str);

    String getNativeFrameFolder();

    String getNativeSourceFolder();

    void getNewMailFromServer(String str, String str2, int i);

    String getParseNameAndContent(long j);

    String getPicByType(int i, int i2);

    String getPointByIndex(int i);

    String getPointByMapTypeAndIndex(int i, int i2);

    String getPropById(String str, String str2);

    void getRedPackageStatus(String str);

    boolean getShowVideoTipFlag();

    void getUpdateMail(String str);

    Object[] getUserInfoArray(int i);

    boolean getWhiteListSwitch();

    boolean hasInfoOnGameServer(String str);

    void inviteChatRoomMember(String str, String str2, String str3);

    boolean isCornEnough(int i);

    int isHornEnough();

    void joinAnnounceInvitation(String str);

    void kickChatRoomMember(String str, String str2, String str3);

    void loadingRecordVideo();

    void modifyChatRoomName(String str, String str2);

    void notifyGameInPayResult(int i, String str);

    void notifyGamePayInfo(String str);

    void notifyShareResult(int i, int i2);

    void notifyTranslateResult(String str, String str2, String str3, String str4, String str5);

    void onBackPressed();

    void onChatSwitchInitFinished(boolean z);

    void onPrivacyAccept(boolean z);

    void onResume(int i);

    void onTextChanged(String str);

    void postAllianceShareNoticeNum(int i);

    void postChangedDetectMailInfo(String str);

    void postChatLatestInfo(String str);

    void postCurChannel(int i);

    void postDeletedDetectMailInfo(String str);

    void postDetectMailInfo(String str);

    void postEventlog(String str, String str2);

    void postFirstRewardAnimationShowed(boolean z);

    void postFriendLatestMail(String str);

    void postMailRootDataJson(String str);

    void postNewAllianceShare();

    void postNewHornMessage(String str);

    void postNewMailExist(int i, boolean z);

    void postNewNearbyMsg();

    void postNotifyMailPopup();

    void postSysMailLoadComplete(int i);

    void postUnreadMailNum(int i);

    void postVideoLogToServer(String str);

    void quitChatRoom(String str);

    void readChatMail(String str, int i);

    void readDialogMail(int i, boolean z, String str);

    void readMail(String str, int i);

    void readMutiMail(String str);

    void reportCustomHeadImg(String str);

    void reportPlayerChatContent(String str, String str2);

    void requestMoreMail(String str, String str2, int i);

    void rewardMutiMail(String str, String str2);

    boolean saveInfoToGameServer(String str);

    void saveKeyAndValueToGame(String str, String str2);

    void saveMediaFileLocalURL(int i, String str);

    void saveVideoAndThumbnailURL(String str, String str2, int i, int i2, int i3, int i4, int i5);

    void searchPlayer(String str);

    void selectChatRoomMember(String str, String str2, String str3);

    void sendAllianceCircleCommand(String str, int i, String str2, String str3, String str4, String str5, String str6, String str7);

    void sendBottleFirstMessage(String str, int i, String str2, String str3, int i2, String str4, String str5);

    void sendChaPingCmd(String str, int i);

    void sendChatMessage(String str, int i, String str2, int i2, String str3, String str4, String str5);

    void sendChatRoomMsg(String str, String str2, String str3, boolean z, boolean z2);

    void sendHornMessage(String str, boolean z, String str2);

    void sendMailMsg(String str, String str2, String str3, String str4, String str5, boolean z, int i, String str6, String str7);

    void sendMessage(String str);

    void sendOriginalServerHornMessage(String str, boolean z, String str2, String str3, String str4);

    void set2dxViewHeight(int i, int i2);

    void setActionAfterResume(String str, String str2, String str3, String str4, boolean z);

    void setGameMusicEnable(boolean z);

    void setGameMusicLower(boolean z);

    void setModdatatoserverfornew(String str);

    void setPlayVideoDotTime(long j, long j2);

    void shieldPlayer(String str);

    void showDetectMailFromAndroid(String str);

    void showRewardActivityTip(String str);

    boolean subscribExpression(String str);

    void testMailCommand();

    void translateMsgByLua(String str, String str2);

    void translateOptimize(String str, String str2, String str3, String str4, String str5);

    void transportMailArray(long j);

    void transportMailInfo(long j, int i);

    void unBanPlayer(String str);

    void unBanPlayerNotice(String str);

    void unShieldPlayer(String str, String str2);

    void uploadVideoTooLarge();

    void weiboShare(String str, String str2);

    void weixinChatShare(String str, String str2, String str3);

    void weixinFriendShare(String str, String str2, String str3);

    void xiaomiSDKInit(int i);
}
