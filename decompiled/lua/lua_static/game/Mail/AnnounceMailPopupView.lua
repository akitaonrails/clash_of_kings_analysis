local AnnounceMailPopupView = class("AnnounceMailPopupView", function()
    return PopupBaseView:create()
end)

AnnounceMailPopupView.__index = AnnounceMailPopupView
local MailCommonBg = Drequire("game.Mail.MailCommonBg")
local MailRewardInfoCell = Drequire("game.Mail.MailRewardInfoCell")
function AnnounceMailPopupView:create(mailUid)
    local ret = AnnounceMailPopupView.new()
    if ret:initView(mailUid) == false then
    	return nil
    end
    return ret
end

function AnnounceMailPopupView:initView(mailUid)
	--初始化界面
	if self:init(true, 1) == false then
        MyPrint("AnnounceMailPopupView init error")
        return false
    end

    self.m_mailUid = mailUid
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("AnnounceMailPopupView:init get mail info fail")
        return false
    end

    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_GOODS)

    self:setHDPanelFlag(true)
    self:call("setMailUuid", mailUid)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    self.m_baseScale = 1.0
    ccbiURL = "ccbi/NEW_MailAnnounce.ccbi"
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/NEW_MailAnnounce.ccbi"
        self.m_baseScale = 2.4
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("AnnounceMailPopupView loadccb error")
        return false
    end
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:call("setTouchEnabled", true)

    -- self.m_titleText:setBMFontFilePath("Arial_Bold_Regular.fnt")
    -- self.m_timeText:setBMFontFilePath("Arial_Bold_Regular.fnt")
    -- self.m_failText:setBMFontFilePath("Arial_Bold_Regular.fnt")

    self.m_mailTitle:setString(getLang("102996"))
    local t = mailInfo:getProperty("createTime") / 1000
    self.m_timeText:setString(os.date("%Y-%m-%d %H:%M:%S",t))
    self.m_titleText:setString(getLang("114107", mailInfo:getProperty("version")))
    self.m_updateTitle:setString(getLang("114108"))

    local addHeight = self:call("getExtendHeight")
    self.m_listContainer:setContentSize(CCSize(self.m_listContainer:getContentSize().width, self.m_listContainer:getContentSize().height + addHeight))
    self.m_downNode:setPositionY(self.m_downNode:getPositionY() - addHeight)
    self.m_bgNode:setPositionY(self.m_bgNode:getPositionY() - addHeight)
    CCCommonUtilsForLua:call("makeBG", self.m_bgNode, getWinSize(), "Mail_diban.png")

    self.m_listNode = cc.Node:create()
    self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:setViewSize(self.m_listContainer:getContentSize())
    self.m_scrollView:setAnchorPoint(cc.p(0, 0))
    self.m_listContainer:addChild(self.m_scrollView)
    self.m_scrollView:addChild(self.m_listNode)
    self.m_moveNode:removeFromParent()
    self.m_listNode:addChild(self.m_moveNode)
    self.m_totalHg = 0

    local haveData = mailInfo:getProperty("isReadContent")
    if not haveData then
        self:getData()
    else
        self:refreshView()
        self.m_listNode:setPositionY(-1 * self.m_totalHg)
        self.m_scrollView:setContentSize(CCSize(self.m_listContainer:getContentSize().width, -1 * self.m_totalHg))
        self.m_scrollView:setContentOffset(cc.p(0, self.m_listContainer:getContentSize().height + self.m_totalHg))
    end

    self.m_nodeArrow:setVisible(false)
    if CCCommonUtilsForLua:isFunOpenByKey("mail_optimize") then
        if mailInfo:getProperty("status") == 0 then
            MailController:call("getInstance"):call("notyfyReadMail", mailUid, mailInfo:getProperty("type"))
        end

        local mails = MailController:call("getInstance"):call("getMailList")
        if mails then
            self.mailList = arrayToLuaTable(mails)

            for i,v in ipairs(self.mailList or {}) do
                if self.m_mailUid == v then
                    self.mailIndex = i
                    break
                end
            end

            if self.mailIndex then
                self.m_nodeArrow:setVisible(true)
                if self.mailIndex > 1 then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.m_arrowLeft:runAction(CCRepeatForever:create(seq))
                else
                    self.m_arrowLeft:setVisible(false)
                end

                if self.mailIndex < #self.mailList then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.m_arrowRight:runAction(CCRepeatForever:create(seq))
                else
                    self.m_arrowRight:setVisible(false)
                end
            end
        end
    end
	return true
end

