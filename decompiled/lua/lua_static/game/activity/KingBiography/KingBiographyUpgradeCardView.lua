local KingBiographyUpgradeCardView =
    class(
    "KingBiographyUpgradeCardView",
    function()
        return PopupBaseView:create()
    end
)
KingBiographyUpgradeCardView.__index = KingBiographyUpgradeCardView

function KingBiographyUpgradeCardView:create(bookType, cardIndex)
    local view = KingBiographyUpgradeCardView.new()
    Drequire("game.activity.KingBiography.KingBiographyUpgradeCardView_ui"):create(view, 0)
    if view:initView(bookType, cardIndex) == false then
        return nil
    end
    return view
end

function KingBiographyUpgradeCardView:initView(bookType, cardIndex)
    self:call("setModelLayerOpacity", 0)
    -- registerNodeEventHandler(self)
    self.bookType = bookType
    self.cardIndex = cardIndex
    self.ctl = require("game.activity.KingBiography.KingBiographyController"):getInstance()
    self.m_touchIdx = 0
    self.isLongPressing = false
    self.upgradeClickNum = 0
    self.curPowerNum = 0
    self.addPowerNum = 0
    self.longPressOldLv = -1
    self.longPressCount = 0
    self:registerTouchFuncs()
    self:refreshView(true)

    local function callback1(self, ref)
        if nil == ref then
            return
        end
        local itemId = ref:getValue()
        if tostring(itemId) == tostring(self.needItemId) then
            self:refreshItemCount()
            self.ctl:checkTotalRedPointNum()
            CCSafeNotificationCenter:postNotification("KingBiography:refreshRedPoint", CCString:create(self.bookType))
        end
    end
    registerScriptObserver(self, callback1, MSG_TOOL_CHANGE)

    if not self.ctl:checkBiographyPowerOpen() then
        local y = self.ui.m_contentNode:getPositionY()
        self.ui.m_contentNode:setPositionY(y+20)
    end
    self.ui.m_upgradeBtn:setSwallowsTouches(false)

    return true
end

function KingBiographyUpgradeCardView:onCleanup()
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function KingBiographyUpgradeCardView:onEnter()
    registerScriptObserver(self, self.upgradeCardBack, "KingBiography:upgradeCard")
end

function KingBiographyUpgradeCardView:onExit()
    unregisterScriptObserver(self, "KingBiography:upgradeCard")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

local pressCount = 3
function KingBiographyUpgradeCardView:update(dt)
    -- 连点提示
    if self.upgradeClickNum >= pressCount then
        self:unschedulePressNum()
        local pNode = self.ui.m_upgradeBtn:getParent()
        local tipNode = Drequire("game.CommonPopup.LongPressTipNode"):create({content="53109801", contentShowTime= 1, moduleType = 31})
        if tipNode then
            local px,py = self.ui.m_upgradeBtn:getPosition()

            local width =  self.ui.m_upgradeBtn:getContentSize().width 
        --  tipNode:setPosition(cc.p(px - width/3, py))
            tipNode:setPosition(cc.p(px, py))
            pNode:addChild(tipNode)
        end
    end

    if self.isLongPressing then
        self.isLongPressing = self.m_touchIdx ~= 0

        if self.isLongPressing and self.longPressOldLv == -1 then
            local detail = self.ctl:getCardDetail(self.bookType, self.cardIndex)
            local lv = (detail and detail.data and detail.data.config) and detail.data.config.level or 0
            self.longPressOldLv = lv
            self.longPressCount = self.longPressCount + 1
        end
        if self.isLongPressing == false and self.addPowerNum>0 then
            local detail = self.ctl:getCardDetail(self.bookType, self.cardIndex)
            local lv = (detail and detail.data and detail.data.config) and detail.data.config.level or 0
            local difLv = lv - self.longPressOldLv
          --  LogController:postEventLog("BI_KINGDOM_BIOGRAPHY_LONGPRESS", {uid=PlayerInfoController:getUid(), time=getTimeStamp(), bookType=self.bookType, cardIndex=self.cardIndex, difLv=difLv,type = 1})

            LogController:postEventLog("BI_CLICKRESPOSE_LONGPRESS", {uid=PlayerInfoController:getUid(), time=getTimeStamp(),count = tostring(self.longPressCount) ,type = tostring(1)})

           self:createParticle()
            self.longPressOldLv = -1
        end
        self:updatePressSend()
    end
