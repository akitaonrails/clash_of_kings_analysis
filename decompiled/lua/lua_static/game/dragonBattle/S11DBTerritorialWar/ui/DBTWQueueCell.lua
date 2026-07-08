local DBTWQueueCell = class("DBTWQueueCell", cc.Layer)

function DBTWQueueCell:create(uuid)
    local cell = DBTWQueueCell.new(uuid)
    Drequire("game.dragonBattle.S11DBTerritorialWar.ui.DBTWQueueCell_ui"):create(cell, 0)
    if cell:initCell() then return cell end
end

function DBTWQueueCell:ctor(uuid)
    self.uuid = uuid
    self.ctrl = DBTerritorialWarController.getInstance().carrCtl
end

-- 1 返回 加速
-- 2 集结 查看
-- 3 驻守 返回
-- 4 行军  加速
local buttonName =  {
    ["1"] = getLang("104903"),
    ["2"] = getLang("115137"),
    ["3"] = getLang("132169"),
    ["4"] = getLang("104903"),
}
function DBTWQueueCell:getMarchState(marchInfo)
    if marchInfo.marchType == MarchMethodType.MethodRally or marchInfo.marchType == MarchMethodType.MethodUnion then 
        local rallyState = marchInfo:getRallyState()
        return tostring(rallyState)
    else 
        if marchInfo:isOccupy() then 
            return "3"
        end  
        if marchInfo:isBack() then 
            return "1"
        end 
    end
    return "4"
end 

function DBTWQueueCell:updateCell(marchInfo)
    local state = self:getMarchState(marchInfo)
    local name = buttonName[state]
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cdBtn,name) -- 115137=查看

    local size = self.ui.m_bar:getContentSize()
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    local isRally = marchInfo and marchInfo:getRallyState() == 2
    self.sfName = isRally and "exp_progress.png" or "cd_bar1.png"
    local sf = CCLoadSprite:call("loadResource", self.sfName)
    self.ui.m_bar:setSpriteFrame(sf)
    self.ui.m_bar:setContentSize(size)
end 

function DBTWQueueCell:initCell()
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then return false end
    registerTouchHandler(self)

    self:updateCell(marchInfo)
    self.ui.m_cdBtn:setVisible(true)
    
    if marchInfo.marchHero and  marchInfo.marchHero then 
        local  heroInfo = marchInfo.marchHero[1]
        if heroInfo and  heroInfo.generalId ~= "" then 
            self.ui.m_icon:setVisible(true)
            local headName = self:getPosterPic(heroInfo.generalId)
            local frame = CCLoadSprite:call("getSF",headName)
            if frame then
                self.ui.sphead:setSpriteFrame(frame)
            end
            CCCommonUtilsForLua:setSpriteMaxSize(self.ui.sphead, 40 , true)
        end 
    end 
   
    return true
end

function DBTWQueueCell:getPosterPic(pic_id_1)
	local pic = CCCommonUtilsForLua:getPropById(pic_id_1, "pic")
	return pic .. ".png"
end

function DBTWQueueCell:update(dt)
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then return end

    local temp = ""
    local viewTime = ""
    local isBarView  = true 
    if marchInfo:isOccupy() then  
        isBarView = false
    end 
    local now = WorldController:call("getTime")
    local startTime = marchInfo.startTime
    local endTime = marchInfo.endTime
    
    local leftTime = endTime - now
    leftTime = leftTime > 0 and leftTime or 0
    local totalTime = endTime - startTime
    viewTime = format_time_q(leftTime / 1000)
    local macheModel = self.ctrl:getMarchInfo(marchInfo.targetUuid)
    local pos = macheModel and macheModel:getLocation() or marchInfo.endPointMap
    local point = WorldController:call("getTilePointByViewPoint", pos)
    if marchInfo.marchType == MarchMethodType.MethodRally or marchInfo.marchType == MarchMethodType.MethodUnion then -- 集结
        local rallyState = marchInfo:getRallyState()--1返回 2集结 3驻守 4行军
        if rallyState == 2 then
            isBarView = true
            temp = getLang("115136") --115136=集结中
            startTime = marchInfo.allianceTeamCreateTime
            endTime = marchInfo.startTime
            leftTime = endTime - now
            leftTime = leftTime > 0 and leftTime or 0
            totalTime = endTime - startTime
            viewTime = format_time_q(leftTime / 1000)
        elseif rallyState == 3 then
            temp = getLang("165279")
            if point then
                viewTime =  getLang("113104", tostring(math.floor(point.x)), tostring(math.floor(point.y)))
            end
        elseif rallyState == 1 then
            temp = getLang("132169")-- 132169=返回
        else
            if point then
                temp = getLang("108740", tostring(math.floor(point.x)), tostring(math.floor(point.y)))
            end
        end
    else
        if marchInfo:isBack() then
            temp = getLang("132169")
        elseif marchInfo:isOccupy() then
            temp = getLang("165279")
            if point then
                viewTime =  getLang("113104", tostring(math.floor(point.x)), tostring(math.floor(point.y)))
            end
        else 
            if point then
                temp = getLang("108740", tostring(math.floor(point.x)), tostring(math.floor(point.y)))
            end
        end
    end
    local scale = 1 - leftTime / totalTime
    scale = scale < 1 and scale or 1
    self.ui.m_bar:setScaleX(scale)
    self.ui.m_bar:setVisible(isBarView)
    self.ui.m_nameLabel:setString(temp)
    self.ui.m_timeLabel:setString(viewTime)
    self:updateCell(marchInfo)
