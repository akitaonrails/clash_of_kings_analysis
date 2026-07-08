---- 异界丧尸
local OLegendZombiesController = class("OLegendZombiesController")
local _OLegendZombiesInstance = nil

OLegendZombiesController.ZombiesStatus = {
    NonDefensive = 0,
    Defensive = 1
}

function OLegendZombiesController.getInstance()
    if not _OLegendZombiesInstance then
        _OLegendZombiesInstance = OLegendZombiesController.new()
        _OLegendZombiesInstance:init()
    end

    return _OLegendZombiesInstance
end

function OLegendZombiesController:ctor()
end

function OLegendZombiesController:init()
    self.zombiesModle = require("game.OutlandLegend.playAble.Zombies.OLegendZombiesModule"):create()
    self.hp = 0
    self.hpMax = 0
    self.status = 0
end

function OLegendZombiesController:isDefensive()
    return self.status == self.ZombiesStatus.Defensive
end
function OLegendZombiesController:getZombiesModle()
    return self.zombiesModle
end

function OLegendZombiesController:getCanActionConditions()
    if self:isDefensive() and self.hp <= 0 then
        return false
    end
    return true
end

function OLegendZombiesController:outlandZombies(key, dirt)
    if key == "push.outland.zombies" then
        self:updateZombiesData(dirt)
    -- gNotifierCenter:trigger("outlandmini.zombies.update", "push.outland.zombies")
    end
end

function OLegendZombiesController:updateZombiesData(tbl)
    self.hp = tonumber(tbl.hp)
    self.hpMax = tonumber(tbl.hpMax)
    self.status = tonumber(tbl.status)
end
--同步信息
function OLegendZombiesController:synchronizeInformation(tbl, pointId)
    self.currLevelId = pointId
    self:updateZombiesData(tbl)
end

function OLegendZombiesController:getMainView(parmas)
    return Drequire("game.OutlandLegend.playAble.Zombies.OLegendZombiesView"):create(parmas)
end

function OLegendZombiesController:exitMethod(parmas)
end

function OLegendZombiesController:requestZombiesClose()
    local params = {}
    utils.requestServer(
        "outlandmini.zombies.close",
        params,
        nil,
        function(tbl)
            self:updateZombiesData(tbl)
            gNotifierCenter:trigger("outlandmini.zombies.update", "zombies.close")
        end
    )
end

function OLegendZombiesController:requestZombiesOpen()
    local params = {}
    utils.requestServer(
        "outlandmini.zombies.open",
        params,
        nil,
        function(tbl)
            self:updateZombiesData(tbl)
            gNotifierCenter:trigger("outlandmini.zombies.update", "zombies.open")
        end
    )
end

function OLegendZombiesController:requestZombiesRepairGate(useNum)
    local params = {
        {"itemNum", CCInteger:create(useNum)}
    }
    utils.requestServer(
        "outlandmini.zombies.repair.gate",
        params,
        nil,
        function(tbl)
            self:updateZombiesData(tbl)
            gNotifierCenter:trigger("outlandmini.zombies.update", "zombies.repair.gate")
        end
    )
end

return OLegendZombiesController