end

function KingBiographyUpgradeCardView:updatePressSend()
    if not self.isLongPressing then
        return
    end
    if self.upgrading then
        return
    end
    self:reqUpgrade(2)
end

function KingBiographyUpgradeCardView:upgradeCardBack(dict)
    local tbl = dictToLuaTable(dict)
    self.upgrading = false
    if tbl and tonumber(tbl.bookType) == tonumber(self.bookType) and
            tonumber(tbl.cardIndex) == tonumber(self.cardIndex)
    then
        if self.ctl:checkBiographyPowerOpen() then
            self:addAni(self.ui.m_numAniNode,"king_biography_card_upgrade_number",false,false)
            if tbl.isDirectUpgrade then
                self:addAni(self.ui.m_upgradeAniNode,"king_biography_card_upgrade_light",false,false)
            end
        else
            self:addAni(self.ui.m_upgradeAniNode,"king_biography_card_upgrade_light",false,false,function()
                self:addAni(self.ui.m_numAniNode,"king_biography_card_upgrade_number",false,false)
            end)
        end
        self:refreshView()
    end
end

function KingBiographyUpgradeCardView:onEnter()
    registerScriptObserver(self, self.upgradeCardBack, "KingBiography:upgradeCard")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.3, false)
    self:update(0)
end

function KingBiographyUpgradeCardView:onExit()
    unregisterScriptObserver(self, "KingBiography:upgradeCard")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function KingBiographyUpgradeCardView:refreshView(isInit)
    local detail = self.ctl:getCardDetail(self.bookType, self.cardIndex)
    if not detail or not detail.data then
        return
    end
    self:refreshCard(isInit)

    if detail.xml then
        local everyUpgradeDialogId = detail.xml.upgrade_dialogid
        local everyUpgradeValue = string.split(detail.xml.upgrade_value,";")
        local everyUpgradePercent = string.split(detail.xml.upgrade_percent,";")
        local param = {}
        for i, v in ipairs(everyUpgradeValue) do
            if v ~= "" then
               if everyUpgradePercent[i] and everyUpgradePercent[i]== "1" then
                  v = string.format('%.2f', tonumber(v)).."%"
               end
               param[i] = v
            end
        end
  
        self.ui.m_pLabelTTF103:setString(getLang(everyUpgradeDialogId, unpack(param)))
    end
    local lv = detail.data.config and detail.data.config.level or 0
    self.ui.m_curLvLabel:setString("Lv." .. lv)

    -- local effId, effValue
    -- local effects = detail.data.config and detail.data.config.effect
    -- effects = self.ctl:changeEffectToEffectGroup(effects) or {}
    -- for k, v in pairs(effects) do
    --     effId = k
    --     effValue = v
    --     break
    -- end
    local addAttiStr = self.ctl:getCardEffDialog(self.bookType, self.cardIndex, lv)
    -- self.ctl:getDialogByEffId(effId, effValue)
    
    self.ui.m_additionPropLabel:setString(addAttiStr)
    self.ui.m_additionPropLabel:setColor(cc.c3b(0x23, 0xb8, 0x26))
    self:refreshItemCount()
end

