local ExploreMailPopupView = class("ExploreMailPopupView", function()
    return PopupBaseView:create()
end)

local ExploreRewardCell = Drequire("game.Mail.ExploreRewardCell")
local ExploreLoseCell = Drequire("game.Mail.ExploreLoseCell")

ExploreMailPopupView.__index = ExploreMailPopupView
local MailCommonBg = Drequire("game.Mail.MailCommonBg")
function ExploreMailPopupView:create(mailUid)
    local ret = ExploreMailPopupView.new()
    if ret:initView(mailUid) == false then
    	return nil
    end
    return ret
end

function ExploreMailPopupView:initView(mailUid)
	--初始化界面
	if self:init(true, 1) == false then
        MyPrint("ExploreMailPopupView init error")
        return false
    end

    self.m_mailUid = mailUid
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("ExploreMailPopupView:init get mail info fail")
        return false
    end

    CCLoadSprite:call("doResourceByCommonIndex", 6, true)

    self:setHDPanelFlag(true)
    self:call("setMailUuid", mailUid)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    self.m_baseScale = 1.0
    ccbiURL = "ccbi/NEW_ExploreMailView.ccbi"
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/NEW_ExploreMailView.ccbi"
        self.m_baseScale = 2.4
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("ExploreMailPopupView loadccb error")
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

    --108675=城堡遗迹探险报告
    self.m_mailTitle:setString(getLang("108675"))
    local t = mailInfo:getProperty("createTime") / 1000
    self.m_timeText:setString(os.date("%Y-%m-%d %H:%M:%S",t))
    self.m_titleText:setString("")

    local picPath = "Mail_yijitanxian.png"
    self.m_battlePicNode:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", picPath)
    self.m_battlePicNode:addChild(spr)
    local exploreTime = format_time(tonumber(mailInfo:getProperty("mazeTime")))
    --108655=遗迹探险
    local ptStr = getLang("108655")
    local exploreIndex = tonumber(mailInfo:getProperty("mazeIndex"))
    local explorePoint = WorldController:call("getPointByIndex", exploreIndex)
    ptStr = ptStr..tostring(explorePoint.x)..","..tostring(explorePoint.y)
    self.m_contentText:setString(getLang("105561", exploreTime, ptStr))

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
    self.m_moveNode:setPosition(cc.p(320 * self.m_baseScale, self.m_totalHg))
    self.m_totalHg = self.m_totalHg - self.m_moveNode:getContentSize().height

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

function ExploreMailPopupView:getData()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("ExploreMailPopupView:init get mail info fail")
        return
    end

    MailController:call("readMailFromServer", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
end

function ExploreMailPopupView:onEnter()
    local function onRefresh( ref )
        self:refreshView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "mailContentRead")

    UIComponent:call("showPopupView", 1)
    UIComponent:call("hideReturnBtn")
end

function ExploreMailPopupView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "mailContentRead")
end

function ExploreMailPopupView:onTouchBegan(x, y)
    if touchInside(self.m_returnSpr, x, y) then
        return true
    else
        return false
    end
end

function ExploreMailPopupView:onTouchMoved(x, y)
end

function ExploreMailPopupView:onTouchEnded(x, y)
    if touchInside(self.m_returnSpr, x, y) then
        PopupViewController:call("goBackPopupView")
    end
end

function ExploreMailPopupView:onDeleteClick()
    local dialog = YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() self:onOKDeleteMail() end ), true)
end

function ExploreMailPopupView:onOKDeleteMail()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("ExploreMailPopupView:init get mail info fail")
        return
    end
    MailController:call("removeMail", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
    PopupViewController:call("goBackPopupView")
end

function ExploreMailPopupView:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function ExploreMailPopupView:onClickBtnRight()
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

function ExploreMailPopupView:addReward()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("ExploreMailPopupView:addReward get mail info fail")
        return false
    end

    local mazeReward = mailInfo:getProperty("mazeReward")
    if mazeReward and mazeReward:count() then
        local commonBg = MailCommonBg:create(getLang("105562"), "", "")
        self.m_listNode:addChild(commonBg)
        commonBg:setPosition(cc.p(0, self.m_totalHg))

        MyPrint("ExploreMailPopupView:addReward mazeReward count is "..tostring(mazeReward:count()))
        mazeReward = arrayToLuaTable(mazeReward)
        dump(mazeReward, "ExploreMailPopupView:addReward dump mazeReward ")

        for i=1,#mazeReward do
            local rewardType = 0
            if mazeReward[i].type ~= nil then
                rewardType = tonumber(mazeReward[i].type)
            end

            local rewardValue = 0
            if mazeReward[i].value ~= nil then
                rewardValue = tonumber(mazeReward[i].value)
            end

            local itemId = 0
            if mazeReward[i].itemId ~= nil and rewardType==7 then
                itemId = tonumber(mazeReward[i].itemId)
            end

            local exploreRewardCell = ExploreRewardCell:create(rewardType, rewardValue, itemId)
            commonBg:appendChild(exploreRewardCell, exploreRewardCell:getContentSize().height)
        end
    
        self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight()
    end
end

function ExploreMailPopupView:addLost()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("ExploreMailPopupView:addLost get mail info fail")
        return false
    end

    local mazeSodiler = mailInfo:getProperty("mazeSodiler")
    if mazeSodiler then
        mazeSodiler = dictToLuaTable(mazeSodiler)

        if not table_is_empty(mazeSodiler) then
            local commonBg = MailCommonBg:create(getLang("105544"), "", "")
            self.m_listNode:addChild(commonBg)
            commonBg:setPosition(cc.p(0, self.m_totalHg))
            CCLoadSprite:call("doResourceByCommonIndex", 204, true)

            for k,v in pairs(mazeSodiler) do
                local soldierType = k
                local soldierValue = v

                local exploreRewardCell = ExploreLoseCell:create(soldierType, soldierValue, false)
                commonBg:appendChild(exploreRewardCell, exploreRewardCell:getContentSize().height)
            end
        
            self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight()
        end
    end
end

function ExploreMailPopupView:refreshView()
    self:addReward()
    self:addLost()
end

return ExploreMailPopupView