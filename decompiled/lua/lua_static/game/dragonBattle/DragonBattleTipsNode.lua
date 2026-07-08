local DragonBattleTipsNode = class("DragonBattleTipsNode", cc.Node)

function DragonBattleTipsNode:create(params)
    local node = DragonBattleTipsNode.new()
    utils.getExtendClass( "Template_ui" ):create(node,"DragonBattleTipsNode.ccbi",0,nil,true,{"onControlButton12"})
    if node:initNode(params) then
        return node
    end
end

function DragonBattleTipsNode:initNode(params)
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ui")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    self.ctrl = require("game.dragonBattle.DragonBattleTipsController").getInstance()
    self.maxShowCount = self.ctrl:getTipMaxShowCount()
    self.maxShowTime = self.ctrl:getTipShowTime()

    self.params = params
    self.idx = 1--test
    self:updateTipsList()
    return true
end

function DragonBattleTipsNode:updateTipsList()
    self.ui.m_stageTipsNode:removeAllChildren()
    local listData = self.ctrl:getTipsData(true, true)
    for index, value in ipairs(listData) do
        if index > self.maxShowCount then
            break
        end
        local cell = Drequire("game.dragonBattle.DragonBattleStageTipsCell"):create()
        cell:setData(value,index)
        cell:setCallBack(value.stageCallback)
        cell:setPosition(cc.p(0,-index* 120))
        self.ui.m_stageTipsNode:addChild(cell)
    end
end

function DragonBattleTipsNode:onControlButton12()--test
    local key = "Phase_"..self.idx
    local arr = {"Phase_1","Phase_2","Phase_3","Phase_4","Building","Skill"}
    self:addDBTip({stageKey = arr[self.idx]})
    self.idx = self.idx + 1
    if self.idx > #arr then
        self.idx = 1
    end
end

function DragonBattleTipsNode:addDBTip(tbl)
    local listData = self.ctrl:getTipsData()
    local cfg = self.ctrl:getTipsCfgByKey(tbl.stageKey)
    if cfg then
        tbl.addTime = getWorldTime()
        tbl.orderIndex = cfg.index
        tbl.idx = #listData +1,
        self.ctrl:addOneTip(tbl)
    end
end

function DragonBattleTipsNode:onLeaveServer()
    self:setVisible(false)
end

function DragonBattleTipsNode:onEnter()
    gNotifierCenter:listen("msg_addDBTip", self.addDBTip, self)
    registerScriptObserver(self, self.updateTipsList, 'msg_updateDBTips')
    registerScriptObserver(self, self.updateTipsList, 'msg_updateDBTips_EndTime')
    registerScriptObserver(self, self.onLeaveServer, 'leave_ckf_server')
end

function DragonBattleTipsNode:onExit()
    unregisterScriptObserver(self, "msg_updateDBTips")
    unregisterScriptObserver(self, "msg_updateDBTips_EndTime")
    unregisterScriptObserver(self, "leave_ckf_server")
    gNotifierCenter:ignoreScope(self)
end

return DragonBattleTipsNode