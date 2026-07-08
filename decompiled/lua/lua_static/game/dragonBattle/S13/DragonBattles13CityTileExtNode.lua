-- 巨龙s13城堡添加buff
local DragonBattles13CityTileExtNode = class("DragonBattles13CityTileExtNode", cc.Node)
local DragonBattleS13BuildBuffController = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController")

function DragonBattles13CityTileExtNode:create(param)
    local node = DragonBattles13CityTileExtNode.new()
    node:initView(param)  
end

function DragonBattles13CityTileExtNode:initView(param)
    self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    self.param = param
    self.cityType = tonumber(param.cityType)
    
    if not self:checkaddExt() then
        return false
    end

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    if self.param.parent then
        self.param.parent:removeAllChildren()
        self.param.parent:addChild(self)
    end
    self:updateView(nil, true)
end

function DragonBattles13CityTileExtNode:checkaddExt()
    local state = false
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if (serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL)
        and self.cityType == WorldCityType.CityTile then
        state = true
    end
    return state
end

function DragonBattles13CityTileExtNode:setEffectBuffs()
    local effectBuffTag = 105
    local param = {}
	param.uid = self.param.uid
    param.allianceId = self.param.allianceId
    param.cityIndex = self.param.index
    param.showType = 2
    if self.buffsNode then
        self.buffsNode:removeFromParent()
    end
    local buffsNode = Drequire("game.dragonBattle.S13.throne.DBTileBuffsNode"):create(param)
    buffsNode:setPosition(ccp(0, -70))
    self:addChild(buffsNode, effectBuffTag)
    self.buffsNode = buffsNode
end

function DragonBattles13CityTileExtNode:updateView(dict, isForceUpdate)
    if not self:checkaddExt() then
        return
    end
    local tbl = dictToLuaTable(dict)
    local uid = tbl and (tbl.uid or tbl.targetId) or ""
    local targetType = atoi(tbl.targetType) or 0
    if isForceUpdate or (uid == self.param.uid) 
        or (targetType == DragonBattleS13BuildBuffController.TargetType.SelfCampAllPlayer or targetType == DragonBattleS13BuildBuffController.TargetType.EnemyCampAllPlayer) then
        self:setEffectBuffs()
    end
end

function DragonBattles13CityTileExtNode:onEnter()
    registerScriptObserver(self, self.updateView, "msg_EffectBuff_update")
    registerScriptObserver(self, self.updateView, "msg_DBBuff_effectEndTime_Small")
end

function DragonBattles13CityTileExtNode:onExit()
    unregisterScriptObserver(self, "msg_EffectBuff_update")
    unregisterScriptObserver(self, "msg_DBBuff_effectEndTime_Small")
end

return DragonBattles13CityTileExtNode