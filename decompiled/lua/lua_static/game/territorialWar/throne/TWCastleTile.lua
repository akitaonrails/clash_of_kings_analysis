--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            古堡                                              *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

function createTWCastleTile(cityIndex)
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
	if dataMap.campId ~= nil and dataMap.campId ~= "0" then
		CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
		local cIcon = "blueteamIcon.png"
		if dataMap.campId == "1" then 
			cIcon = "redteamIcon.png"
		end
		local spr = CCLoadSprite:call("createSprite", cIcon)
		spr:setPositionX(   -100           )
		spr:setPositionY(   20             )
		spr:setAnchorPoint( cc.p(0.5, 0.5) )
		node:addChild(      spr            )
	end

    node:setLocalZOrder( cityIndex  )
	node:setPosition(    cc.p(x, y) )
	node:setTag(         cityIndex  )
	batchNode:addChild(  node       )

    ret[#ret + 1] = node
	local arr     = luaTableToArray(ret)
    return arr
end