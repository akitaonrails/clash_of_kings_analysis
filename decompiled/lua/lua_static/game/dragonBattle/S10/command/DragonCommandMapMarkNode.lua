-- 巨龙S10 大地图和缩略图上标记
local DragonCommandMapMarkNode = class("DragonCommandMapMarkNode", cc.Node)

function DragonCommandMapMarkNode:create(param)
    local node = DragonCommandMapMarkNode.new()
    node:initView(param)  
end

local NodeConfig = {
    {cc.p(20,140), cc.p(-20,50), 1.0}, -- 大地图上点
    {cc.p(0,160), cc.p(-70,-40), 0.8} -- 缩略图点
}

local NodeConfigDBTW = {
    {cc.p(20,140), cc.p(-20,0), 1.0}, -- 大地图上点
    {cc.p(0,160), cc.p(-100,-40), 0.5} -- 缩略图点
}

function DragonCommandMapMarkNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    CCLoadSprite:call("loadDynamicResourceByName", "allianceMark_icons_face");
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face");
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    self.param = param
    -- param.posXOffset = 0
    self.cityIndex = param.cityIndex
    self.showType = self.param.showType
    self.carriageUuid = self.param.carriageUuid or ""
    self:setVisible(false)
    local curNodeConfig = NodeConfig
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        curNodeConfig = NodeConfigDBTW
    end
    local scaleNum = param.scaleNum or curNodeConfig[param.showType][3]
    self.markNode = Drequire("game.dragonBattle.S10.command.DragonBattleTeamChooseNode").new()
    local markPos = cc.p(curNodeConfig[param.showType][2].x+param.posXOffset, curNodeConfig[param.showType][2].y+param.posYOffset)
    self.markNode:setPosition(markPos)
    if param.showType == 2 then
        self.type = 6 -- 显示mark
        self.markNode:setBgVisible(true)
    else
        if CCCommonUtilsForLua:isFunOpenByKey("dc_complete_mark")
        or (GlobalData:call("shared"):getProperty("obing") 
            and CCCommonUtilsForLua:isFunOpenByKey("dc_ob_notedisplay")) then
            self.tipsNode = Drequire("game.dragonBattle.S10.command.DragonBattleCommandTipsNode").new()
            local tipsPos = cc.p(curNodeConfig[param.showType][1].x+param.posXOffset, curNodeConfig[param.showType][1].y+param.posYOffset)
            self.tipsNode:setPosition(tipsPos)
            -- self.tipsNode:setVisible(false)
            self:addChild(self.tipsNode)
        end
        self:addMarkAni()
    end
    self:setScale(scaleNum)
    self:addChild(self.markNode)
    
    self:setNodeData()
    -- self:setPosition(cc.p(param.posX, param.posY))
    if self.param.parent then
        self:setTag(self.cityIndex)
        self.param.parent:addChild(self)
    end
end

function DragonCommandMapMarkNode:addMarkAni()
    self.markNode:stopAllActions()
    local moveBy = cc.MoveBy:create(0.8, ccp(0, 15))
    local moveRBy = cc.MoveBy:create(0.8, ccp(0, -15))
    local forever = cc.RepeatForever:create(cc.Sequence:create(moveBy, moveRBy))
    self.markNode:runAction(forever)
end

function DragonCommandMapMarkNode:setNodeData()
    local data = self.dbs10Ctrl.buildMarkData[tostring(self.cityIndex)]
    -- dump(data, "markjyp:DragonCommandMapMarkNode:setNodeData")
    self:updateNode(data)
end

function DragonCommandMapMarkNode:updateNode(data)
    if not table.isNilOrEmpty(data) 
    and atoi(data.pointId) ~= -1 
    and atoi(data.pointId) == self.cityIndex and data.carriageUuid == self.carriageUuid then-- 只有当前车的标记才显示
        local allianceId = PlayerInfoController:getAllianceId()
        if data.allianceId == allianceId 
        and self.dbs10Ctrl:isCommandMarkShowByMarkId(atoi(data.mark)) then
            data.showType = self.showType
            data.type = self.type
            data.pic = self.dbs10Ctrl:getCommandMarkBgById(atoi(data.mark))
            self:setVisible(true)
            self.markNode:refreshCell(data, atoi(data.mark))
            if self.tipsNode then
                if data.note ~= "" then
                    self.tipsNode:setData(data)
                else
                    self.tipsNode:setVisible(false)
                end                
            end
        else
            self:setVisible(false)
        end
    end
end

function DragonCommandMapMarkNode:onEnter()
    gNotifierCenter:listen("MsgDragonBattleS10UpdateSingleMapMark", self.updateNode, self)
    gNotifierCenter:listen("MsgDragonBattleS10UpdateAllMapMark", self.setNodeData, self)
end

function DragonCommandMapMarkNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

return DragonCommandMapMarkNode