function AnnounceMailPopupView:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function AnnounceMailPopupView:onClickBtnRight()
    if self.mailList and self.mailIndex and self.mailIndex < #self.mailList then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex + 1])
        if self.mailIndex == #self.mailList - 2 then
            CCSafeNotificationCenter:postNotification("mailreloadmore")
        end
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function AnnounceMailPopupView:onUpdateBtnClick()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("AnnounceMailPopupView:getData get mail info fail")
        return
    end

    if PopupViewController:call("getPlayingInAnim") then
        return
    end

    if self.m_versionNum == 2 then
        local level = mailInfo:getProperty("mbLevel")
        if level > 0 and level >= FunBuildController:call("getMainCityLv") then
            CCCommonUtilsForLua:call("flyText", getLang("105784", tostring(level)))
            return
        end

        self.m_updateBtn:setVisible(false)
        SoundController:call("playEffects", "ui_reward")
        MailController:call("mailGetReward", mailInfo:getProperty("uid"), mailInfo:getProperty("type"))
        mailInfo:setProperty("rewardStatus", 1)
        CCSafeNotificationCenter:call("postNotification", "mail_reward_get")
    elseif self.m_versionNum == 1 then
        GameController:call("updateVersion")
    end
end

function AnnounceMailPopupView:getData()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("AnnounceMailPopupView:getData get mail info fail")
        return
    end

    MailController:call("readMailFromServer", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
end

function AnnounceMailPopupView:onEnter()
    local function onRefresh( ref )
        self:refreshView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "mailContentRead")

    UIComponent:call("showPopupView", 1)
    UIComponent:call("hideReturnBtn")
end

function AnnounceMailPopupView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "mailContentRead")
end

function AnnounceMailPopupView:onTouchBegan(x, y)
    if touchInside(self.m_returnSpr, x, y) then
        return true
    else
        return false
    end
end

function AnnounceMailPopupView:onTouchMoved(x, y)
end

function AnnounceMailPopupView:onTouchEnded(x, y)
    if touchInside(self.m_returnSpr, x, y) then
        PopupViewController:call("goBackPopupView")
    end
end

function AnnounceMailPopupView:onDeleteClick()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("AnnounceMailPopupView:onOKDeleteMail get mail info fail")
        return
    end

    if PopupViewController:call("getPlayingInAnim") then
        return
    end

    if self.m_versionNum == 2 and mailInfo:getProperty("rewardStatus") == 0 and mailInfo:getProperty("rewardId") ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105512"))
        return
    end


    local dialog = YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() self:onOKDeleteMail() end ), true)
end

