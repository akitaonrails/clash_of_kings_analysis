local OccupyMailPopupView = class("OccupyMailPopupView", function()
    return PopupBaseView:create()
end)

OccupyMailPopupView.__index = OccupyMailPopupView
local MailCommonBg = Drequire("game.Mail.MailCommonBg")
local MailArmyInfoCell = Drequire("game.Mail.MailArmyInfoCell")
local MailDragonInfoCell = Drequire("game.Mail.MailDragonInfoCell")
local MailHeroInfoCell = Drequire("game.Mail.MailHeroInfoCell")
function OccupyMailPopupView:create(mailUid)
    local ret = OccupyMailPopupView.new()
    if ret:initView(mailUid) == false then
    	return nil
    end
    return ret
end

function OccupyMailPopupView:initView(mailUid)
	--初始化界面
	if self:init(true, 1) == false then
        MyPrint("OccupyMailPopupView init error")
        return false
    end

    self.m_mailUid = mailUid
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("OccupyMailPopupView:init get mail info fail")
        return false
    end

    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")

    self:setHDPanelFlag(true)
    self:call("setMailUuid", mailUid)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    self.m_baseScale = 1.0
    ccbiURL = "ccbi/NEW_OccupyMailCCB.ccbi"
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/NEW_OccupyMailCCB.ccbi"
        self.m_baseScale = 2.4
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("OccupyMailPopupView loadccb error")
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

    self.m_mailTitle:setString(mailInfo:getProperty("fromName"))
    local t = mailInfo:getProperty("createTime") / 1000
    self.m_timeText:setString(os.date("%Y-%m-%d %H:%M:%S",t))
    self.m_titleText:setString(getLang("105536"))

    local picPath = ""
    local pointType = mailInfo:getProperty("pointType")
    if pointType == WorldCityType.Throne or pointType == WorldCityType.Trebuchet then
        picPath = "Mail_darksoil.png"
    else
        picPath = "Mail_zhaying_succeed.png"
    end
    self.m_battlePicNode:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", picPath)
    self.m_battlePicNode:addChild(spr)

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

function OccupyMailPopupView:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function OccupyMailPopupView:onClickBtnRight()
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

function OccupyMailPopupView:getData()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("OccupyMailPopupView:getData get mail info fail")
        return
    end

    MailController:call("readMailFromServer", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
end

function OccupyMailPopupView:onEnter()
    local function onRefresh( ref )
        self:refreshView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "mailContentRead")

    UIComponent:call("showPopupView", 1)
    UIComponent:call("hideReturnBtn")
end

function OccupyMailPopupView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "mailContentRead")
end

function OccupyMailPopupView:onTouchBegan(x, y)
    if touchInside(self.m_returnSpr, x, y) then
        return true
    else
        return false
    end
end

function OccupyMailPopupView:onTouchMoved(x, y)
end

function OccupyMailPopupView:onTouchEnded(x, y)
    if touchInside(self.m_returnSpr, x, y) then
        PopupViewController:call("goBackPopupView")
    end
end

function OccupyMailPopupView:onDeleteClick()
    local dialog = YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() self:onOKDeleteMail() end ), true)
end

