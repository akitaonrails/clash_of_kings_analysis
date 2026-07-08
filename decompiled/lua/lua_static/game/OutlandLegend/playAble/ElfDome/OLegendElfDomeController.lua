---- 异界丧尸
local OLegendElfDomeController = class("OLegendElfDomeController")
local _OLegendElfDomeInstance = nil

OLegendElfDomeController.DomeStage = {
    Default = 0, --默认阶段
    LittleMonster = 1,
    -- 小怪阶段
    Boss = 2,
    --boss阶段
    Default1 = 3,
    --杀死boss后默认阶段
    LittleMonster2 = 4,
    --杀死boss后小怪阶段
    Boss2 = 5
    -- 杀死 boss 后 boss阶段
}
function OLegendElfDomeController.getInstance()
    if not _OLegendElfDomeInstance then
        _OLegendElfDomeInstance = OLegendElfDomeController.new()
        _OLegendElfDomeInstance:init()
    end

    return _OLegendElfDomeInstance
end

function OLegendElfDomeController:ctor()
end

function OLegendElfDomeController:init()
    self.elfDomeModle = require("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeModule"):create()

    self.phase = 0
    self.alertValue = 0
    self.newBuffIds = {} -- 首次获得的buff
    self.canRetreat = false
    self.alertEffect = {}
    self.monsters = {}
end

function OLegendElfDomeController:getElfDomeModle()
    return self.elfDomeModle
end

function OLegendElfDomeController:getCanActionConditions()
    return not self.canRetreat
end

function OLegendElfDomeController:updateElfDomeData(tbl)
    self.phase = tonumber(tbl.phase)
    -- self.canRetreat = (tbl.canRetreat == "0") and false or true
    if tbl.canRetreat == "1" then
        self.canRetreat = true
    else
        self.canRetreat = false
    end

    if tbl.alertValue then
        self.alertValue = tonumber(tbl.alertValue) or 0
    end

    if tbl.alertEffect then
        self.alertEffect = tbl.alertEffect
    end

    if tbl.killMonster then
        self.monsters = tbl.killMonster
    end

end
--同步信息
function OLegendElfDomeController:synchronizeInformation(tbl, pointId)
    self.currLevelId = pointId
    self:updateElfDomeData(tbl)
end

function OLegendElfDomeController:getMainView(parmas)
    -- Default = 0, --默认阶段
    -- LittleMonster = 1,-- 小怪阶段
    -- Boss = 2,--boss阶段
    -- Default1 = 3,--杀死boss后默认阶段
    -- LittleMonster2 = 4,--杀死boss后小怪阶段
    -- Boss2 = 5,-- 杀死 boss 后 boss阶段
    if self.phase == self.DomeStage.Default or self.phase == self.DomeStage.Default1 then
        return Drequire("game.OutlandLegend.playAble.ElfDome.OLegendElfDomePostView"):create(parmas)
    elseif
        self.phase == self.DomeStage.LittleMonster or self.phase == self.DomeStage.Boss or
            self.phase == self.DomeStage.LittleMonster2
     then
        return Drequire("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeFirstView"):create(parmas)
    elseif self.phase == self.DomeStage.Boss2 then
        return Drequire("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeSecondView"):create(parmas)
    end
end

function OLegendElfDomeController:exitMethod(parmas)
end

-- -1为退出
function OLegendElfDomeController:requestChangePhase(phase)
    local params = {
        {"phase", CCInteger:create(phase)}
    }
    utils.requestServer(
        "outlandmini.elfTower.changePhase",
        params,
        nil,
        function(tbl)
            self:updateElfDomeData(tbl.elfDomeInfo)
            gNotifierCenter:trigger("outlandLegend_playAble_change_stage", tbl.elfDomeInfo)
        end
    )
end

--更新怪物信息 及阶段

function OLegendElfDomeController:pushOutlandElfDome(key, dirt)
    if key == "push.outland.elfTower" then
        local isChage = not (self.phase == tonumber(dirt.elfDomeInfo.phase))
        self:updateElfDomeData(dirt.elfDomeInfo)
        if dirt.newBuffIds then
            self.newBuffIds = dirt.newBuffIds
        end
        if isChage then
            gNotifierCenter:trigger("outlandLegend_playAble_change_stage", dirt.elfDomeInfo)
        else
            gNotifierCenter:trigger("push.outland.elfTower")
        end
    end
end

return OLegendElfDomeController
