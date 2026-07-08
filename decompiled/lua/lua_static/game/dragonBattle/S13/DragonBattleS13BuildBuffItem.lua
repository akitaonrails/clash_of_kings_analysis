local DragonBattleS13BuildBuffItem = class("DragonBattleS13BuildBuffItem",function() 
    return cc.Layer:create()
end)

function DragonBattleS13BuildBuffItem:create()
    local cell = DragonBattleS13BuildBuffItem.new()
    CCBLoadFile('DragonBattleS13BuildBuffItem', cell)
    cell:initCell()
    return cell
end

function DragonBattleS13BuildBuffItem:initCell()
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13BuffIcon_face1")
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_science_face")--todomark test
    self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()

    self.canSelect = false
    self.isUnlock = true
    registerNodeEventHandler(self)

    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function DragonBattleS13BuildBuffItem:refreshCell(info, idx)
    self.m_buffInfo = info
	self.m_idx = idx
    local cfg = info.buffCfg or self.dbs13ctrl:getConfigModel():getDragonBuffCfgById(info.buffId)
    self.m_buffCfg = cfg
    self.canSelect = info.canSelect
    self.m_lock:setVisible(table.isNilOrEmpty(self.m_buffCfg))
    if table.isNilOrEmpty(info) or table.isNilOrEmpty(self.m_buffCfg) then
        return
    end
    self.m_bg:setVisible(info.showBg == true)
    self.m_bgKuang:setVisible(info.showBg ~= true)
    self.m_iconNode:setVisible(not table.isNilOrEmpty(self.m_buffCfg))
    -- self.m_lbName:setString(getLang(cfg.name) .. "_" .."\n"..cfg.id .. "(" .. cfg.target .. ")")
    self.m_selectSpr:setVisible(info.beSelect)
    local pic = info.selectSprType == 2 and "db_buff_xuanzhong2" or "db_buff_xuanzhong"
    local selectSprFrame = CCLoadSprite:call("getSF", pic..'.png')
    if selectSprFrame then
        self.m_selectSpr:setSpriteFrame(selectSprFrame)
    end
    if info.isUnlock ~= nil then
        self.isUnlock = info.isUnlock
    end
    -- self.m_lock:setVisible(not self.isUnlock)
    self:setItemIcon(cfg,info)  

    self.m_campSpr:setVisible(false)
    if info.allianceId then -- 0 红 1 蓝
        local campType = self.dbs13ctrl:getCampTypeByAId(info.allianceId)
        self.m_campSpr:setVisible(campType ~= -1)
        local campColor = campType == 1 and cc.c3b(0, 0, 255) or cc.c3b(255, 0, 0)
        self.m_campSpr:setColor(campColor)
    end
    if info.effectEndTime then
        self.m_buffInfo.effectEndTime = GlobalDataCtr.changeTime(atoi(info.effectEndTime)/1000)
    end
    self.m_lbCdTime:setVisible(false)
end

function DragonBattleS13BuildBuffItem:setSelectState(selectState)
    if not self.m_buffInfo then 
        return 
    end
    self.m_buffInfo.beSelect = selectState
    self.m_selectSpr:setVisible(selectState)
end

function DragonBattleS13BuildBuffItem:updateEffectTime()
    self.m_lbCdTime:setString("")
	if not self.m_buffInfo or not self.m_buffInfo.effectEndTime then return end
	local leftTime = self.m_buffInfo.effectEndTime - getWorldTime()
	if leftTime > 0 then
		self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
	end
end

function DragonBattleS13BuildBuffItem:updateStamp()
    local leftTime = self.m_buffInfo.effectEndTime - getWorldTime()
    if leftTime >= 0 then
        self.m_lbCdTime:setString(CC_SECTOA(leftTime))
    else
		self.m_lbCdTime:setString("")
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.m_buffInfo.buffId), "buffId")
        dict:setObject(CCString:create(self.m_buffCfg.skill_type), "skillType")
        CCSafeNotificationCenter:postNotification("msg_DBBuff_effectEndTime",dict)
    end
end

function DragonBattleS13BuildBuffItem:setItemIcon(cfg,info)
    if not self.iconSpr then
        local iconSpr = CCLoadSprite:call("createSprite", cfg.icon..'.png')
        self.iconSpr = iconSpr
        local size = iconSpr:getContentSize()
        local node = self:setMaskIcon(iconSpr)
        self.m_iconNode:addChild(node)
    end
    local frame = CCLoadSprite:call("getSF", cfg.icon..'.png')
    if frame then
        self.iconSpr:setSpriteFrame(frame)
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.iconSpr, 102, true)
    end
    local itemCanUnlock = self.ctrl:checkCanUnlockLevelBuffById(info.buffId)
    local isGray = info.isGray
    local curLevel = self.ctrl:getCurUnlockLevel()
    local showMask = curLevel == info.level and itemCanUnlock
    if showMask then
        isGray = false
    end
    CCCommonUtilsForLua:call("setSpriteGray", self.iconSpr, isGray)
    self.m_iconMaskSpr:setVisible(showMask)
    if showMask then
        local action1 = cc.FadeTo:create(1, 255)
        local action2 = cc.FadeOut:create(1)
        self.m_iconMaskSpr:runAction(cc.RepeatForever:create(cc.Sequence:create(cc.DelayTime:create(0.4), action1, action2)))
    else
        self.m_iconMaskSpr:stopAllActions()
    end
end 

function DragonBattleS13BuildBuffItem:setMaskIcon(sp)
    local stencilNode = cc.DrawNode:create()
	stencilNode:drawSolidCircle(ccp(0,0),45,0,50,ccc3(255,255,255))
    local clip = ClipWithShapeNode:call("create")
    clip:call("setStencil", stencilNode)
    clip:addChild(sp)
    clip:call("setAlphaThreshold", 0.05)
    clip:call("setInverted", false)
    return clip
end

function DragonBattleS13BuildBuffItem:onEnter()
    self:updateEffectTime()
end

function DragonBattleS13BuildBuffItem:onExit()
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function DragonBattleS13BuildBuffItem:onTouchBegan(x, y)
	if (isTouchInside(self.m_touchBg, x, y)) then
		self.m_touchPoint = ccp(x, y)
		return true
	end

    return false
end

function DragonBattleS13BuildBuffItem:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end

	if not self.canSelect then
        return 
    end
	local num = self.m_idx + 1
    local param = {num=num, id = self.m_buffInfo.buffId,level = self.m_buffInfo.level, touchPos = self.m_touchPoint }
	gNotifierCenter:trigger("msg_onClickDragonBattleS13BuildBuffSelect", param)
end

return DragonBattleS13BuildBuffItem