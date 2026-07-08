-- 送礼邮件界面
local MailGiftReadView = class("MailGiftReadView", function() return PopupBaseView:create() end)

function MailGiftReadView.create(mailInfo)
    local view = MailGiftReadView.new()
    Drequire("game.Mail.MailGiftReadView_ui"):create(view, 5)
    if view:initView(mailInfo) then
        return view
    end
end
 
function MailGiftReadView:initView(mailInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "SCInnerCity_face")
    CCLoadSprite:call("loadDynamicResourceByName", "SCInnerCity_slow_face")
    if mailInfo == nil then
        return false
    end
    self.mailInfo = mailInfo
    self.isGetReward = false
    registerTouchHandler(self)

    local mailFromName = self.mailInfo:getProperty("fromName")
    local mailUid = self.mailInfo:getProperty("uid")
    -- 标题
    self.ui.m_labelTitle:setString(getLang('105513'))
    -- 标题2
    self.ui.m_labelTitle2:setString(self.mailInfo:getProperty("title")) 
    -- 日期
    local stamp = self.mailInfo:getProperty("createTime")
    self.ui.m_labelDate:setString(CCCommonUtilsForLua:call("timeStampToDate", stamp/1000))
    -- 名称
    local nameExp = mailFromName
    local alliance = self.mailInfo:getProperty("alliance")
    if string.isNilOrEmpty(alliance) == false then
        nameExp = string.format("(%s)%s", alliance, nameExp)
    end
    self.ui.m_labelName:setString(nameExp)
    -- 头像
    local pic = self.mailInfo:getProperty("pic") 
    local picVer = 0
    local uid = ""
    if pic == "0" or pic == "" then
        pic = GlobalData:call("shared"):getProperty("playerInfo"):call("getPic") 
    else
        uid = self.mailInfo:getProperty("fromUid") 
        picVer = self.mailInfo:getProperty("picVer")
    end
    local picCircleSpr = PicCircleSprite:call("create", pic, picVer, uid)
    self.ui.m_nodeHead:addChild(picCircleSpr)
    -- 留言
    self.ui.m_contentText:setString(self.mailInfo:getProperty("contents"))

    local viewSize = self.ui.m_nodeList:getContentSize()
    self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setViewSize(viewSize)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setDirection(1)
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setBounceable(true)
    self.ui.m_nodeList:addChild(self.m_scrollView)
    self.nodeList = CCNode:create()
    self.m_scrollView:addChild(self.nodeList)

    self:refreshView()

    self.ui.m_nodeArrow:setVisible(false)
    if isFunOpenByKey("mail_optimize") then
        local mails = MailController:call("getInstance"):call("getMailList")
        if mails then
            self.mailList = arrayToLuaTable(mails)

            for i,v in ipairs(self.mailList or {}) do
                if mailUid == v then
                    self.mailIndex = i
                    break
                end
            end

            if self.mailIndex then
                self.ui.m_nodeArrow:setVisible(true)
                if self.mailIndex > 1 then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowLeft:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowLeft:setVisible(false)
                end

                if self.mailIndex < #self.mailList then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowRight:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowRight:setVisible(false)
                end
            end
        end
    end

    return true
end

function MailGiftReadView:refreshView()
    self.nodeList:removeAllChildren()
    local viewSize = self.ui.m_nodeList:getContentSize()
    self.totalHeight = 0

    self:refreshReward(viewSize)

    self.totalHeight = self.totalHeight + 100
    self.nodeList:setPositionY(self.totalHeight)
    self.m_scrollView:setContentSize(cc.size(viewSize.width, self.totalHeight))
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - self.totalHeight))

    self:setButtons(viewSize)
end

function MailGiftReadView:refreshRewardBack(dict)
    local tbl = dictToLuaTable(dict)
    if table.isNilOrEmpty(tbl) then 
        return
    end
    local decorationArr = tbl.decorationArr or {}
    local overMaxStr = ""
    local ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    local temp = {}
    for _, v in pairs(decorationArr) do
        if not string.isNilOrEmpty(v.overMax) and tonumber(v.overMax) > 0 then
            local str = string.format("%s_%s",v.configId,v.level)
            if not temp[str] then
                temp[str] = v
                local config = ctl:findConfigById(v.configId)
                local preStr = string.isNilOrEmpty(overMaxStr) and "" or ","
                local oneStr = getLang('52691731',v.level,getLang(config.name))
                overMaxStr = string.format("%s%s%s",overMaxStr,preStr,oneStr)
            end
        end
    end
    if not string.isNilOrEmpty(overMaxStr) then
        local limit = ctl:getDecorationStackMaxNum()
        local contentStr = getLang("52691729", overMaxStr, limit)
        runTimeDelayFunc(self, function()            
            YesNoDialogExp(getLang("52691735"), contentStr, nil, {oneBtnOK = true})
        end, 1.2) 
    end
