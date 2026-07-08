--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            沙漠之手                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

function createDBTWDesertHandTile(cityIndex)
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

	local config = DBTerritorialWarController.getInstance():getBuildingConfig(dataMap.buildingId)
	if config == nil then
		return nil
	end

    -- 添加图片
	local node = cc.Node:create()
	local pic  = config.skinName..".png"

	-- 坐标偏移
	local posyEx = tonumber(config.offsetX)
	local posyEy = tonumber(config.offsetY)
	local s      = tonumber(config.scaleX)
    local spr    = CCLoadSprite:call("createSprite", pic)
	spr:setScale(       s                    )
    spr:setAnchorPoint( cc.p(0.5 , 0.5)      )
	spr:setPosition(    cc.p(posyEx, posyEy) )
	node:addChild(      spr                  )
	addCommandMarkNew(spr, cityIndex)

	-- 箭头动画 坐标偏移
	local indEx = tonumber( config.indoffsetX )
	local indEy = tonumber( config.indoffsetY )
	local inds  = tonumber( config.indscaleX  )
	if config.indoffsetX ~= nil then 
		local indEx = tonumber( config.indoffsetX )
		local indEy = tonumber( config.indoffsetY )
		local inds  = tonumber( config.indscaleX  )
	end

	-- 箭头动画
	local atlasfile    = "sk_shamozhishou.atlas"
    local jsonfile     = "shamozhishou.json"
    local buildingAnim = utils.createSpineAnimation(atlasfile, jsonfile)
    if buildingAnim then
		buildingAnim:setScale(    inds               )
		buildingAnim:setPosition( cc.p(indEx, indEy) )
		node:addChild(            buildingAnim       )

		--根据不同类型方向和当前方向值，播放不同动画
		if config.dirType == "1" then 
			if dataMap.direction == "1" then 
				buildingAnim:setAnimation(0, "ani_1_b", true)
			else
				buildingAnim:setAnimation(0, "ani_1_a", true)
			end
		else
			if dataMap.direction == "1" then 
				buildingAnim:setAnimation(0, "ani_2_a", true)
			else
				buildingAnim:setAnimation(0, "ani_2_b", true)
			end
		end
	end

	-- 名称背景
    local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
    nameBg:setPositionY(20)
    node:addChild(nameBg)

	-- 名称
    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    nameLabel:setString(    getLang(config.name) )
    nameLabel:setColor(     cc.c3b(255,255,255)  )
    nameLabel:setPositionY( 20                   )
    node:addChild(          nameLabel            )

	-- 阵营图标
	if dataMap.campId ~= nil and dataMap.campId ~= DBTerritorialWarController.CampType.NONE then
		CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
		local cIcon = "blueteamIcon.png"
		if dataMap.campId == DBTerritorialWarController.CampType.RED then 
			cIcon = "redteamIcon.png"
		end
		local spr = CCLoadSprite:call("createSprite", cIcon)
		spr:setPositionX(   -100           )
		spr:setPositionY(   20             )
		spr:setAnchorPoint( cc.p(0.5, 0.5) )
		node:addChild(      spr            )
	end

    node:setLocalZOrder(cityIndex)
	node:setPosition(cc.p(x, y))
	node:setTag(cityIndex)
	batchNode:addChild(node)

    ret[#ret + 1] = node
	local arr     = luaTableToArray(ret)
    return arr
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