function KingBiographyUpgradeCardView:refreshItemCount()
    local detail = self.ctl:getCardDetail(self.bookType, self.cardIndex)
    if not detail then
        return
    end
    local detailData = detail.data
    if detailData and detailData.next_config and detailData.next_config.need and #detailData.next_config.need > 0 then
        self.ui.m_upgradeNode:setVisible(true)
        local str = detailData.next_config.need
        local arr = str:split(";")
        self.needItemId = tonumber(arr[1]) or 0
        self.needItemCount = tonumber(arr[2]) or 0

        local hasItemCount = 0
        local _tInfo = ToolController:call("getToolInfoByIdForLua", self.needItemId)
        if _tInfo then
            self.ui.m_itemIconSp:setSpriteFrame(CCLoadSprite:call("loadResource", _tInfo:getProperty("icon") .. ".png"))
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_itemIconSp, 70, true)
            hasItemCount = _tInfo:call("getCNT")
        end
        self.ui.m_hasItemCountLabel:setString("" .. CC_ITOA_2K(hasItemCount))
        self.ui.m_needItemCountLabel:setString("" .. CC_CMDITOA(self.needItemCount))
        if tonumber(hasItemCount) >= self.needItemCount then
            self.ui.m_hasItemCountLabel:setColor(cc.c3b(0xe3, 0xd2, 0xab))
        else
            self.ui.m_hasItemCountLabel:setColor(cc.c3b(0xe3, 0x23, 0x33))
        end
        self.hasItemCount = tonumber(hasItemCount) or 0

        -- 直升
        local directUpItemStr = (detailData and detailData.card_info) and detailData.card_info.direct_upgrade_items or ""
        self.directUpItemStr = directUpItemStr
        local showDirectUp = not string.isNilOrEmpty(directUpItemStr)
        self.ui.m_directUpNode:setVisible(showDirectUp)
        if showDirectUp then
            local node = self.ui.m_directUpNode:getChildByTag(1)
            if not node then
                local function cbFun ()
                    local function confirmFunc ()
                        self.ctl:doUpgradeCard(self.bookType, self.cardIndex, true)
                    end
                    YesNoDialogExp(getLang("53109802"), getLang("53109803"), confirmFunc, {itemCostStr=self.directUpItemStr})
                end
                node = Drequire("game.CommonPopup.DirectUpNode"):create({directCostStr = self.directUpItemStr,confirmFunc = cbFun})
                node:setTag(1)
                self.ui.m_directUpNode:addChild(node)
            end
            node:refreshItem()
        end
    else
        self.ui.m_upgradeNode:setVisible(false)
    end

    self.ui.m_pLabelTTF98:setString("/")
end

