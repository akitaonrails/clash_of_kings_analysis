local DragonBattleNewObRallyNode = class("DragonBattleNewObRallyNode", cc.Node)

function DragonBattleNewObRallyNode:create(allianceId, callback)
    local node = DragonBattleNewObRallyNode.new(allianceId, callback)
    Drequire("game.dragonBattle.DragonBattleOBRallyNode_ui"):create(node, 0)
    node:initNode()
    return node
end

function DragonBattleNewObRallyNode:ctor(allianceId, callback)
    self.allianceId = allianceId
    self.callback = callback
    self.ctl = require("game.dragonBattle.newOb.DragonBattleOBController").getInstance()
    self.redAID = GlobalData:call("shared"):getProperty("obAId2") 
end

function DragonBattleNewObRallyNode:initNode()
    local campName = self.ctl:getCampName(self.allianceId)
    self.ui.m_mainTitle:setString(campName)

    if self.redAID == self.allianceId then
        self.ui.m_campLayer:setColor(cc.c3b(87, 16, 0))
    else
        self.ui.m_campLayer:setColor(cc.c3b(0, 63, 87))
    end
    
    self:updateNode()
end

function DragonBattleNewObRallyNode:updateNode()
    self.marchData = self.ctl:getRallyReadyData(self.allianceId)
    dump(self.marchData, "DragonBattleNewObRallyNode")
    self.ui:setTableViewDataSource("m_listTableView", self.marchData)
end

function DragonBattleNewObRallyNode:onEnter()
    self:onEnterFrame()
    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
    registerScriptObserver(self, self.updateNode, "DRAGON_OB_REFRESH")
    registerScriptObserver(self, self.updateNode, "DRAGON_OB_REFRESH_MARCH")
end

function DragonBattleNewObRallyNode:onExit()
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_MARCH")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function DragonBattleNewObRallyNode:onEnterFrame()
    local nowSec = GlobalData:call("getTimeStamp")
    local nowMills = nowSec * 1000
    for _, march in ipairs(self.marchData) do
        if nowMills > atoi(march.marchStartTime) then
            self:updateNode()
            break
        end
    end
end

function DragonBattleNewObRallyNode:tableCellTouched(tab, cell)
    if cell then
        local teamId = cell:getTeamId()
        if teamId and teamId ~= "" then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("AllianceWarDetailView"), "name")
            dict:setObject(CCString:create("0"), "specialMass")
            dict:setObject(CCString:create(tostring(teamId)), "teamUuid")
            LuaController:call("openPopViewInLua", dict) 
        end
    end
end

function DragonBattleNewObRallyNode:onClickClose()
    if self.callback then self.callback() end
end

return DragonBattleNewObRallyNode