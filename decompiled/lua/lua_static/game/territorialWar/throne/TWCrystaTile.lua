--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            水晶矿                                            *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

function createTWCrystaTile(cityIndex)
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face2")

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

	local config = TerritorialWarController.getInstance():getBuildingConfig(dataMap.buildingId)
	if config == nil then
		return nil
	end

	-- 倒计时
	if TerritorialWarController.getInstance().crystaTimeBar == nil or tolua.isnull( TerritorialWarController.getInstance().crystaTimeBar ) then 
		local timeNode = Drequire("game.territorialWar.throne.TWCrystaTileTimeBar"):create()
		timeNode:initView()
		timeNode:setInfo(        cityIndex                           )
		timeNode:setLocalZOrder( cityIndex                           )
		timeNode:setPosition(    cc.p(x, y + 640)                    )
		batchNode:addChild(      timeNode                            )
		TerritorialWarController.getInstance().crystaTimeBar = timeNode
	end
	TerritorialWarController.getInstance().crystaTimeBar:initTime( tonumber(dataMap.carriageStartTime) )
	
	local node = cc.Node:create()

	-- 坐标偏移
	local posyEx = tonumber(config.offsetX)
	local posyEy = tonumber(config.offsetY)
	local s      = tonumber(config.scaleX)

	-- 添加动画
	local atlasfile    = "sk_shuijingjidi.atlas"
    local jsonfile     = "shuijingjidi.json"
    local buildingAnim = utils.createSpineAnimation(atlasfile, jsonfile)
    if buildingAnim then
		buildingAnim:setScale(     s                    )
		buildingAnim:setPosition(  cc.p(posyEx, posyEy) )
        buildingAnim:setAnimation( 0, "animation", true )
		node:addChild(             buildingAnim         )
	end

	-- 名称背景
    local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
    nameBg:setPositionY(20)
    node:addChild(nameBg)

	-- 名称
    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    nameLabel:setString(    getLang(config.name) ) --52525298=水晶基地
    nameLabel:setColor(     cc.c3b(255,255,255)  )
    nameLabel:setPositionY( 20                   )
    node:addChild(          nameLabel            )

    node:setLocalZOrder(cityIndex)
	node:setPosition(cc.p(x, y))
	node:setTag(cityIndex)
	batchNode:addChild(node)

    ret[#ret + 1] = node
	local arr     = luaTableToArray(ret)
    return arr
end