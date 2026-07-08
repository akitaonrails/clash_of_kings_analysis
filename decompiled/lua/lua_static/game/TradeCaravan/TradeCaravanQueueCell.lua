local TradeCaravanQueueCell = class("TradeCaravanQueueCell", cc.Layer)

function TradeCaravanQueueCell:create(uuid)
    local cell = TradeCaravanQueueCell.new(uuid)
    Drequire("game.TradeCaravan.TradeCaravanQueueCell_ui"):create(cell, 0)
    if cell:initCell() then return cell end
end

function TradeCaravanQueueCell:ctor(uuid)
    self.uuid = uuid
    self.ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
end

function TradeCaravanQueueCell:initCell()
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then return false end

    registerTouchHandler(self)

    local size = self.ui.m_bar:getContentSize()
    local sf = CCLoadSprite:call("loadResource", "cd_tiao_02.png")
    self.ui.m_bar:setSpriteFrame(sf)
    self.ui.m_bar:setContentSize(size)

    if marchInfo:isDarts() then
        self.ui.m_cdBtn:setVisible(false)

        local bgSize = self.ui.m_bg:getContentSize()
        self.ui.m_bar:setContentSize(bgSize)
    else
        self.ui.m_cdBtn:setVisible(true)
    end

    return true
end

function TradeCaravanQueueCell:update(dt)
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then return end

    local now = WorldController:call("getTime")

    local startTime = marchInfo.startTime
    local endTime = marchInfo.endTime

    local leftTime = endTime - now
    leftTime = leftTime > 0 and leftTime or 0
    
    local totalTime = endTime - startTime
    local scale = 1 - leftTime / totalTime
    scale = scale < 1 and scale or 1
    self.ui.m_bar:setScaleX(scale)

    local temp = getLang("53109943")
    self.ui.m_nameLabel:setString(temp)
    self.ui.m_timeLabel:setString(format_time_q(leftTime / 1000))
end

function TradeCaravanQueueCell:onEnter()
    self:update(0)
    local function update(dt) self:update(dt) end 
	self.entry = scheduleLuaScriptFunc(self, self.update)
end

function TradeCaravanQueueCell:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function TradeCaravanQueueCell:onTouchBegan(x, y)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId == SCENE_ID_WORLD then
        if isTouchInside(self.ui.m_bg, x, y) and self:isVisible(true) then 
            return true
        end
    end
end

function TradeCaravanQueueCell:onTouchEnded(x, y)
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then return end

    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId == SCENE_ID_WORLD then
        local marchInfo = self.ctrl:getMarchInfo(self.uuid)
        local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
        local x, y = marchInfo:getMarchNodePos()
        if x and y then
            local point  = WorldController:call("getTilePointByViewPoint", ccp(x, y))
            WorldMapView:call("gotoTilePoint1", point, selfServerId)
            self.ctrl:showTroopInfo(marchInfo.uuid)
            self.ctrl.followMarchId = marchInfo.uuid
        end
    end
end

function TradeCaravanQueueCell:onCDClick()
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then return end

    if marchInfo.tmpPointId > 0 then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(marchInfo.escortUuid), "uuid")
        local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_TRADECARAVAN_CANCEL, dict)
        PopupViewController:addPopupInView(view) 
    else
        local startTime = GlobalData:call("changeTime", marchInfo.startTime / 1000)
        local endTime = GlobalData:call("changeTime", marchInfo.endTime / 1000)

        local dict = CCDictionary:create()
        dict:setObject(CCString:create("UseCDToolView"), "name")
        dict:setObject(CCString:create(marchInfo.uuid), "uuid")
        dict:setObject(CCString:create("-3"), "qid")
        dict:setObject(CCString:create("1"), "timeFlag")
        dict:setObject(CCString:create(tostring(startTime)), "startTime")
        dict:setObject(CCString:create(tostring(endTime)), "endTime")
        LuaController:call("openPopViewInLua", dict) 
    end
end

return TradeCaravanQueueCell

