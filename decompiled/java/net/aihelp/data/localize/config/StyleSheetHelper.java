package net.aihelp.data.localize.config;

import android.text.TextUtils;
import net.aihelp.common.CustomConfig;
import net.aihelp.core.net.json.JsonHelper;
import net.aihelp.data.localize.util.LocalizeUtil;
import net.aihelp.data.model.config.StyleSheetEntity;
import net.aihelp.utils.DomainSupportHelper;
import net.aihelp.utils.FileUtil;

/* JADX INFO: loaded from: classes6.dex */
public enum StyleSheetHelper {
    INSTANCE;

    public void prepareDataSource() {
        StyleSheetEntity styleSheetEntity;
        try {
            String contentFromFile = FileUtil.getContentFromFile(LocalizeUtil.getFileLocation(1006));
            if (TextUtils.isEmpty(contentFromFile) || (styleSheetEntity = (StyleSheetEntity) JsonHelper.toJavaObject(contentFromFile, StyleSheetEntity.class)) == null) {
                return;
            }
            prepareCommonConfig(styleSheetEntity.getGeneral());
            prepareHelpCenterConfig(styleSheetEntity.getHelp());
            prepareCustomerServiceConfig(styleSheetEntity.getOnLine());
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void prepareCustomerServiceConfig(StyleSheetEntity.OnLineEntity onLineEntity) {
        CustomConfig.CustomerService.csNavigationBarTitleIcon = getCorrectedUrl(onLineEntity.getNavBar());
        CustomConfig.CustomerService.csBotSupportPortrait = getCorrectedUrl(onLineEntity.getRobotImgUrl());
        CustomConfig.CustomerService.csManualSupportPortrait = getCorrectedUrl(onLineEntity.getCustomerImgUrl());
        CustomConfig.CustomerService.csUserPortrait = getCorrectedUrl(onLineEntity.getUserImgUrl());
    }

    private void prepareHelpCenterConfig(StyleSheetEntity.HelpEntity helpEntity) {
        CustomConfig.HelpCenter.faqNavigationBarTitleIcon = getCorrectedUrl(helpEntity.getNavBar());
        CustomConfig.HelpCenter.faqNotificationIcon = getCorrectedUrl(helpEntity.getNoticeBar());
        CustomConfig.HelpCenter.faqHotTopicTitleIcon = getCorrectedUrl(helpEntity.getFaqList());
        CustomConfig.HelpCenter.faqSectionTitleIcon = getCorrectedUrl(helpEntity.getFaqSectionList());
    }

    private void prepareCommonConfig(StyleSheetEntity.GeneralEntity generalEntity) {
        if (generalEntity.getNavBar() != null) {
            CustomConfig.CommonSetting.navigationBarBackground = generalEntity.getNavBar().getColor();
            CustomConfig.CommonSetting.navigationBarAlpha = generalEntity.getNavBar().getTransparency();
        }
        CustomConfig.CommonSetting.backgroundColorForAll = generalEntity.getVertical();
        CustomConfig.CommonSetting.backgroundImageForPortrait = getCorrectedUrl(generalEntity.getVerticalImgUrl());
        CustomConfig.CommonSetting.backgroundImageForLandscape = getCorrectedUrl(generalEntity.getHorizontalImgUrl());
        if (generalEntity.getFrontColor() != null) {
            CustomConfig.CommonSetting.upperBackgroundColor = generalEntity.getFrontColor().getColor();
            CustomConfig.CommonSetting.upperBackgroundAlpha = generalEntity.getFrontColor().getTransparency();
        }
        CustomConfig.CommonSetting.textColor = generalEntity.getTextColor();
        CustomConfig.CommonSetting.highlightedColor = generalEntity.getHighlightColor();
        CustomConfig.CommonSetting.interactElementTextColor = generalEntity.getButtonColor();
    }

    private String getCorrectedUrl(String str) {
        return DomainSupportHelper.getAdjustedUrl(str);
    }
}