function KingBiographyUpgradeCardView:refreshCard(isInit)
    local i = 1
    local detail = self.ctl:getCardDetail(self.bookType, self.cardIndex)
    if not detail then
        return
    end
    local pic = detail.xml and detail.xml.pic or "Icon_biography_card_10kings"
    self.ui["m_bookBgSp" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", pic .. ".png"))

    local lv = detail.data and detail.data.config and detail.data.config.level or 0
    if self.ctl:checkLevelOptiOpen() then
        self.ui["m_numOrderLabel" .. i]:setString("NO." .. atoi(detail.data.order))
    else
        self.ui["m_numOrderLabel" .. i]:setString("NO." .. detail.data.index)
    end
    self.ui["m_bookLvLabel" .. i]:setString("Lv." .. lv)
    local isMaxLv = not (detail.data and detail.data.next_config)
    self.ui["m_bookLvLabel" .. i]:setVisible(not isMaxLv)
    self.ui["m_bookMaxlvSp" .. i]:setVisible(isMaxLv)

    local offset = (detail.xml and detail.xml.name_offset ~= "" and detail.xml.name_offset or "0,0"):split(",")
    if #offset ~= 2 then
        offset[1] = 0
        offset[2] = 0
    end
    self.ui["m_nameOffsetNode"..i]:setPosition(ccp(tonumber(offset[1]), tonumber(offset[2])))
    
    if detail.data and detail.data.card_info then
        if tonumber(detail.data.card_info.type) == 1 
            and detail.data.card_info.u_info then
            local u_info = detail.data.card_info.u_info
            local sid = detail.data.card_info.sid or 0
            local str = u_info.name
            if u_info.abbr and u_info.abbr ~= "" then
                str = "(" .. u_info.abbr .. ") " .. str
            end
            -- self.ui["m_playerNameLabel" .. i]:setDimensions(140, 0)
            self.ui["m_playerNameLabel" .. i]:setString(str)
            self.ui["m_kingdomLabel" .. i]:setString(getLang("105300") .. ":" .. sid)

            self.ui["m_headNode" .. i]:removeAllChildren()
            local pic = u_info.pic
            if not pic or pic == "0" then
                pic = "g044.png"
            else
                pic = pic .. ".png"
            end
            local head = CCLoadSprite:call("createSprite", pic)
            -- head:setScale(0.5)
            CCCommonUtilsForLua:call("setSpriteMaxSize", head, 75, true)
            self.ui["m_headNode" .. i]:addChild(head)
            local picVer = tonumber(u_info.picVer or 0)
            local uid = u_info.uid
            local m_headImgNode = HFHeadImgNode:call("create")
            if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
                m_headImgNode:call(
                    "initHeadImgUrl2",
                    self.ui["m_headNode" .. i],
                    CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),
                    1.0,
                    75,
                    true
                )
            end
        else
            self.ui["m_kingdomLabel" .. i]:setString("")
            self.ui["m_headNode" .. i]:removeAllChildren()
            local str = detail.xml and detail.xml.card_name or ""
            if str ~= "" then
                str = getLang(str)
            end
            self.ui["m_playerNameLabel" .. i]:setString(str)
        end
    end
   
    if self.ctl:checkBiographyPowerOpen() then
        local powerNum = self.ctl:getBookCardPower(detail.data)
        local addPower = powerNum - self.curPowerNum
        if self.isLongPressing then
            self.addPowerNum = self.addPowerNum + addPower
        end
        self.curPowerNum = powerNum
        self.ctl:addAndUpdatePower(self.ui.m_nodePower,powerNum)
        if not isInit and addPower ~= 0 then
            self:addPowerAni(addPower)
        end
    end
end

function KingBiographyUpgradeCardView:onClickUpgrade()
    if self.isLongPressing then
        return 
    end
    self:reqUpgrade(1)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function KingBiographyUpgradeCardView:reqUpgrade(opType)
    if self.hasItemCount >= self.needItemCount then
        if self.ctl:checkLongPressOpen() and not self.isLongPressing then
            self.upgradeClickNum = self.upgradeClickNum + 1
        end
        self.upgrading = true
        self.ctl:doUpgradeCard(self.bookType, self.cardIndex, false)
    else
        if opType == 2 then
            self.m_touchIdx = 0
            CCCommonUtilsForLua:call("flyHint", "", getLang("164457"))
            return
        end
        self:onGetItemClick()
    end
end

function KingBiographyUpgradeCardView:onGetItemClick()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.needItemId))
end

function KingBiographyUpgradeCardView:onTouchBegan(x, y)
    self.touchType = nil
    self.m_tp = ccp(x, y)
    self.m_tt = GlobalData:call("getTimeStamp")
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end

    if self.ctl:checkLongPressOpen() and isTouchInside(self.ui.m_upgradeBtn, x, y) then
        self.m_touchIdx = 1
        self.touchType = 2
        self:schedulePressNum()
        self:schedulePressLong()
    end
    return true
end

function KingBiographyUpgradeCardView:onTouchMoved(x, y)
end

function KingBiographyUpgradeCardView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y) == false then
        PopupViewController:call("removePopupView", self)
    end
    self.m_touchIdx = 0
    self.touchType = nil
end

function KingBiographyUpgradeCardView:addAni(node,name,loop,isRemove,cbfun)
    if isRemove then
        node:removeAllChildren()
    end
    local aniObj = AvatarController:getInstance():createNodeByAvatarConfig(name, 0, 0, loop)
    if aniObj and aniObj.animationObj then
        node:addChild(aniObj)
        local function CallBack(event)
            node:removeChild(aniObj)
            if cbfun then cbfun() end
        end
        aniObj.animationObj:registerSpineEventHandler(CallBack,spEventType.SP_ANIMATION_COMPLETE)
    end
