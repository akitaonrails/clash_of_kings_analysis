---- 异界梦境
local OLegendElfDreamController = class("OLegendElfDreamController")
local _OLegendElfDreamInstance = nil
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()

function OLegendElfDreamController.getInstance()
    if not _OLegendElfDreamInstance then
        _OLegendElfDreamInstance = OLegendElfDreamController.new()
        _OLegendElfDreamInstance:init()
    end

    return _OLegendElfDreamInstance
end

function OLegendElfDreamController:init() 
    self.dreamModle = require('game.OutlandLegend.playAble.ElfDream.OLegendElfDreamModule'):create()
    self.dreamEnergy = 0
    self.dreamMaxEnergy = 0
    self.isKillBoss = false

end 

function OLegendElfDreamController:getDreamModle()
    return self.dreamModle
end 

function OLegendElfDreamController:getCanActionConditions() 
    local status = true
    if self.dreamEnergy <= 0 or self.isKillBoss then
        status = false
    end
    return status
end

function OLegendElfDreamController:updateElfDreamData(dirt)
    self.dreamEnergy = tonumber(dirt.dreamEnergy)
    self.dreamMaxEnergy = tonumber(dirt.dreamMaxEnergy)
    self:handleMonsterData(dirt.killMonster)
end

function OLegendElfDreamController:handleMonsterData(monsterData)
    self.leftMonsterInfo = {}
    self.rightMonsterInfo = {}
    for key, value in pairs(monsterData) do
        if tonumber(value.displayGroup) == 1 then
            self.leftMonsterInfo[#self.leftMonsterInfo + 1] = value
        else
            self.rightMonsterInfo[#self.rightMonsterInfo + 1] = value
        end
    end
    table.sort(self.leftMonsterInfo, function(a,b) 
        return a.displaySort < b.displaySort
    end)
    table.sort(self.rightMonsterInfo, function(a,b) 
        return a.displaySort < b.displaySort
    end)
    local leftBoss,rightBoss = self.leftMonsterInfo[#self.leftMonsterInfo],self.rightMonsterInfo[#self.rightMonsterInfo]
    if tonumber(leftBoss.killNum) >= tonumber(leftBoss.targetNum) or tonumber(rightBoss.killNum) >= tonumber(rightBoss.targetNum) then
        self.isKillBoss = true
    else
        self.isKillBoss = false
    end
end

function OLegendElfDreamController:pushOutlandElfDream(key,dirt)
    if tonumber(dirt.gameType) == OL_PlayAbleController.PlayAbleType.ELF_DREAM then
        self:updateElfDreamData(dirt)
    end
end

--同步信息
function OLegendElfDreamController:synchronizeInformation(tbl,pointId) 
    
    self.currLevelId = pointId

end


function OLegendElfDreamController:getMainView(parmas)

    return Drequire("game.OutlandLegend.playAble.ElfDream.OLegendElfDreamView"):create(parmas)
end 

return OLegendElfDreamController