end

function DBTWQueueCell:onEnter()
    self:update(0)
    local function update(dt) self:update(dt) end 
	self.entry = scheduleLuaScriptFunc(self, self.update)
end

function DBTWQueueCell:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function DBTWQueueCell:onTouchBegan(x, y)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId == SCENE_ID_WORLD then
        if isTouchInside(self.ui.m_bg, x, y) and self:isVisible(true) then 
            return true
        end
    end
end

function DBTWQueueCell:onTouchEnded(x, y)
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then return end
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId == SCENE_ID_WORLD then
        local macheModel = self.ctrl:getMarchInfo(marchInfo.targetUuid)
        local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
        local pos = macheModel and macheModel:getLocation() or marchInfo.endPointMap
        local point = WorldController:call("getTilePointByViewPoint", pos)
        if marchInfo:isOccupy() or (marchInfo:getRallyState() == 2) then
            if point then
                WorldMapView:call("gotoTilePoint1", point, selfServerId)
            end
        else
            if point then
                WorldMapView:call("gotoTilePoint1", point, selfServerId)
                self.ctrl:showTroopInfo(marchInfo.uuid)
                self.ctrl.followMarchId = marchInfo.uuid
            end
        end
    end
end

-- 1 返回 加速
-- 2 集结 查看
-- 3 驻守 返回
-- 4 行军  加速
--exp_progress
function DBTWQueueCell:onCDClick()
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then return end
    
    local marchUuid =  marchInfo.uuid
    local state = self:getMarchState(marchInfo)
    if state == "2"   then  --发起集结
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceWarView"), "name")
        LuaController:call("openPopViewInLua", dict)
    elseif state == "3" then --召回
        if marchInfo:isOccupy() then
            self:goHome()
        else
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(marchUuid), "uuid")
            local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_MARCH_CANCEL, dict)
            PopupViewController:addPopupInView(view)
        end 
    elseif state == "1" or state == "4" then 
        local startTime = GlobalData:call("changeTime", marchInfo.startTime / 1000)
        local endTime = GlobalData:call("changeTime", marchInfo.endTime / 1000)
        if marchInfo and marchInfo.ownerType == PlayerType.PlayerSelf 
            and not string.isNilOrEmpty(marchInfo.teamUid) 
            and marchInfo.stateType ~= MarchStateType.StateReturn then
            marchUuid = marchInfo.teamUid
        end
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("UseCDToolView"), "name")
        dict:setObject(CCString:create(marchUuid), "uuid")
        dict:setObject(CCString:create("-3"), "qid")
        dict:setObject(CCString:create("1"), "timeFlag")
        dict:setObject(CCString:create(tostring(startTime)), "startTime")
        dict:setObject(CCString:create(tostring(endTime)), "endTime")
        LuaController:call("openPopViewInLua", dict) 
    else
    end
end

function DBTWQueueCell:goHome()
    local uuid = self.uuid
    local function confirmFunc()
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(tostring(uuid)), "marchId")        
        WorldMapView:call("afterMarchCancel", dict)
    end
    YesNoDialog:call("show", getLang("110098"), cc.CallFunc:create(confirmFunc))
end

return DBTWQueueCell