end

function KingBiographyUpgradeCardView:addPowerAni(powerNum)
    self.ui.m_lbAddPower:setString("+"..CC_CMDITOA(powerNum))
    self.ui.m_powerAniNode:setVisible(true)

    self:addAni(self.ui.m_powerAni,"king_biography_powerup",false,true,function()
        self.ui.m_powerAniNode:setVisible(false)
        CCSafeNotificationCenter:postNotification("KingBiography:upgradeCardRefreshPower")
    end)
    if self.isLongPressing then
        return
    end
    self:createParticle()
end

function KingBiographyUpgradeCardView:createParticle()
    self.addPowerNum = 0
    
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"  
    local particle = ParticleController:call("createParticleForLua", rootPath.."king_zhandoulitisheng_lizi.plist")
    if not particle then
        return
    end
    local pos = cc.p(self.ui["m_particleNode0"]:getPositionX(),self.ui["m_particleNode0"]:getPositionY())
    particle:setScale(1)
    particle:setPosition(pos)
    self.ui.m_particleNode:addChild(particle, -1)
    local toNode = self.ui.m_particleNode
    local toPos = self.ui.m_particleNode:convertToNodeSpace(toNode:convertToWorldSpace(cc.p(0,0)))
    local fromNode = self.ui.m_particleNode5
    local fromPos = self.ui.m_particleNode:convertToNodeSpace(fromNode:convertToWorldSpace(cc.p(0,0)))
    local posTbl = {}
    index = 0
    for i = 1, 3, 1 do
        local idx = index + i > 4 and (index + i)%4 or index + i
        local pos = cc.p(self.ui["m_particleNode"..idx]:getPositionX(),self.ui["m_particleNode"..idx]:getPositionY())
        table.insert(posTbl,pos)
    end
    local moveto1 = cc.MoveTo:create(0.2, posTbl[1])
    local moveto2 = cc.MoveTo:create(0.2, posTbl[2])
    local moveto3 = cc.MoveTo:create(0.2, posTbl[3])
    local moveto4 = cc.MoveTo:create(0.2, fromPos)
    local callFunc = cc.CallFunc:create(function ( ... )
        self.ui.m_particleNode:removeChild(particle)
        self:addAni(self.ui.m_refPowerAni,"king_biography_powerup_baodian",false,false)
    end)
    local sequence = cc.Sequence:create(moveto1,moveto2,moveto3,moveto4,cc.DelayTime:create(0.1),callFunc)
    particle:runAction(sequence)
end

function KingBiographyUpgradeCardView:schedulePressNum()
    if not self.m_numEntryId then
        self.m_numEntryId = self:getScheduler():scheduleScriptFunc(function(dt) 
            if not tolua.isnull(self) then
                self:unschedulePressNum()
            end
        end, 1, false)
    end
end

function KingBiographyUpgradeCardView:unschedulePressNum()
    self.upgradeClickNum = 0
	if self.m_numEntryId then
		self:getScheduler():unscheduleScriptEntry(self.m_numEntryId)
		self.m_numEntryId = nil
	end
end

function KingBiographyUpgradeCardView:schedulePressLong()
	self:unschedulePressLong()
	self.m_pressEntryId = self:getScheduler():scheduleScriptFunc(function(dt) 
		if not tolua.isnull(self) then
            self.isLongPressing = self.m_touchIdx ~= 0
            self.longPressCount =  0
            self:unschedulePressLong()
        end
	end, 0.5, false)
end

function KingBiographyUpgradeCardView:unschedulePressLong()
	if self.m_pressEntryId then
		self:getScheduler():unscheduleScriptEntry(self.m_pressEntryId)
		self.m_pressEntryId = nil
	end
end

return KingBiographyUpgradeCardView
