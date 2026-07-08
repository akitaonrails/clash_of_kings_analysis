-- 巨龙S10 雇佣node
local DragonBattleEmployNode = class("DragonBattleEmployNode", cc.Layer)

function DragonBattleEmployNode:create(param)
    local node = DragonBattleEmployNode.new()
    Drequire("game.dragonBattle.S10.employ.DragonBattleEmployNode_ui"):create(node, 0)
    node:initNode(param)
    return node
end

function DragonBattleEmployNode:initNode(param)
    local parent = param.parent
    parent:addChild(self)
    self:setAnchorPoint(ccp(0, 0))
    self:createEmptyCell()
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    self.dbs10Ctrl:reqEmployeeData()
end

function DragonBattleEmployNode:createEmptyCell()
    self.cells = {}
    local cellHeight = 210
    for k=1, 3 do 
        local data = {
            status = 0,
            pos = k
        }
        local cell = Drequire("game.dragonBattle.S10.employ.DragonBattleEmployCell"):create(data)
        cell:setPosition(ccp(cellHeight/2 + (k-1)*cellHeight, 90))
        cell:setVisible(false)
        self:addChild(cell)
        self.cells[k] = cell
    end
end

function DragonBattleEmployNode:updateCellView(tbl)
    for k=1, self.dbs10Ctrl.employeeNum do 
        self.cells[k]:setVisible(true)
    end
    if not table.isNilOrEmpty(tbl.posArray) then
        for k, v in ipairs(tbl.posArray) do
            local pos = atoi(v.pos)
            if self.cells[pos] then
                self.cells[pos]:setData(v)
            end
        end
    end
end

function DragonBattleEmployNode:updateOneCell(tbl)
    local pos = atoi(tbl.pos)
    if self.cells[pos] then
        self.cells[pos]:setData(tbl)
    end
end

function DragonBattleEmployNode:onEnter()
    gNotifierCenter:listen("MsgDragonBattleS10EmployeeData", self.updateCellView, self)
    gNotifierCenter:listen("MsgDragonBattleS10UpdataEmployee", self.updateOneCell, self)
end

function DragonBattleEmployNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

return DragonBattleEmployNode