function AnnounceMailPopupView:onOKDeleteMail()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("AnnounceMailPopupView:onOKDeleteMail get mail info fail")
        return
    end
    MailController:call("removeMail", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
    PopupViewController:call("goBackPopupView")
end

function AnnounceMailPopupView:refreshContent()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("AnnounceMailPopupView:refreshView get mail info fail")
        return
    end

    self.m_versionNum = 0
    local version = CCCommonUtilsForLua:call("getVersionName")
    local versionTbl = string.split(version, ".")
    if #versionTbl < 3 then
        return
    end
    local appTotal = tonumber(versionTbl[1]) * 10000 + tonumber(versionTbl[2]) * 100 + tonumber(versionTbl[3])

    local newVersion = mailInfo:getProperty("version")
    local newVersionTbl = string.split(newVersion, ".")
    if #newVersionTbl < 3 then
        return
    end
    local newAppTotal = tonumber(newVersionTbl[1]) * 10000 + tonumber(newVersionTbl[2]) * 100 + tonumber(newVersionTbl[3])
    
    if newAppTotal > appTotal then
        local downloadUrl = GlobalData:call("shared"):getProperty("downloadUrl")
        if downloadUrl == "" or downloadUrl == "null" then
            self.m_updateBtn:setVisible(false)
        end

        CCCommonUtilsForLua:call("setButtonTitle", self.m_updateBtn, getLang("102999"))
        self.m_versionNum = 1
        if (isIOS()) then
            self.m_updateBtn:setVisible(false)
        end
    elseif mailInfo:getProperty("rewardStatus") == 0 and mailInfo:getProperty("rewardId") ~= "" then
        CCCommonUtilsForLua:call("setButtonTitle", self.m_updateBtn, getLang("105572"))
        self.m_versionNum = 2
    else
        self.m_updateBtn:setVisible(false)
    end

    local content = mailInfo:getProperty("contents")
    local level = mailInfo:getProperty("mbLevel")
    if level > 0 and  level >= FunBuildController:call("getMainCityLv") then
        content = getLang("105784", tostring(level)).."\r\n \r\n"..content
    end

    -- content = "123321 \r\n <a href=\"http://www.baidu.com\">百度</a> \n 456654 \n <a href=\"http://www.hao123.com\">好123</a> \n 789987"
    MyPrint("AnnounceMailPopupView:refreshContent content is "..tostring(content))
    content = string.gsub(content, "\r\n", "\n ")
    MyPrint("AnnounceMailPopupView:refreshContent content is "..tostring(content))

    local tempStr = content
    local hasLink = false
    local findStart = "<a href=\""
    local findMiddle = "\">"
    local findEnd = "</a>"
    local showStr = ""

    while true do
        local posStart, _ = string.find(tempStr, findStart)
        if posStart == nil then
            findStart = "<a href=\\\""
            posStart, _ = string.find(tempStr, findStart)
        end
        local posMiddle, _ = string.find(tempStr, findMiddle)
        local posEnd, _ = string.find(tempStr, findEnd)
        if posStart == nil or posMiddle == nil or posEnd == nil then
            break
        end

        hasLink = true
        local startStr = string.sub(tempStr, 1, posStart - 1)
        MyPrint("startStr is "..startStr)
        posStart = posStart + string.len(findStart)
        local middleStr = string.sub(tempStr, posStart, posMiddle - 1)
        MyPrint("middleStr is "..middleStr)
        posStart = posMiddle + string.len(findMiddle)
        local endStr = string.sub(tempStr, posStart, posEnd - 1)
        MyPrint("endStr is "..endStr)
        posStart = posEnd + string.len(findEnd)
        tempStr = string.sub(tempStr, posStart)
        MyPrint("tempStr is "..tempStr)

        showStr = showStr..startStr.."<c 0000ffff><h "..endStr.."@"..middleStr.."><c 380800ff>"
        MyPrint("findLink showStr is "..showStr)
    end

    if not hasLink then
        showStr = tempStr
    else
        showStr = showStr..tempStr
    end
    MyPrint("showStr is "..showStr)

    showStr = "<s 22><c 380800ff>"..showStr.."\n"
    self.m_updateHyperText = IFHyperlinkText:call("create",showStr,self.m_updateContent:getDimensions())
    self.m_updateHyperText:setAnchorPoint(cc.p(0, 1))
    self.m_updateHyperText:setPosition(self.m_updateContent:getPosition())
    self.m_updateContent:getParent():addChild(self.m_updateHyperText)
    self.m_updateContent:removeFromParent()
    self.m_updateContent = nil

    local function onRegisterHyper(url)
        self:onLinkClicked(url)
    end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    self.m_updateHyperText:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
    MyPrint("AnnounceMailPopupView:refreshContent self.m_totalHg is "..tostring(self.m_totalHg))
    MyPrint("AnnounceMailPopupView:refreshContent self.m_updateHyperText height is "..tostring(self.m_updateHyperText:getContentSize().height))
    MyPrint("AnnounceMailPopupView:refreshContent self.m_updateHyperText positionY is "..tostring(self.m_updateHyperText:getPositionY()))
    self.m_totalHg = self.m_totalHg + self.m_updateHyperText:getPositionY() * self.m_baseScale - self.m_updateHyperText:getContentSize().height * self.m_baseScale
    MyPrint("AnnounceMailPopupView:refreshContent self.m_totalHg is "..tostring(self.m_totalHg))
end

function AnnounceMailPopupView:refreshView()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("AnnounceMailPopupView:refreshView get mail info fail")
        return
    end

    local rewardId = mailInfo:getProperty("rewardId")
    if rewardId == "" then
        return
    end

    self.commonBg = MailCommonBg:create(getLang("114109"), "", "")
    self.m_listNode:addChild(self.commonBg)
    self.commonBg:setPosition(cc.p(0, self.m_totalHg))

    local reward = string.split(rewardId, "|")
    dump(reward, "AnnounceMailPopupView:refreshView dump reward")
    for i=1,#reward do
        local rewardStr = reward[i]
        local rewardDetail = string.split(rewardStr, ",")
        local rewardType = 0
        local rewardItemId = 0
        local rewardNum = 0
        if #rewardDetail == 3 then
            rewardType = tonumber(RewardController:call("getTypeByName", tostring(rewardDetail[1])))
            rewardItemId = tonumber(rewardDetail[2])
            rewardNum = tonumber(rewardDetail[3])
        end

        local rewardInfoCell = MailRewardInfoCell:create({ type = rewardType, itemId = rewardItemId, num = rewardNum, status = mailInfo:getProperty("rewardStatus")})
        self.commonBg:appendChild(rewardInfoCell, rewardInfoCell:getContentSize().height)      
    end
    self.commonBg:showBg()
    self.m_totalHg = self.m_totalHg - self.commonBg:getTotalHeight()

    self.m_moveNode:setPosition(cc.p(320 * self.m_baseScale, self.m_totalHg))
    self:refreshContent()
end

function AnnounceMailPopupView:onLinkClicked(url)
    if url == "" then
        return
    end

    MyPrint("AnnounceMailPopupView:onLinkClicked url is "..tostring(url))
    url = LuaController:call("encodeUrl", url)
    MyPrint("AnnounceMailPopupView:onLinkClicked url is "..tostring(url))
    GameController:call("goTurntoUrl", url)
end

return AnnounceMailPopupView
