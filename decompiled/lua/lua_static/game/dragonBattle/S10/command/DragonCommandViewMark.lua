-- 巨龙S10 主界面上的标记
local DragonCommandViewMark = class("DragonCommandViewMark", cc.Node)

function DragonCommandViewMark:create(param)
    local node = DragonCommandViewMark.new(param)
end

function DragonCommandViewMark:ctor(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face");
    CCLoadSprite:call("loadDynamicResourceByName", "allianceMark_icons_face");
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    self.buildMarkData = self.dbs10Ctrl.buildMarkData
    self.param = param
    self.marksTbl = {}
    self:addAllMarks()
    
    if self.param.parent then
        self.param.parent:addChild(self)
    end
end

function DragonCommandViewMark:addAllMarks()
    self:removeAllChildren()
    local allianceId = PlayerInfoController:getAllianceId()
    for k, v in pairs(self.buildMarkData or {}) do
        if v.allianceId == allianceId 
        and self.dbs10Ctrl:isCommandMarkShowByMarkId(atoi(v.mark)) 
        and atoi(v.pointId) ~= -1 then
            local markNode = Drequire("game.dragonBattle.S10.command.DragonBattleCommandMarkNode"):create()
            markNode:refreshCell(v)
            self:addChild(markNode)
            self.marksTbl[v.pointId] = markNode
        end
    end
end

function DragonCommandViewMark:updateOneMark(tbl)
    local allianceId = PlayerInfoController:getAllianceId()
    if tbl.allianceId == allianceId then
        if self.dbs10Ctrl:isCommandMarkShowByMarkId(atoi(tbl.mark)) then
            local markNode = nil
            if self.marksTbl[tbl.pointId] then
                markNode = self.marksTbl[tbl.pointId]
            else
                markNode = Drequire("game.dragonBattle.S10.command.DragonBattleCommandMarkNode"):create()
                self:addChild(markNode)
            end
            markNode:refreshCell(tbl)
            self.marksTbl[tbl.pointId] = markNode
        else
            if self.marksTbl[tbl.pointId] then
                local cell = self.marksTbl[tbl.pointId]
                cell:removeFromParent()
                self.marksTbl[tbl.pointId] = nil
            end
        end
    end
end

function DragonCommandViewMark:onEnter()
    gNotifierCenter:listen("MsgDragonBattleS10UpdateSingleMapMark", self.updateOneMark, self)
    gNotifierCenter:listen("MsgDragonBattleS10UpdateAllMapMark", self.addAllMarks, self)
end

function DragonCommandViewMark:onExit()
    gNotifierCenter:ignoreScope(self)
end

return DragonCommandViewMark