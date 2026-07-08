--[[ 
    侦查报告
 ]]
local DetectMailPopupView = class("DetectMailPopupView", function()
    return PopupBaseView:create()
end)

DetectMailPopupView.__index = DetectMailPopupView
local MailCommonBg = Drequire("game.Mail.MailCommonBg")
local MailArmyInfoCell = Drequire("game.Mail.MailArmyInfoCell")
local MailDragonInfoCell = Drequire("game.Mail.MailDragonInfoCell")
local MailHeroInfoCell = Drequire("game.Mail.MailHeroInfoCell")
local DetectedByPlayerCell = Drequire("game.Mail.DetectedByPlayerCell")
local DetectPlayerInfoCell = Drequire("game.Mail.DetectPlayerInfoCell")
local MailRewardPreviewCell = Drequire("game.Mail.MailRewardPreviewCell")
local MailAllianceHelpCell = Drequire("game.Mail.MailAllianceHelpCell")
local ExploreLoseCell = Drequire("game.Mail.ExploreLoseCell")
local MailItemCell = Drequire("game.Mail.MailItemCell")
local MailGeneralSkillCell = Drequire("game.Mail.MailGeneralSkillCell")
function DetectMailPopupView:create(mailUid)
    local ret = DetectMailPopupView.new()
    if ret:initView(mailUid) == false then
    	return nil
    end
    return ret
end

function DetectMailPopupView:initView(mailUid)   
	--初始化界面
	if self:init(true, 1) == false then
        MyPrint("DetectMailPopupView init error")
        return false
    end

    self.m_mailUid = mailUid
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("DetectMailPopupView:init get mail info fail")
        return false
    end

    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
     CCLoadSprite:call("doResourceByCommonIndex", 4, true)
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    CCLoadSprite:call("loadDynamicResourceByName", "AllianceTerritory_face")

    self:setHDPanelFlag(true)
    self:call("setMailUuid", mailUid)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    self.m_baseScale = 1.0
    ccbiURL = "ccbi/NEW_DetectViewCCB.ccbi"
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/NEW_DetectViewCCB.ccbi"
        self.m_baseScale = 2.4
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("DetectMailPopupView loadccb error")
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

    local t = mailInfo:getProperty("createTime") / 1000
    self.m_timeText:setString(os.date("%Y-%m-%d %H:%M:%S",t))
    self.m_titleText:setString(mailInfo:getProperty("fromName"))

    local addHeight = self:call("getExtendHeight")
    self.m_bgNode:setPositionY(self.m_bgNode:getPositionY() - addHeight)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        addHeight = addHeight - Cocos_iPhoneXBottomSpace
    end
    self.m_listContainer:setContentSize(CCSize(self.m_listContainer:getContentSize().width, self.m_listContainer:getContentSize().height + addHeight))
    self.m_downNode:setPositionY(self.m_downNode:getPositionY() - addHeight)
    CCCommonUtilsForLua:call("makeBG", self.m_bgNode, getWinSize(), "Mail_diban.png")

    self.m_listNode = cc.Node:create()
    self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:setViewSize(self.m_listContainer:getContentSize())
    self.m_scrollView:setAnchorPoint(cc.p(0, 0))
    self.m_listContainer:addChild(self.m_scrollView)
    self.m_scrollView:addChild(self.m_listNode)
    self.m_totalHg = 0

    local haveData = mailInfo:getProperty("isReadContent")
    if not haveData then
        self:getData()
    else
        self:refreshView()
        if not self.m_shareBtn:isVisible() then
            self.m_deleteBtn:setPositionX(0)
        end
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

function DetectMailPopupView:getData()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("DetectMailPopupView:getData get mail info fail")
        return
    end

    MailController:call("readMailFromServer", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
end

function DetectMailPopupView:onEnter()
    registerScriptObserver(self, self.refreshView, "mailContentRead")
    UIComponent:call("showPopupView", 1)
    UIComponent:call("hideReturnBtn")
end

function DetectMailPopupView:onExit()
    unregisterScriptObserver(self, "mailContentRead")
end

function DetectMailPopupView:onTouchBegan(x, y)
    if touchInside(self.m_returnSpr, x, y) then
        return true
    else
        return false
    end
end

function DetectMailPopupView:onTouchMoved(x, y)
end

function DetectMailPopupView:onTouchEnded(x, y)
    if touchInside(self.m_returnSpr, x, y) then
        PopupViewController:call("goBackPopupView")
    end
end

function DetectMailPopupView:onDeleteClick()
    local dialog = YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() self:onOKDeleteMail() end ), true)
end