function OccupyMailPopupView:onOKDeleteMail()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("OccupyMailPopupView:onOKDeleteMail get mail info fail")
        return
    end
    MailController:call("removeMail", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
    PopupViewController:call("goBackPopupView")
end

function OccupyMailPopupView:addUserInfo()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("OccupyMailPopupView:addUserInfo get mail info fail")
        return
    end

    local user = mailInfo:getProperty("user")
    if user == nil then
        self.m_playerNode:setVisible(false)
        self.m_failNode:setVisible(true)
        self.m_failText:setString(getLang("114009"))
    else
        local name = user:valueForKey("name"):getCString()
        local level = user:valueForKey("lv"):intValue()
        name = name.." Lv."..tostring(level)
        self.m_playName:setString(name)
        local pic = user:valueForKey("pic"):getCString()
        local picVer = user:valueForKey("picVer"):intValue()
        local uid = user:valueForKey("uid"):getCString()
        
        local picCircleSpr = PicCircleSprite:call("create", pic, picVer, uid)
        self.m_picHeadNode:removeAllChildren()
        self.m_picHeadNode:addChild(picCircleSpr)
    end
end

function OccupyMailPopupView:addDragon()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("OccupyMailPopupView:addDragon get mail info fail")
        return
    end

    local occupyDragon = mailInfo:getProperty("occupyDragon")
    if occupyDragon and occupyDragon:count() > 0 then
        MyPrint("OccupyMailPopupView:addDragon occupyDragon count is "..tostring(occupyDragon:count()))
        occupyDragon = arrayToLuaTable(occupyDragon)

        for i=1,#occupyDragon do
            local dragonItemId = ""
            if occupyDragon[i].dragonId ~= nil then
                dragonItemId = tostring(tonumber(occupyDragon[i].dragonId))
            end

            local intimacy = 0
            if occupyDragon[i].friendly ~= nil then
                intimacy = occupyDragon[i].friendly
            end
            local skinId = occupyDragon[i].skinId or ""
            local dragonInfoCell = MailDragonInfoCell:create({ itemId = dragonItemId, intimacy = tonumber(intimacy) ,skinId = skinId})
            self.commonBg:appendChild(dragonInfoCell, dragonInfoCell:getContentSize().height)
        end
    end
end

function OccupyMailPopupView:addHero()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("OccupyMailPopupView:addHero get mail info fail")
        return
    end

    local occupyHero = mailInfo:getProperty("occupyHero")
    if occupyHero and occupyHero:count() > 0 then
        MyPrint("OccupyMailPopupView:addHero occupyHero count is "..tostring(occupyHero:count()))
        occupyHero = arrayToLuaTable(occupyHero)

        for i=1,#occupyHero do
            local heroId = ""
            if occupyHero[i].generalId ~= nil then
                heroId = tostring(tonumber(occupyHero[i].generalId))
            end

            local level = "1"
            if occupyHero[i].level ~= nil then
                level = tonumber(occupyHero[i].level)
            end

            local heroInfoCell = MailHeroInfoCell:create({ itemId = heroId, level = level })
            self.commonBg:appendChild(heroInfoCell, heroInfoCell:getContentSize().height)
        end
    end
end

function OccupyMailPopupView:addArmy()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("OccupyMailPopupView:addArmy get mail info fail")
        return
    end

    local occupyGeneral = mailInfo:getProperty("occupyGeneral")
    if occupyGeneral and occupyGeneral:count() > 0 then
        MyPrint("OccupyMailPopupView:addArmy occupyGeneral count is "..tostring(occupyGeneral:count()))
        occupyGeneral = arrayToLuaTable(occupyGeneral)

        for i=1,#occupyGeneral do
            local armyId = ""
            if occupyGeneral[i].armyId ~= nil then
                armyId = occupyGeneral[i].armyId
            end

            local num = 0
            if occupyGeneral[i].armyNum ~= nil then
                num = occupyGeneral[i].armyNum
            end

            local armyInfoCell = MailArmyInfoCell:create({ armId = armyId, num = tonumber(num), starLevel = 0, isAbout = false })
            self.commonBg:appendChild(armyInfoCell, armyInfoCell:getContentSize().height)        
        end
    end
end

function OccupyMailPopupView:refreshView()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("OccupyMailPopupView:refreshView get mail info fail")
        return
    end

    --添加玩家信息
    self:addUserInfo()

    --是否显示部队信息
    local showTroop = true
    local pointType = mailInfo:getProperty("pointType")
    if pointType == WorldCityType.Throne or pointType == WorldCityType.Trebuchet then
        showTroop = false
    end

    --如果玩家无部队信息不显示
    local occupyGeneral = mailInfo:getProperty("occupyGeneral")
    if occupyGeneral == nil or occupyGeneral:count() == 0 or not showTroop then
        return
    end

    self.commonBg = MailCommonBg:create("", getLang("108557"), getLang("105558"))
    self.m_listNode:addChild(self.commonBg)
    self.commonBg:setPosition(cc.p(0, self.m_totalHg))

    --添加龙信息
    self:addDragon()
    --添加英雄信息
    self:addHero()
    --添加部队信息
    self:addArmy()

    self.m_totalHg = self.m_totalHg - self.commonBg:getTotalHeight()
end

return OccupyMailPopupView