end

-- 处理堆叠(装饰品堆叠-同id等级)
function MailGiftReadView:getParseData(rewardList)
    local rewardTemp = {} 
    for _,v in ipairs(rewardList or {}) do
        if string.isNilOrEmpty(v) == false then
            local rewardDetail = string.split(v, ",")
            if #rewardDetail >= 3 then
                local itemType = RewardController:call("getTypeByName", tostring(rewardDetail[1]))
                local itemId = rewardDetail[2]
                local num = atoi(rewardDetail[3])
                local level = rewardDetail[4]
                local str = itemId
                if itemType == RewardTypeConfig.R_DECORATIONS and level then
                    str = string.format("%s_%s",itemId,level)

                    local findItem,idx = table.find(rewardTemp, function(cur)
                        return cur.itemId == itemId and cur.level == level
                    end)
                    if not table.isNilOrEmpty(findItem) and rewardTemp[idx] then
                        local count = findItem.num + num
                        rewardTemp[idx] = {itemTypeStr=rewardDetail[1],itemId=itemId,num=count,level=level}
                    else
                        table.insert(rewardTemp, {itemTypeStr=rewardDetail[1],itemId=itemId,num=num,level=level})
                    end
                else
                    table.insert(rewardTemp,{itemTypeStr=rewardDetail[1],itemId=itemId,num=num})
                end
            end
        end
    end

    local rewardListTemp = {}
    for index, value in ipairs(rewardTemp) do
        local str = string.format("%s,%s,%s",value.itemTypeStr,value.itemId,value.num)
        if value.level then
            str = string.format("%s,%s",str,value.level)
        end
        table.insert(rewardListTemp, str)
    end
    
    return rewardListTemp
end