function DetectMailPopupView:onOKDeleteMail()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("DetectMailPopupView:onOKDeleteMail get mail info fail")
        return
    end
    MailController:call("removeMail", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
    PopupViewController:call("goBackPopupView")
end

function DetectMailPopupView:onShareClick()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("DetectMailPopupView:onOKDeleteMail get mail info fail")
        return
    end

    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local now = GlobalData:call("shared"):call("getWorldTime")
    local gapTime = mailInfo:getProperty("shareTime") - now
    if gapTime < 0 then
        local user = detectReport:objectForKey("user")
        local description1 = getLang("115297")
        local dialog = "115297"
        local msgArr = CCArray:create()
        if user then
            local nameStr = user:valueForKey("name"):getCString()
            if user:objectForKey("abbr") then
                nameStr = "("..user:valueForKey("abbr"):getCString()..")"..nameStr
            end
            description1 = getLang("115297", nameStr)
            msgArr:addObject(CCString:create(nameStr))

            local dialogExtraStr = "[\""..nameStr.."\"]"
            local attachmentId = "{\"reportUid\":\""..mailInfo:getProperty("uid").."\"}"
            ChatController:call("sendCountryOldChatFromStandalone", 1, 5, description1, dialog, dialogExtraStr, attachmentId)
        
            local shareTime = now
            shareTime = shareTime + 10 * 60 - 1
            mailInfo:setProperty("shareTime", shareTime)
        end
    else
        local gap = math.floor(gapTime / 60) + 1
        if gap <= 0 then
            gap = 1
        end
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115276", CC_ITOA(gap)))
    end
end

function DetectMailPopupView:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function DetectMailPopupView:onClickBtnRight()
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

function DetectMailPopupView:refreshView()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("DetectMailPopupView:refreshView get mail info fail")
        return
    end

    if mailInfo:getProperty("isFromChat") then
        self.m_deleteBtn:setVisible(false)
        self.m_shareBtn:setVisible(false)
    end

    local pointType = mailInfo:getProperty("pointType")
    --Dprint("@@ DetectMailPopupView:refreshView", pointType,mailInfo:getProperty("type"))
    if mailInfo:getProperty("type") == MailType.MAIL_DETECT then
        --被侦查的战报 添加侦查我的玩家信息
        self:addDetecterInfo()
        self.m_shareBtn:setVisible(false)

        if pointType == WorldCityType.Throne then
            self.m_mailTitle:setString(getLang("140181", getLang("110172"))) -- 140181={0}被侦查        110172=王座
        elseif pointType == WorldCityType.Trebuchet then
            self.m_mailTitle:setString(getLang("140181", getLang("110081"))) -- 110081=投石机
        elseif pointType == WorldCityType.city_barracks then
            self.m_mailTitle:setString(getLang("140181", getLang("108632"))) -- 108632=营地
        else
            self.m_mailTitle:setString(mailInfo:getProperty("title"))
        end

    else
        self:addPlayerInfo()
        self:addBarbarianReward(mailInfo)
        self:addResourceInfo(mailInfo)
        self:addCityDefence(mailInfo)
        self:addArtilleryDamage(mailInfo)
        self:addOnlineStatus(mailInfo)
        self:addSpeStatus(mailInfo)
        self:addTotalArmy(mailInfo)
        self:addArmyInfo(mailInfo)
        self:addAllianceHelpInfo(mailInfo)
        self:addFortInfo(mailInfo)
        self:addTowerInfo(mailInfo)
        self:addScienceInfo(mailInfo)
        self:addProtectLeftTimeInfo(mailInfo)
        self:addRallyInfo(mailInfo)
        self:addGeneralSkillInfo(mailInfo)

        if pointType == WorldCityType.Barbarian then
            self.m_shareBtn:setVisible(false)
        end

        if pointType == WorldCityType.Throne then
            self.m_mailTitle:setString(getLang("140180", getLang("110172")))
        elseif pointType == WorldCityType.Trebuchet then
            self.m_mailTitle:setString(getLang("140180", getLang("110081")))
        elseif pointType == WorldCityType.city_barracks then
            self.m_mailTitle:setString(getLang("140180", getLang("108632"))) -- 108632=营地
        else
            self.m_mailTitle:setString(getLang("105527"))   --105527=侦查成功！
        end
    end
end

function DetectMailPopupView:addDetecterInfo()
    local cell = DetectedByPlayerCell:create(self.m_mailUid, self.m_listContainer)
    self.m_listNode:addChild(cell)
    self.m_totalHg = self.m_totalHg - cell:getContentSize().height - 5
    cell:setPosition(cc.p(0, self.m_totalHg))
end

function DetectMailPopupView:addPlayerInfo()
    local cell = DetectPlayerInfoCell:create(self.m_mailUid, self.m_listContainer)
    self.m_listNode:addChild(cell)
    self.m_totalHg = self.m_totalHg - cell:getContentSize().height - 5
    cell:setPosition(cc.p(0, self.m_totalHg))
end

function DetectMailPopupView:addBarbarianReward(mailInfo)
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    if detectReport:objectForKey("barbarionReward") == nil then
        return
    end

    local reward = detectReport:objectForKey("barbarionReward")
    if reward and reward:count() > 0 then
        MyPrint("DetectMailPopupView:addBarbarianReward reward count is "..tostring(reward:count()))
        reward = arrayToLuaTable(reward)
        dump(reward, "DetectMailPopupView:addBarbarianReward")
        local commonBg = MailCommonBg:create(getLang("165002"), "", "")
        self.m_listNode:addChild(commonBg)
        commonBg:setPosition(cc.p(0, self.m_totalHg))

        for i=1,#reward do
            local node = cc.Node:create()
            node:setContentSize(CCSize(640, 40))

            local itemId = reward[i].t
            local value = reward[i].v
            
            local nameStr = CCCommonUtilsForLua:call("getNameById", itemId)..getLang("165000")
            local label = cc.Label:create()
            label:setSystemFontSize(22)
            label:setString(nameStr)
            label:setColor(cc.c3b(84,46,4))
            label:setAnchorPoint(cc.p(0, 0.5))
            label:setPosition(cc.p(20, node:getContentSize().height / 2))
            node:addChild(label)

            local label1 = cc.Label:create()
            label1:setSystemFontSize(22)
            label1:setString(value)
            label1:setColor(cc.c3b(127,35,29))
            label1:setAnchorPoint(cc.p(1, 0.5))
            label1:setPosition(cc.p(620, node:getContentSize().height / 2))
            node:addChild(label1)

            commonBg:appendChild(node, node:getContentSize().height)
        end
        self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
    end
end

-- 资源
function DetectMailPopupView:addResourceInfo(mailInfo)
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local pointType = mailInfo:getProperty("pointType")
    if pointType == WorldCityType.Civilization_castle then  --【Awen】侦查到的文明堡垒内资源情况
        local _items = detectReport:objectForKey("items")
        if _items == nil then
            return
        end
        if _items:count() > 0 then
            _items = arrayToLuaTable(_items)
            dump(_items, "DetectMailPopupView:addResourceInfo items")
            local commonBg = MailCommonBg:create("", "", getLang("114127"))  --114127=未收取
            self.m_listNode:addChild(commonBg)
            commonBg:setPosition(cc.p(0, self.m_totalHg))

            for i=1, #_items do
                local num = tonumber(_items[i].num)
                local rewardType = tonumber(_items[i].id) or RewardTypeConfig.R_NULL
                local cell = MailRewardPreviewCell:create(rewardType, num, -1)
                commonBg:appendChild(cell, cell:getContentSize().height)
            end

            self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
        end
    else
        if detectReport:objectForKey("resource") == nil then
            return
        end
    
        local resource = detectReport:objectForKey("resource")
        local isResourceShield = resource:valueForKey("isResourceShieldState"):boolValue()
        local arr = RewardController:call("getRewardArr", resource)
        if arr:count() > 0 then
            arr = arrayToLuaTable(arr)
    
            local commonBg = MailCommonBg:create(getLang("114126"), "", getLang("114127"))  --114126=已拥有     114127=未收取
            self.m_listNode:addChild(commonBg)
            commonBg:setPosition(cc.p(0, self.m_totalHg))
    
            for i=#arr, 1, -1 do
                local value = tonumber(arr[i].value)
                local rewardType = tonumber(arr[i].type)
                local total = tonumber(arr[i].notCollect)
                
                local cell = MailRewardPreviewCell:create(rewardType, total, value)
                commonBg:appendChild(cell, cell:getContentSize().height)
            end
            self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
    
            if isResourceShield then
                local cover = cc.LayerColor:create()
                cover:setOpacity(127)
                cover:setColor(cc.c3b(0, 0, 0))
                cover:setContentSize(CCSize(640, -1 * commonBg.m_totalHeigh))
                commonBg:addChild(cover)
                local label = cc.Label:create()
                label:setString(getLang("103766"))
                label:setDimensions(600, 0)
                commonBg:addChild(label)
                label:setPosition(cc.p(cover:getContentSize().width / 2, cover:getContentSize().height / 2))
            end
        end
    end
end

-- 城防值
function DetectMailPopupView:addCityDefence(mailInfo)
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local pointType = mailInfo:getProperty("pointType")
    local def = 0
    local max = 0
    if pointType == WorldCityType.Barbarian then
        def = tonumber(detectReport:valueForKey("barbarionCurrentDef"):getCString())
        max = tonumber(detectReport:valueForKey("barbarionTotalDef"):getCString())
    else
        if detectReport:objectForKey("resource") == nil then
            return
        end

        local resource = detectReport:objectForKey("resource")
        def = tonumber(resource:valueForKey("cityDefValue"):getCString())
        max = tonumber(resource:valueForKey("cityDefMax"):getCString())
    end    

    local commonBg = MailCommonBg:create("", getLang("102206"), CC_CMDITOA(def).."/"..CC_CMDITOA(max))
    self.m_listNode:addChild(commonBg)
    commonBg:setPosition(cc.p(0, self.m_totalHg))
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
end

-- 炮火抵抗值
function DetectMailPopupView:addArtilleryDamage(mailInfo)
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    if detectReport:objectForKey("damage") then
        local damage = detectReport:valueForKey("damage"):intValue()
        local damageMax = detectReport:valueForKey("damageMax"):intValue()
        local damageStr = getLang("102173", CC_CMDITOA(damage), CC_CMDITOA(damageMax))
        
        local commonBg = MailCommonBg:create("", getLang("52034897"), damageStr)
        self.m_listNode:addChild(commonBg)
        commonBg:setPosition(cc.p(0, self.m_totalHg))
        self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
    end
end

-- 在线状态
function DetectMailPopupView:addOnlineStatus(mailInfo)
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local onlineObj = detectReport:objectForKey("online")
    if onlineObj then
        local online = false
        local booleanObj = tolua.cast(onlineObj, "CCBool")
        if booleanObj then
            online = booleanObj:getValue()
        end

        local status = online and getLang("115242") or getLang("115243")
        local commonBg = MailCommonBg:create("", getLang("52034898"), status)
        self.m_listNode:addChild(commonBg)
        commonBg:setPosition(cc.p(0, self.m_totalHg))
        self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
    end

end

-- 是否拥有克制死转伤的能力
function DetectMailPopupView:addSpeStatus(mailInfo)
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local speObj = detectReport:objectForKey("ownSpe")
    if speObj then
        local ownSpe = false
        local booleanObj = tolua.cast(speObj, "CCBool")
        if booleanObj then
            ownSpe = booleanObj:getValue()
        end

        local status = ownSpe and getLang("4510385") or getLang("4510384")
        local commonBg = MailCommonBg:create("", getLang("52145681"), status)
        self.m_listNode:addChild(commonBg)
        commonBg:setPosition(cc.p(0, self.m_totalHg))
        self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
    end

end

-- 总防御部队
function DetectMailPopupView:addTotalArmy(mailInfo)
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local defence = detectReport:objectForKey("defence")
    if defence == nil then
        return
    end

    local rein_about = detectReport:objectForKey("rein_about")
    if rein_about == nil then
        local rein_about_detail = detectReport:objectForKey("rein_about_detail")
        if rein_about_detail == nil then
            return
        end
        
        rein_about = CCDictionary:create()
        local about = false
        local total = 0
        for i = 0, rein_about_detail:count() - 1 do
            local soldierArr = rein_about_detail:objectAtIndex(i)
            if soldierArr then
                for j = 0,soldierArr:count() - 1 do
                    local soldier = soldierArr:objectAtIndex(j)
                    about = soldier:valueForKey("about"):boolValue()
                    total = total + soldier:valueForKey("count"):intValue()
                end
            end
        end
        rein_about:setObject(CCString:create(tostring(about)), "about")
        rein_about:setObject(CCString:create(tostring(total)), "total")
        detectReport:setObject(rein_about, "rein_about")
    end
    local playerArr = detectReport:objectForKey("rein_detail")
    if playerArr == nil or playerArr:count() <= 0 then
        return
    end
    local totalNum = defence:valueForKey("total"):intValue() + rein_about:valueForKey("total"):intValue()
    local commonBg = MailCommonBg:create("", getLang("671413"), CC_CMDITOA(totalNum))   --671413=总防御部队数量
    self.m_listNode:addChild(commonBg)
    commonBg:setPosition(cc.p(0, self.m_totalHg))
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
end

-- 防御部队
function DetectMailPopupView:addArmyInfo(mailInfo)
    local pointType = mailInfo:getProperty("pointType")
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end
    local user = detectReport:objectForKey("user")
    local race = 0
    if user then
        race = user:valueForKey("race"):intValue()
    end

    local defence = detectReport:objectForKey("defence")
    if defence == nil then
        if pointType == WorldCityType.Tile_allianceArea or pointType == WorldCityType.tile_flagsbuilding
        or pointType == WorldCityType.tile_Cannon or pointType == WorldCityType.tile_hospital or pointType == WorldCityType.tile_shelter then
            local commonBg = MailCommonBg:create("", getLang("105530"), "~0")
            self.m_listNode:addChild(commonBg)
            commonBg:setPosition(cc.p(0, self.m_totalHg))
            self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight()
        end
        return
    end

    local arr = defence:objectForKey("arms")
    local dragon = defence:objectForKey("defDrag")
    local hero = defence:objectForKey("generalInfo")
    local totalNum = tonumber(defence:valueForKey("total"):getCString())
    local numStr = CC_CMDITOA(totalNum)
    local about = defence:valueForKey("about"):boolValue()
    if about then
        numStr = "~"..CC_CMDITOA(totalNum)
    end
    if pointType == WorldCityType.Barbarian then
        local cur = tonumber(detectReport:valueForKey("barbarionCurrentArmyCount"):getCString())
        local total = tonumber(detectReport:valueForKey("barbarionTotalArmyCount"):getCString())
        numStr = CC_CMDITOA(cur).."/"..CC_CMDITOA(total)
    end

    local commonBg = MailCommonBg:create("", getLang("105530"), numStr)
    self.m_listNode:addChild(commonBg)
    commonBg:setPosition(cc.p(0, self.m_totalHg))

    --龙
    if dragon and dragon:count() > 0 then
        dragon = arrayToLuaTable(dragon)        
        for i=1,#dragon do
            local dragonItemId = ""
            if dragon[i].dragonId ~= nil then                
                dragonItemId = tostring(tonumber(dragon[i].dragonId))
            end

            local intimacy = 0
            if dragon[i].friendly ~= nil then
                intimacy = dragon[i].friendly
            end

            local skinId = dragon[i].skinId or ""
            local dragonInfoCell = MailDragonInfoCell:create({ itemId = dragonItemId, intimacy = tonumber(intimacy) ,skinId = skinId})
            commonBg:appendChild(dragonInfoCell, dragonInfoCell:getContentSize().height)
        end
    end

    --英雄
    if hero and hero:count() > 0 then
        hero = arrayToLuaTable(hero)
        for i=1,#hero do
            local heroId = ""
            if hero[i].generalId ~= nil then
                heroId = tostring(tonumber(hero[i].generalId))
            end

            local level = "1"
            if hero[i].level ~= nil then
                level = math.ceil(tonumber(hero[i].level))
            end
            local marchSkinId = hero[i] and hero[i].marchSkinId or ""
            local heroInfoCell = MailHeroInfoCell:create({ itemId = heroId, level = level, skinId = marchSkinId })
            commonBg:appendChild(heroInfoCell, heroInfoCell:getContentSize().height)
        end
    end

    --部队
    if arr and arr:count() > 0 then
        arr = arrayToLuaTable(arr)
        for i=1,#arr do
            local armyId = ""
            if arr[i].id ~= nil then
                armyId = arr[i].id
            end

            local num = 0
            if arr[i].num ~= nil then
                num = tonumber(arr[i].num)
            end

            local starLevel = 0
            if arr[i].star ~= nil then
                starLevel = tonumber(arr[i].star)
            end

            local armyInfoCell = MailArmyInfoCell:create({ armId = armyId, num = num, starLevel = starLevel, isAbout = true, race = race })
            commonBg:appendChild(armyInfoCell, armyInfoCell:getContentSize().height)        
        end
    end
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
end

-- 援助部队
function DetectMailPopupView:addAllianceHelpInfo(mailInfo)
    local pointType = mailInfo:getProperty("pointType")
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local rein_about_detail = detectReport:objectForKey("rein_about_detail")
    local rein_about = detectReport:objectForKey("rein_about")
    if rein_about_detail ~= nil then
        if rein_about == nil then
            local dict = CCDictionary:create()
            local about = false
            local total = 0
            for i=0,rein_about_detail:count() - 1 do
                local soldierArr = rein_about_detail:objectAtIndex(i)
                if soldierArr ~= nil then
                    for j=0,soldierArr:count() - 1 do
                        local soldier = soldierArr:objectAtIndex(j)
                        about = soldier:valueForKey("about"):boolValue()
                        total = total + soldier:valueForKey("count"):intValue()
                    end
                end
            end
            dict:setObject(CCString:create(tostring(about)), "about")
            dict:setObject(CCString:create(tostring(total)), "total")
            detectReport:setObject(dict, "rein_about")
        end
    end

    rein_about = detectReport:objectForKey("rein_about")
    if rein_about == nil then
        return
    end

    local total = rein_about:valueForKey("total"):intValue()
    local about = rein_about:valueForKey("about"):boolValue()
    local numStr = CC_CMDITOA(total)
    if about then
        numStr = "~"..CC_CMDITOA(total)
    end

    local commonBg = MailCommonBg:create("", getLang("105531"), numStr)
    self.m_listNode:addChild(commonBg)
    commonBg:setPosition(cc.p(0, self.m_totalHg))

    local playerArr = detectReport:objectForKey("rein_detail")
    local playerSoldierArr = detectReport:objectForKey("rein_about_detail")
    local dragonArr = detectReport:objectForKey("rein_about_detail_pet_dragon")
    local heroArr = detectReport:objectForKey("generalList")
    if playerArr and playerArr:count() > 0 then
        local idsList = {}
        for i = 0, playerArr:count() - 1 do
            table.insert(idsList, i)
        end
        if playerSoldierArr then
            local count = playerSoldierArr:count()
            table.sort(idsList, function(a, b)
                if a < count and b < count then
                    local soldierA = playerSoldierArr:objectAtIndex(a)
                    local soldierB = playerSoldierArr:objectAtIndex(b)
                    if soldierA and soldierB then
                        local countA = 0
                        for i,v in ipairs(arrayToLuaTable(soldierA) or {}) do
                            countA = countA + v.count
                        end

                        local countB = 0
                        for i,v in ipairs(arrayToLuaTable(soldierB) or {}) do
                            countB = countB + v.count
                        end
                        return countA > countB
                    end
                end
                return false
            end)
        end

        for index = 1, #idsList do
            local i = idsList[index]
            local player = playerArr:objectAtIndex(i)
            local playerCell = MailAllianceHelpCell:create(player)
            commonBg:appendChild(playerCell, playerCell:getContentSize().height)

            --龙
            if dragonArr and i < dragonArr:count() then
                local dragon = dragonArr:objectAtIndex(i)
                if dragon ~= nil then
                    dragon = arrayToLuaTable(dragon)
                    for j=1,#dragon do
                        local dragonItemId = ""
                        if dragon[j].dragonId ~= nil then
                            dragonItemId = dragon[j].dragonId
                        end

                        local intimacy = 0
                        if dragon[j].friendly ~= nil then
                            intimacy = dragon[j].friendly
                        end
                        local skinId = dragon[j].skinId or ""                        
                        local dragonInfoCell = MailDragonInfoCell:create({ itemId = dragonItemId, intimacy = tonumber(intimacy),skinId = skinId})
                        commonBg:appendChild(dragonInfoCell, dragonInfoCell:getContentSize().height)
                    end
                end
            end

            --英雄
            if heroArr and i < heroArr:count() then
                local hero = heroArr:objectAtIndex(i)
                if hero ~= nil then
                    hero = dictToLuaTable(hero)
                    if hero ~= nil and hero.generalId ~= nil and hero.generalId ~= "" then
                        local heroId = ""
                        if hero.generalId ~= nil then
                            heroId = hero.generalId
                        end

                        local level = "1"
                        if hero.level ~= nil then
                            level = hero.level
                        end

                        local heroInfoCell = MailHeroInfoCell:create({ itemId = heroId, level = level })
                        commonBg:appendChild(heroInfoCell, heroInfoCell:getContentSize().height)
                    end
                end
            end

            --部队
            if playerSoldierArr and i < playerSoldierArr:count() then
                local soldier = playerSoldierArr:objectAtIndex(i)
                if soldier ~=  nil then
                    soldier = arrayToLuaTable(soldier)
                    for j=1,#soldier do
                        local armyId = ""
                        if soldier[j].armyId ~= nil then
                            armyId = soldier[j].armyId
                        end

                        local num = 0
                        if soldier[j].count ~= nil then
                            num = soldier[j].count
                        end

                        local starLevel = 0
                        if soldier[j].star ~= nil then
                            starLevel = soldier[j].star
                        end

                        local about = false
                        if soldier[j].about ~= nil then
                            about = soldier[j].about
                        end

                        local armyInfoCell = MailArmyInfoCell:create({ armId = armyId, num = tonumber(num), starLevel = tonumber(starLevel), isAbout = about })
                        commonBg:appendChild(armyInfoCell, armyInfoCell:getContentSize().height)        
                    end
                end
            end
        end
    end
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
end

function DetectMailPopupView:addFortInfo(mailInfo)
    local pointType = mailInfo:getProperty("pointType")
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local fort = detectReport:objectForKey("fort")
    if fort == nil then
        return
    end

    local arr = fort:objectForKey("forts")
    local total = fort:valueForKey("total"):intValue()
    local about = fort:valueForKey("about"):boolValue()
    local numStr = CC_CMDITOA(total)
    if about then
        numStr = "~"..CC_CMDITOA(total)
    end
    local commonBg = MailCommonBg:create("", getLang("105529"), numStr)
    self.m_listNode:addChild(commonBg)
    commonBg:setPosition(cc.p(0, self.m_totalHg))

    if arr and arr:count() > 0 then
        arr = arrayToLuaTable(arr)
        for i=1,#arr do
            local soldierType = arr[i].id
            local soldierValue = arr[i].num
            local ExploreLoseCell = ExploreLoseCell:create(soldierType, soldierValue)
            commonBg:appendChild(ExploreLoseCell, ExploreLoseCell:getContentSize().height)
        end
    end
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
end

function DetectMailPopupView:addTowerInfo(mailInfo)
    local pointType = mailInfo:getProperty("pointType")
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local tower = detectReport:objectForKey("tower")
    if tower == nil then
        return
    end

    local commonBg = MailCommonBg:create("", getLang("102016"), "")
    self.m_listNode:addChild(commonBg)
    commonBg:setPosition(cc.p(0, self.m_totalHg))
    tower = tolua.cast(tower, "CCArray")
    if tower and tower:count() > 0 then
        local node = cc.Node:create()

        local info = tower:objectAtIndex(0)
        local level = info:valueForKey("level"):intValue()
        local star = info:valueForKey("star"):intValue()
        local lvStr = getLang("108634")
        local about = info:valueForKey("about"):boolValue()
        if about then
            lvStr = lvStr.."~"
        end
        if star >= 1 then
            lvStr = getLang("160001")
            if about then
                lvStr = lvStr.."~"..CC_CMDITOA(star)
            else
                lvStr = lvStr..CC_CMDITOA(star)
            end
        else
            lvStr = lvStr..CC_CMDITOA(level)
        end
        local cell = MailItemCell:create(lvStr, "pic417000_2.png")
        node:addChild(cell)
        node:setContentSize(CCSize(640, cell:getContentSize().height))
        
        if tower:count() > 1 then
            local info1 = tower:objectAtIndex(1)
            local level1 = info1:valueForKey("level"):intValue()
            local star1 = info1:valueForKey("star"):intValue()
            local lvStr1 = getLang("108634")
            local about1 = info1:valueForKey("about"):boolValue()
            if about1 then
                lvStr1 = lvStr1.."~"
            end
            if star1 >= 1 then
                lvStr1 = getLang("160001")
                if about1 then
                    lvStr1 = lvStr1.."~"..CC_CMDITOA(star1)
                else
                    lvStr1 = lvStr1..CC_CMDITOA(star1)
                end
            else
                lvStr1 = lvStr1..CC_CMDITOA(level1)
            end
            local cell1 = MailItemCell:create(lvStr1, "pic417000_2.png")
            node:addChild(cell1)
            cell:setPosition(cc.p(node:getContentSize().width / 4 - cell:getContentSize().width /2, 0))
            cell1:setPosition(cc.p(node:getContentSize().width / 4 * 3 - cell1:getContentSize().width /2, 0))
        else
            cell:setPosition(cc.p(node:getContentSize().width / 2 - cell:getContentSize().width / 2, 0))
        end
        commonBg:appendChild(node, node:getContentSize().height)
    else
        tower = tolua.cast(tower, "CCDictionary")
        if tower then
            local node = cc.Node:create()

            local level = tower:valueForKey("level"):intValue()
            local star = info:valueForKey("star"):intValue()
            local lvStr = getLang("108634")
            local about = info:valueForKey("about"):boolValue()
            if about then
                lvStr = lvStr.."~"
            end
            if star >= 1 then
                lvStr = getLang("160001")
                if about then
                    lvStr = lvStr.."~"..CC_CMDITOA(star)
                else
                    lvStr = lvStr..CC_CMDITOA(star)
                end
            else
                lvStr = lvStr..CC_CMDITOA(level)
            end
            local cell = MailItemCell:create(lvStr, "pic417000_2.png")
            node:addChild(cell)
            node:setContentSize(CCSize(640, cell:getContentSize().height))
            cell:setPosition(cc.p(node:getContentSize().width / 2 - cell:getContentSize().width / 2, 0))
            commonBg:appendChild(node, node:getContentSize().height)
        end
    end
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
end

function DetectMailPopupView:addScienceInfo(mailInfo)
    local pointType = mailInfo:getProperty("pointType")
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local science = detectReport:objectForKey("science")
    if science == nil then
        return
    end

    if science and science:count() > 0 then
        local commonBg = MailCommonBg:create(getLang("105532"), "", "")
        self.m_listNode:addChild(commonBg)
        commonBg:setPosition(cc.p(0, self.m_totalHg))
        local numPerRow = 2
        local col = 0
        science = arrayToLuaTable(science)
        local node = nil
        for i=1,#science do
            col = i % 2
            local id = science[i].id
            local name = CCCommonUtilsForLua:call("getNameById", id)
            local icon = CCCommonUtilsForLua:call("getIcon", id)
            local cell = MailItemCell:create(name, icon)
            if node == nil then
                node = cc.Node:create()
                node:setContentSize(CCSize(640, cell:getContentSize().height))
                commonBg:appendChild(node, node:getContentSize().height)
            end
            node:addChild(cell)

            if col == 1 then
                cell:setPosition(cc.p(node:getContentSize().width / 4 - cell:getContentSize().width / 2, 0))
            else
                cell:setPosition(cc.p(node:getContentSize().width / 4 * 3 - cell:getContentSize().width / 2, 0))
                node = nil
            end
        end
        self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
    end
end

function DetectMailPopupView:addProtectLeftTimeInfo(mailInfo)
    local pointType = mailInfo:getProperty("pointType")
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local protectCD = detectReport:valueForKey("protectCD"):intValue()
    if protectCD == 0 then
        return
    end

    local commonBg = MailCommonBg:create("", getLang("101400"), "")
    self.m_listNode:addChild(commonBg)
    commonBg:setPosition(cc.p(0, self.m_totalHg))
    local node = cc.Node:create()
    node:setContentSize(640, 120)

    local spr = CCLoadSprite:call("createSprite", "item500.png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
    node:addChild(spr)
    spr:setPosition(cc.p(150, 60))

    local label = cc.Label:createWithSystemFont(getLang("105805", format_time(protectCD)), "Helvetica", 22, cc.size(0.0,0))
    label:setColor(cc.c3b(130, 99, 66))
    label:setAnchorPoint(cc.p(0, 0.5))
    label:setPosition(cc.p(250, 60))
    node:addChild(label)

    commonBg:appendChild(node, node:getContentSize().height)
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
end

function DetectMailPopupView:addRallyInfo(mailInfo)
    local pointType = mailInfo:getProperty("pointType")
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local aggregation = detectReport:objectForKey("aggregation")
    if aggregation == nil then
        return
    end

    local total = aggregation:valueForKey("total"):intValue()
    local level = aggregation:valueForKey("bLevel"):intValue()
    local originator = aggregation:objectForKey("originator")
    if originator == nil then
        return
    end

    local commonBg1 = MailCommonBg:create("", getLang("105166"), "")
    self.m_listNode:addChild(commonBg1)
    commonBg1:setPosition(cc.p(0, self.m_totalHg))
    self.m_totalHg = self.m_totalHg - commonBg1:getTotalHeight() - 5

    if level >= 25 then
        local commonBg2 = MailCommonBg:create("", getLang("105168"), CC_CMDITOA(total))
        self.m_listNode:addChild(commonBg2)
        commonBg2:setPosition(cc.p(0, self.m_totalHg))
        self.m_totalHg = self.m_totalHg - commonBg2:getTotalHeight() - 5
    end
    self:addRallyMember(originator, level>=23)

    local members = aggregation:objectForKey("members")
    if members and members:count() > 0 then
        for i=0,members:count() - 1 do
            local info = members:objectAtIndex(i)
            self:addRallyMember(info, level>=27)
        end
    end
end

function DetectMailPopupView:addRallyMember(info,showArmy)
    local playerCell = MailAllianceHelpCell:create(info)
    self.m_listNode:addChild(playerCell)
    self.m_totalHg = self.m_totalHg - playerCell:getContentSize().height - 5
    playerCell:setPosition(cc.p(0, self.m_totalHg))

    local total = info:valueForKey("total"):intValue()
    local about = info:valueForKey("about"):boolValue()
    local numStr = CC_CMDITOA(total)
    if about then
        numStr = "~"..CC_CMDITOA(total)
    end
    local commonBg = MailCommonBg:create("", getLang("105167"), numStr)
    self.m_listNode:addChild(commonBg)
    commonBg:setPosition(cc.p(0, self.m_totalHg))
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight()

    local arr = info:objectForKey("armys")
    if showArmy and arr and arr:count() > 0 then
        arr = arrayToLuaTable(arr)
        dump(arr)
        for i=1,#arr do
            local armyId = ""
            if arr[i].armyId ~= nil then
                armyId = arr[i].armyId
            end

            local num = 0
            if arr[i].count ~= nil then
                num = arr[i].count
            end

            local starLevel = 0
            if arr[i].star ~= nil then
                starLevel = tonumber(arr[i].star)
            end

            local armyInfoCell = MailArmyInfoCell:create({ armId = armyId, num = tonumber(num), starLevel = starLevel, isAbout = true })
            commonBg:appendChild(armyInfoCell, armyInfoCell:getContentSize().height)        
        end
    end
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
end

function DetectMailPopupView:addGeneralSkillInfo(mailInfo)
    local pointType = mailInfo:getProperty("pointType")
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local generalSkill = detectReport:objectForKey("generalSkill")
    if generalSkill == nil then
        return
    end

    local commonBg = MailCommonBg:create("", getLang("102539"), "")
    self.m_listNode:addChild(commonBg)
    commonBg:setPosition(cc.p(0, self.m_totalHg))
    local cell = MailGeneralSkillCell:create(self.m_mailUid)
    commonBg:appendChild(cell, cell:getContentSize().height)
    self.m_totalHg = self.m_totalHg - commonBg:getTotalHeight() - 5
end

return DetectMailPopupView
