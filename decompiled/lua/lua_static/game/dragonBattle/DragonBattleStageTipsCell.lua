local DragonBattleStageTipsCell = class("DragonBattleStageTipsCell", cc.Layer)

function DragonBattleStageTipsCell:create()
    local cell = DragonBattleStageTipsCell.new()
    Drequire("game.dragonBattle.DragonBattleStageTipsCell_ui"):create(cell, 0)
    return cell
end

function DragonBattleStageTipsCell:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ui")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")

    self.ctrl = require("game.dragonBattle.DragonBattleTipsController").getInstance()
    self.maxShowTime = self.ctrl:getTipShowTime()
end

function DragonBattleStageTipsCell:setData(data,index)
    self.m_index = index
    self.m_data = data
    self.ui.m_lbTime:setString(CC_SECTOA(data.addTime))
    self.ui.m_lbTime:setVisible(false)
    local cfg = self.ctrl:getTipsCfgByKey(data.stageKey)
    local icon = cfg and cfg.icon or ""
    local name = cfg and cfg.name or ""
    local des = cfg and cfg.des or ""
    if data.icon then icon = data.icon end
    if data.name then name = data.name end
    if data.des then des = data.des end
    local et = data.addTime + self.maxShowTime
    utils.attachCDForLabel(self.ui.m_lbTime, et,nil,nil,nil)
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(icon..".png")
    if sf then
        self.ui.m_icon:setSpriteFrame(sf)
    end
    -- self.ui.m_stageName:setString(getLang(name))

    local viewSize = self.ui.m_lbDesNode:getContentSize()
    if string.isNilOrEmpty(name) then
        self.ui.m_clipNode:setPositionY(100)
        viewSize.height = viewSize.height + 20
        self.ui.m_clipNode:setContentSize(viewSize)
    else
        self.ui.m_clipNode:setPositionY(75)
        local nameLabel= IFHyperlinkText:call("create", getLang(name),cc.size(viewSize.width, 0), false, false)
        nameLabel:setAnchorPoint(ccp(0,0.5))
        self.ui.m_nameNode:removeAllChildren()
        self.ui.m_nameNode:addChild(nameLabel)
    end
    self.ui.m_lbDesNode:setContentSize(viewSize)

    local text = getLang(des)
    if data.stageKey == "Skill" then
        text = getLang(des, data.allianceName, data.level, data.num)
    elseif data.stageKey == "Building" then
        text = getLang(des, data.allianceName, data.buildName)
    end
    self.ui.m_lbDesNode:removeAllChildren()
    self.isDesOverlen = false
    local descLabel = IFHyperlinkText:call("create", text,cc.size(viewSize.width, 0), false, false)
    local vHeight = viewSize.height
    local labelSize = descLabel:getContentSize()
    local x,y = self.ui.m_lbDesNode:getPosition()
    descLabel:setAnchorPoint(ccp(0,1))
    descLabel:setPosition(cc.p(0,vHeight))
    descLabel:setTag(1)
    self.ui.m_lbDesNode:addChild(descLabel)

    self.isDesOverlen = labelSize.height > viewSize.height
    if self.isDesOverlen then
        self.labelSize = labelSize
        local descLabel2 = IFHyperlinkText:call("create", text,cc.size(viewSize.width, 0), false, false)
        descLabel2:setAnchorPoint(ccp(0,1))
        descLabel2:setPosition(cc.p(0,vHeight-labelSize.height-10))
        descLabel2:setTag(2)
        self.ui.m_lbDesNode:addChild(descLabel2)
    end
    
    self:initTouchEvent()
end

function DragonBattleStageTipsCell:setCallBack(callback)
    self.m_callback = callback
end

function DragonBattleStageTipsCell:initTouchEvent()
    local function touchHandle( eventType, x, y )
        if type(x) ~= "number" then return end
        if eventType == "began" then
            self.pressDownPos = ccp(x,y)
            return touchInside(self.ui.m_pTouchLayer, x, y)
        elseif eventType == "ended" then
            if touchInside(self.ui.m_pTouchLayer, x, y) and ccpDistance(self.pressDownPos, ccp(x, y)) < 5 and self.m_callback then
                self.m_callback(self.m_index)
                self.pressDownPos = nil
                return true
            end
            return false
        end
    end

    self.ui.m_pTouchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_pTouchLayer:setTouchEnabled(true)
    self.ui.m_pTouchLayer:setSwallowsTouches(false)
end

function DragonBattleStageTipsCell:onCancelClick()
    self.ctrl:eraseOneTip(self.m_data)
end

function DragonBattleStageTipsCell:update(dt)
    if not self.isDesOverlen then return end
    local viewSize = self.ui.m_lbDesNode:getContentSize()
    local vHeight = viewSize.height
    local childTable = self.ui.m_lbDesNode:getChildren()
    for i = 1,#childTable do
        local descLb = childTable[i]
        local posY = descLb:getPositionY() + dt*5
        descLb:setPositionY(posY)
        if posY > self.labelSize.height+vHeight+10 then
            posY = -vHeight-10
            descLb:setPositionY(posY)
        end
    end
end

function DragonBattleStageTipsCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)
    local function playResult ()
        CCSafeNotificationCenter:call("postNotification", "msg_updateDBTips_EndTime")
        if self.m_callback then
            self.m_callback(self.m_index)
        end
	end
	runTimeDelayFunc(self, playResult, tonumber(self.maxShowTime))
end

function DragonBattleStageTipsCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

return DragonBattleStageTipsCell