function MailGiftReadView:refreshReward(viewSize)
    local rewardId = self.mailInfo:getProperty("rewardId")
    if string.isNilOrEmpty(rewardId) then
        return
    end
    local rewardList = string.split(rewardId, "|")
    
    local pos = string.find(rewardId, "decoration")
    if pos ~= nil then
        rewardList = self:getParseData(rewardList)
    end

    local cellHeight = 120
    local iconSize = 94
    local iconBgSize = 90
    local layerBgHeight = #rewardList * cellHeight
    self.totalHeight = self.totalHeight 
    local layerBg = cc.LayerColor:create()
    layerBg:setOpacity(40)
    layerBg:setColor(cc.c3b(127, 87, 0))
    layerBg:setContentSize(CCSize(viewSize.width, layerBgHeight))
    layerBg:setAnchorPoint(ccp(0, 1))
    layerBg:setPosition(ccp(0, -self.totalHeight - layerBgHeight))
    layerBg:ignoreAnchorPointForPosition(true)
    self.nodeList:addChild(layerBg)

    local isRewardStatus = self.mailInfo:getProperty("rewardStatus") == 1
    for _,v in ipairs(rewardList or {}) do
        if string.isNilOrEmpty(v) == false then
            local rewardDetail = string.split(v, ",")
            local type
            local itemId
            local num
            if #rewardDetail >= 3 then
                type = RewardController:call("getTypeByName", tostring(rewardDetail[1]))
                itemId = rewardDetail[2]
                num = rewardDetail[3]
            end

            local cellNode = CCNode:create()
            local picNode = CCNode:create()
            picNode:setPosition(ccp(67, 57))
            cellNode:addChild(picNode)
            local iconBg = CCLoadSprite:createSprite("icon_kuang.png")
            iconBg:setPositionX(1)
            CCCommonUtilsForLua:call('setSpriteMaxSize', iconBg, iconSize + 2)
            picNode:addChild(iconBg)

            local nameStr = ""
            local iconSpr
            if type == RewardTypeConfig.R_GOODS then
                nameStr = CCCommonUtilsForLua:call("getNameById", itemId)
                CCCommonUtilsForLua:createGoodsIcon(itemId, picNode, CCSize(iconBgSize, iconBgSize))
                iconSpr = picNode:getChildByTag(GOODS_ICON_TAG)
                
            elseif type == RewardTypeConfig.R_GENERAL then
                nameStr = CCCommonUtilsForLua:call("getNameById", itemId)

                local info = ToolController:call("getToolInfoByIdForLua", itemId)
                if info then
                    local bgName = CCCommonUtilsForLua:call("getToolBgByColor", info:getProperty("color"))
                    local bgSpr = CCLoadSprite:createSprite(bgName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                    picNode:addChild(bgSpr)
                end
                local picName = CCCommonUtilsForLua:call("getIcon", itemId)
                if picName == ".png" then
                    picName = "no_iconFlag.png";
                end
                iconSpr = CCLoadSprite:createSprite(picName)
                CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                picNode:addChild(iconSpr)

            elseif type == RewardTypeConfig.R_DRAGON_SKILL_ID then
                CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
                nameStr = CCCommonUtilsForLua:call("getNameById", itemId)

                local color = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",itemId,"quality")
                local bgName = CCCommonUtilsForLua:call("getToolBgByColor", atoi(color))
                local bgSpr = CCLoadSprite:createSprite(bgName)
                CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                picNode:addChild(bgSpr)

                local picName = CCCommonUtilsForLua:call("getIcon", itemId)
                if picName == ".png" then
                    picName = "no_iconFlag.png";
                end
                iconSpr = CCLoadSprite:createSprite(picName)
                CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                picNode:addChild(iconSpr)

            elseif type == RewardTypeConfig.R_EQUIP then
                local info = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(itemId)) 
                if info then
                    nameStr = string.format("%s  Lv.%d", getLang(info:call("getName")), info:call("getLevel"))
                    local bgName = CCCommonUtilsForLua:call("getToolBgByColor", info:call("getColor"))
                    local bgSpr = CCLoadSprite:createSprite(bgName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                    picNode:addChild(bgSpr)

                    local picName = CCCommonUtilsForLua:call("getIcon", itemId)
                    if picName == ".png" then
                        picName = "no_iconFlag.png";
                    end
                    iconSpr = CCLoadSprite:createSprite(picName, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                    picNode:addChild(iconSpr)
                end

            elseif type == RewardTypeConfig.R_ARMY then
                nameStr = ArmyController:call("getArmyNameById", itemId)
                local picName = ArmyController:call("getArmyIconById", itemId)
                iconSpr = CCLoadSprite:createSprite(picName)
                CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                picNode:addChild(iconSpr)

            elseif type == RewardTypeConfig.R_EQUIPMENT_GEM then
                CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
                nameStr = CCCommonUtilsForLua:call("getNameById", itemId)
                local color = CCCommonUtilsForLua:call("getPropByIdGroup","gem",itemId,"color")
                local bgName = CCCommonUtilsForLua:call("getToolBgByColor", atoi(color))
                local bgSpr = CCLoadSprite:createSprite(bgName)
                CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                picNode:addChild(bgSpr)

                local picName = CCCommonUtilsForLua:call("getIcon", itemId)
                if picName == ".png" then
                    picName = "no_iconFlag.png";
                end
                iconSpr = CCLoadSprite:createSprite(picName)
                CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                picNode:addChild(iconSpr)

            elseif type == RewardTypeConfig.R_DECORATIONS then
                local ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
                local config = ctl:findConfigById(itemId)
                nameStr = getLang(config.name)
                local bgName = CCCommonUtilsForLua:call("getToolBgByColor", atoi(config.quality))
                local bgSpr = CCLoadSprite:createSprite(bgName)
                CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                picNode:addChild(bgSpr)

                iconSpr = CCLoadSprite:createSprite(config.icon .. ".png")
                CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                picNode:addChild(iconSpr)
            else
                nameStr = RewardController:call("getNameByType", type, 0)
                local picName = RewardController:call("getPicByType", type, -1)
                iconSpr = CCLoadSprite:createSprite(picName)
                CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                picNode:addChild(iconSpr)
            end

            if isRewardStatus and iconSpr then
                CCCommonUtilsForLua:setSpriteGray(iconSpr, true)
            end

            local labelName = cc.Label:create()
            labelName:setString(nameStr)
            labelName:setSystemFontSize(22)
            labelName:setColor(cc.c3b(125,98,63))
            labelName:setAnchorPoint(ccp(0, 0.5))
            labelName:setPosition(ccp(120, 60))
            labelName:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
            cellNode:addChild(labelName)

            if num then
                local labelNum = cc.Label:create()
                labelNum:setString(string.format("x%s", CC_CMDITOA(num)))
                labelNum:setSystemFontSize(22)
                labelNum:setColor(cc.c3b(156,18,0))
                labelNum:setAnchorPoint(ccp(1, 0.5))
                labelNum:setPosition(ccp(viewSize.width - 30, 60))
                labelName:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
                cellNode:addChild(labelNum)
            end
            
            self.totalHeight = self.totalHeight + cellHeight
            cellNode:setPositionY(-self.totalHeight)
            self.nodeList:addChild(cellNode)
        end
    end
end

function MailGiftReadView:setButtons(viewSize)
    local btnSize = CCSize(170, 64)
    local nodeBtns = CCNode:create()

    local rewardId = self.mailInfo:getProperty("rewardId")
    local contents = self.mailInfo:getProperty("contents")
    if string.isNilOrEmpty(rewardId) == false then
        local btnReward = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn03.png'))
        btnReward:setPreferredSize(btnSize)
        btnReward:addHandleOfControlEvent(function(...) self:onClickBtnReward(btnReward) end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btnReward:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        local canGet = self.mailInfo:getProperty("rewardStatus") == 0 
        local btnName = canGet and getLang("101313") or getLang("101386")
        CCCommonUtilsForLua:setButtonTitle(btnReward, btnName)       -- 101313=领取
        -- if self.isGetReward or self.mailInfo:getProperty("rewardStatus") ~= 0 then
        --     btnReward:setEnabled(false)
        -- end
        self.btnReward = btnReward
        nodeBtns:addChild(btnReward)
    end

    local middleX = viewSize.width / 2
	local children = nodeBtns:getChildren()
    local count = nodeBtns:getChildrenCount()
    if count == 1 then
        children[1]:setPositionX(middleX)
    end
    if count > 0 then
        self.totalHeight = self.totalHeight -50
        nodeBtns:setPositionY(-self.totalHeight)
        self.nodeList:addChild(nodeBtns)
    end
end

function MailGiftReadView:onEnter()
    registerScriptObserver(self, self.refreshView, "mailGetRewardRefresh")
    registerScriptObserver(self, self.refreshRewardBack, "mailGetRewardCmdBack")
end

function MailGiftReadView:onExit()
    unregisterScriptObserver(self, "mailGetRewardRefresh")
    unregisterScriptObserver(self, "mailGetRewardCmdBack")
end

function MailGiftReadView:onClickBtnReward()
    if (self.mailInfo:getProperty("rewardStatus") == 0 and string.isNilOrEmpty(self.mailInfo:getProperty("rewardId")) == false )then
        if PopupViewController:call("getPlayingInAnim") then
            return
        end
        local mbLevel = self.mailInfo:getProperty("mbLevel")
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if mbLevel > 0 and mbLevel >= mainCityLv then
            CCCommonUtilsForLua:call("flyText", getLang("105784", tostring(mbLevel)))
            return
        end
        -- if self.btnReward then self.btnReward:setEnabled(false) end
        self.isGetReward = true
        MailController:call("mailGetReward", self.mailInfo:getProperty("uid"), self.mailInfo:getProperty("type"))
    else
        local toName = self.mailInfo:getProperty("fromName")
        local mailUid = self.mailInfo:getProperty("uid")
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MailWritePopUpView"), "name")
        dict:setObject(CCString:create(toName), "param")
        dict:setObject(CCString:create(mailUid), "thxMail")
        LuaController:call("openPopViewInLua", dict)
    end
end

-- 点击删除邮件
function MailGiftReadView:onDeleteClick()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end
    if self.mailInfo:getProperty("rewardStatus") == 0 and string.isNilOrEmpty(self.mailInfo:getProperty("rewardId")) == false then
        LuaController:flyHint("", "", getLang("105512"))    --105512=请领取奖励后再删除邮件！
        return
    end
    if self.mailInfo:getProperty("save") ~= 0 then
        LuaController:flyHint("", "", getLang("105575"))    --105575=邮件已锁定。
        return
    end

    -- 105570=您真的要删除该邮件吗？
    YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() 
        MailController:call("getInstance"):call("removeMail", self.mailInfo:getProperty("uid"), tostring(self.mailInfo:getProperty("type")))
        PopupViewController:call("goBackPopupView")
    end ), false)
end

function MailGiftReadView:onAddSaveClick()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end
    if self.mailInfo:getProperty("save") == 1 then       
        MailController:call("cancelSaveMailFromServer", self.mailInfo:getProperty("uid"), self.mailInfo:getProperty("type"))
        self.mailInfo:setProperty("save",0)
        LuaController:flyHint("quest_icon_1.png", "", getLang("105576")) 
        self.ui.m_addSaveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Mail_unlock.png"), CCControlStateNormal) 
    else
        if MailController:call("isMailFull", 2) then --SAVEMAIL
            CCCommonUtilsForLua:call("flyText", "full")
            return
        end  
        MailController:call("saveMailFromServer", self.mailInfo:getProperty("uid"),self.mailInfo:getProperty("type"))
        self.mailInfo:setProperty("save",1)
        LuaController:flyHint("quest_icon_1.png", "", getLang("105575"))  
        self.ui.m_addSaveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Mail_lock.png"), CCControlStateNormal)
    end
end

function MailGiftReadView:onClickBtnDrawCode()
    CCDeviceForLua:call("clipboardSetText", self.mailInfo:getProperty("drawCode"))
    LuaController:flyHint("", "", getLang("105078"))    --105078=复制完成
end

function MailGiftReadView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

function MailGiftReadView:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function MailGiftReadView:onClickBtnRight()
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

return MailGiftReadView