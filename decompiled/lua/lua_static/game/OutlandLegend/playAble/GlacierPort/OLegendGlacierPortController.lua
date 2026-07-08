-- 冰河口岸
local OLegendGlacierPortController = class("OLegendGlacierPortController")
local _OLegendGlacierPortInstance = nil
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()

function OLegendGlacierPortController.getInstance()
    if not _OLegendGlacierPortInstance then
        _OLegendGlacierPortInstance = OLegendGlacierPortController.new()
        _OLegendGlacierPortInstance:init()
    end

    return _OLegendGlacierPortInstance
end

function OLegendGlacierPortController:ctor() 

end

function OLegendGlacierPortController:getCanActionConditions() 
    return true
end

function OLegendGlacierPortController:init() 
    self.glacierPortModule = require('game.OutlandLegend.playAble.GlacierPort.OLegendGlacierPortModule'):create()
    self.glacierPortTabStatus = false
end 


function OLegendGlacierPortController:getGlacierPortModule()
    return self.glacierPortModule
end 

function OLegendGlacierPortController:setGlacierPortTabStatus(status)
    self.glacierPortTabStatus = status
end 

function OLegendGlacierPortController:getGlacierPortTabStatus()
    return self.glacierPortTabStatus
end

function OLegendGlacierPortController:pushOutlandGlacierPort(key,dirt)
    if tonumber(dirt.gameType) == OL_PlayAbleController.PlayAbleType.GLACIER_PORT then
        self:updateGlacierPortData(dirt)
    end
end

function OLegendGlacierPortController:updateGlacierPortData(dirt)
    self.monsterGroupId = dirt.monsterGroupId
    self.actionCount = tonumber(dirt.actionCount)
    self.buildProgress = tonumber(dirt.buildProgress) or 0
end

--同步信息
function OLegendGlacierPortController:synchronizeInformation(tbl,pointId) 
    self.currLevelId = pointId
end

function OLegendGlacierPortController:requestBuildShip() 
    local params = {
    }
    utils.requestServer("outlandmini.build.icePort.ship", params, nil, function ( tbl )
        self.buildProgress = tonumber(tbl.buildProgress) or 0
        gNotifierCenter:trigger("outland_GlacierPort_buildShip")
        
	end )
end

function OLegendGlacierPortController:requestBattleMonster() 
    local params = {
    }
    utils.requestServer("outlandmini.skip.monster.group", params, nil, function ( tbl )
        self.monsterGroupId = tbl.monsterGroupId
        self.actionCount = tonumber(tbl.actionCount)
        gNotifierCenter:trigger("outland_GlacierPort_battleMonster",true)
	end )
end

function OLegendGlacierPortController:requestSailing(type) 
    local params = {
        {'miniGameType', CCInteger:create(atoi(type))},
    }
    utils.requestServer("outlandmini.trigger.miniGame.task", params, nil, function ( tbl )
        gNotifierCenter:trigger("outland_GlacierPort_Sailing")
	end )
end

function OLegendGlacierPortController:exitMethod(parmas)
end 

function OLegendGlacierPortController:getMainView(parmas)

    return Drequire("game.OutlandLegend.playAble.GlacierPort.OLegendGlacierPortView"):create(parmas)
end 
return OLegendGlacierPortController
