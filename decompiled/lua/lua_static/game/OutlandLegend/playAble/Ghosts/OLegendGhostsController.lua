---- 异界传奇
local OLegendGhostsController = class("OLegendGhostsController")
local _OLegendGhostsInstance = nil

OLegendGhostsController.DayType = {
    Day = 1,
    Night = 0,
}

OLegendGhostsController.BuildType = {

    Wall = 1, --城墙
    Tower = 2,--塔
    Crossbow = 3,--弩
    Drum = 4,--鼓
}
function OLegendGhostsController.getInstance()
    if not _OLegendGhostsInstance then
        _OLegendGhostsInstance = OLegendGhostsController.new()
        _OLegendGhostsInstance:init()
    end

    return _OLegendGhostsInstance
end

function OLegendGhostsController:ctor() 

end

--控制行动的额外条件 城墙HP
function OLegendGhostsController:getCanActionConditions() 
    if self.wallDef <= 0 and self:isNight() then
        return false
    else
        return true
    end
end

--是否为白天
function OLegendGhostsController:isDay()
    return self.isDayTime == self.DayType.Day
end 

--是否为黑夜
function OLegendGhostsController:isNight()
    return self.isDayTime == self.DayType.Night
end 

function OLegendGhostsController:init() 
    self.isDayTime  = 1
    self.buildData = {}
    self.phase = 0
    self.wallDef = 0
    self.ghostsModle = require('game.OutlandLegend.playAble.Ghosts.OLegendGhostsModule'):create()
end 

--黑夜
function OLegendGhostsController:requestChangeGameState(type) 
    local params = {
        {'isOpen', CCInteger:create(atoi(type))},
    }
    utils.requestServer("outlandmini.ghost.open.close", params, nil, function ( tbl )
        local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
        self.isDayTime = tonumber(tbl.isDayTime) 
        gNotifierCenter:trigger("outland_mini_ghost_open_close",true)
	end )
end

function OLegendGhostsController:getGhostsModle()
    return self.ghostsModle
end 


function OLegendGhostsController:pushOutlandGhost(dirt)
    
    local isChange = false 
    if dirt.isDayTime and dirt.isDayTime ~= "" then 

        isChange =  self.isDayTime ==  tonumber(dirt.isDayTime)
        self.isDayTime =  tonumber(dirt.isDayTime)
        
    end 
    
    if dirt.ghostPhase and dirt.ghostPhase ~= "" then 
        self.phase =  tonumber(dirt.ghostPhase)
    end 

    if dirt.durability and dirt.durability ~= "" then 
        self.wallDef =  tonumber(dirt.durability)
    end 
    
    gNotifierCenter:trigger("push.outland.ghost",isChange)
end 
--同步信息
function OLegendGhostsController:synchronizeInformation(tbl,pointId) 
    
    self.isDayTime = tonumber(tbl.isDayTime or 1)
    self.phase = tonumber(tbl.phase or 0)
    local buildMap = self.ghostsModle:getOLegendGhostsBuildMap()
    self.wallDef = tonumber(tbl.durability or 0) 
    self.buildData = {}
    for index, value in ipairs(tbl.buildings) do
        local data =  {}
        data.baseData = buildMap[value.configId]
        data.durability = tonumber(value.durability or 0 )
        self.buildData[data.baseData.type] = data 
    end

end



function OLegendGhostsController:requestRepairWall(configId) 
    local params = {
        {'configId', CCString:create(configId)},
    }
    utils.requestServer("outlandmini.ghost.repairWall", params, nil, function ( tbl )
        self.wallDef =  tonumber(tbl.durability)
        self.buildData[tostring(self.BuildType.Wall)].durability =  tonumber(tbl.attribute)
        gNotifierCenter:trigger("outland_mini_ghost_repairWall")
        
	end )
end


function OLegendGhostsController:requestUpgradeBuilding(configId) 
    local params = {
        {'configId', CCString:create(configId)},
    }
    utils.requestServer("outlandmini.ghost.upgradeBuilding", params, nil, function ( tbl )
        local buildMap = self.ghostsModle:getOLegendGhostsBuildMap()
        
        local data =   buildMap[tbl.configId]
        self.buildData[data.type].baseData = data 
        if tonumber(data.type)  ==  self.BuildType.Wall then 
            self.wallDef = tonumber(data.attribute) 
            self.buildData[data.type].durability =  tonumber(data.attribute) 
        end 
        gNotifierCenter:trigger("outland_mini_ghost_upgradeBuilding",true)
	end )
end

function OLegendGhostsController:exitMethod(parmas)
end 

function OLegendGhostsController:getMainView(parmas)

    return Drequire("game.OutlandLegend.playAble.Ghosts.OLegendGhostsView"):create(parmas)
end 
return OLegendGhostsController
