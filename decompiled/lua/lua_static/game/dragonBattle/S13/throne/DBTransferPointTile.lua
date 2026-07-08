-- 巨龙建筑-传送点36
local DBTransferPointTile = class("DBTransferPointTile", function (  )
    return cc.Layer:create()
end)
DragonBattleS13Controller = require("game.dragonBattle.S13.DragonBattleS13Controller")

function DBTransferPointTile:ctor(cityIndex, cityType)
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.cityIndex = cityIndex
    self:initTile(cityIndex, cityType)
end

function DBTransferPointTile:initTile(cityIndex, cityType)
	CCLoadSprite:call("loadDynamicResourceByName", "dragon_building")
	CCLoadSprite:call("loadDynamicResourceByName", "dragon_transpoint")

    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		return nil 
	end

    local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		return nil
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		return nil
	end
	
	local ret = {}
	local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
		return nil
	end

	local node = cc.Node:create()
	local pic = "dragon_b"..tostring(cityType)..".png"
	-- 坐标偏移
	local posyEx = pos.x
	local posyEy = pos.y+_tile_height
	local s      = 1
    local spr    = CCLoadSprite:call("createSprite", pic)
	spr:setScale(       s                    )
    spr:setAnchorPoint( cc.p(0.5 , 0.5)      )
	spr:setPosition(    cc.p(0, _tile_height) )
	spr:setVisible(false)
	node:addChild(      spr                  )
	local sprBlank    = CCLoadSprite:call("createSprite", "blankFrame.png")
	sprBlank:setContentSize(spr:getContentSize())
	node:addChild(      sprBlank                  )
	addCommandMarkNew(sprBlank, cityIndex)

	WorldMapView:call("updateTransferPoint",cityIndex)
	-- 添加动画
	local atlasfile    = "dragon_transpoint.atlas"
    local jsonfile     = "dragon_transpoint.json"
    local buildingAnim = utils.createSpineAnimation(atlasfile, jsonfile)
    if buildingAnim then
		buildingAnim:setScale(1)
		buildingAnim:setPosition(cc.p(0, -25))
        buildingAnim:setAnimation( 0, "animation", true )
		node:addChild(             buildingAnim         )
	end

	-- 名称背景
    local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
    nameBg:setPosition(cc.p(0, -40))
    node:addChild(nameBg)

	local dbs13ctrl = DragonBattleS13Controller:getInstance()
	-- 名称
	local data = dbs13ctrl:getDBFBuildDataByIndex(cityIndex)
	if GlobalData:call("shared"):getProperty("obing") then
		data = require("game.dragonBattle.DragonBattleOBController").getInstance():getBuildDataByPointId(cityIndex)
	end
	local state = data.state
	local name,buildStateName = dbs13ctrl:getConfigModel():getDBBuildNameAndState(atoi(cityType),state)
    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    nameLabel:setString(name..buildStateName)
    nameLabel:setColor(     cc.c3b(255,255,255)  )
    nameLabel:setPosition(cc.p(0, -45))
    node:addChild(          nameLabel            )

	WorldController:call("getInstance"):call("addZhengyingForLua", cityInfo)
	addDBS13BuildExtNode(node, cityInfo, cityIndex, cityType, dataMap.hasNpc)

	self:addChild(node)
end

function DBTransferPointTile:onEnter() 
end

function DBTransferPointTile:onExit()
end

function createTransferPointTile(cityIndex, cityType)
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if nil == cityInfo then
		return nil 
	end
	local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		return nil
	end
	local pos = cityInfo:call("GetPositionInMap")

	local ret = CCArray:create()
    local under = DBTransferPointTile.new(cityIndex, cityType)
    under:setTag(cityIndex)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    batchNode:addChild(under, cityIndex)

	return ret
end

function addDBS13BuildExtNode(parentNode, cityInfo, cityIndex, cityType, hasNpc) 
	local node = cc.Node:create()
	local param = {
        parent = node,
        index = cityIndex,
        cityType = cityType,
		hasNpc = hasNpc,
    }
	Drequire("game.dragonBattle.S13.DragonBattles13BuildExtNode"):create(param)
	parentNode:addChild(node)
end

function addCommandMarkNew(spr, cityIndex) 
    local pos = ccp(0,0)
	local posXOffset = spr:getContentSize().width * 0.5;
	local posYOffset = spr:getContentSize().height;
    local param = {
		parent = spr,
		posX = pos.x,
		posY = pos.y,
		cityIndex = cityIndex,
		posXOffset = posXOffset,
		posYOffset = posYOffset,
		showType = 1,
	}
	Drequire("game.dragonBattle.S10.command.DragonCommandMapMarkNode"):create(param)
end

return DBTransferPointTile