--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            古堡                                              *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

function createDBTWCastleTile(cityIndex)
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

	-- 添加动画
	local m_dbCrystalCtrl = require("game.dragonBattle.DragonBattleCrystalController").getInstance()
	local have = m_dbCrystalCtrl:checkBuildIsCrystalCenter(dataMap.buildingId)
	local atlasfile    = "sk_shandonglight.atlas"
    local jsonfile     = "shandonglight.json"
    local buildingAnim = utils.createSpineAnimation(atlasfile, jsonfile)
	local aniStr = "animation"
    if have and buildingAnim then
		local len = string.len(config.skinName)
		local aniIndex = string.sub(config.skinName, len, len)
		aniStr = aniStr..aniIndex
		buildingAnim:setScale(     s*2.5                   )
        buildingAnim:setAnimation( 0, aniStr, true )
		buildingAnim:setPosition(cc.p(posyEx, posyEy-280))
		node:addChild(             buildingAnim         )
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
	addCrystalTime(dataMap, node)

    node:setLocalZOrder( cityIndex  )
	node:setPosition(    cc.p(x, y) )
	node:setTag(         cityIndex  )
	batchNode:addChild(  node       )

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

function addCrystalTime(dataMap, node)
	local time = dataMap.dbt_resource_t
	local leftTime = GlobalDataCtr.changeTime(atoi(time)/1000) - getWorldTime()
	if leftTime <= 0 then
		return
	end
	local timeNode = cc.Node:create()
    timeNode:setPositionY(500)
	timeNode:setScale(1.5)
    node:addChild(timeNode)
    local timeBg = CCLoadSprite:call("createSprite", "name_bg.png")
    timeNode:addChild(timeBg)
	local iconSpr = CCLoadSprite:call("createSprite", "db_icon_jingkuang.png")
	iconSpr:setScale(0.55)
	iconSpr:setPosition(ccp(-70, 0))
	timeNode:addChild(iconSpr)
    local timeLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    timeLabel:setColor(cc.c3b(255,255,255))
    timeNode:addChild(timeLabel)
	
	local function playLightAni()
		if not node then return end
		local csJson  = "machuansong.json"
		local csAtlas = "sk_machuansong.atlas"
		local _animationObj = utils.createSpineAnimation(csAtlas, csJson)
		if _animationObj then
			node:addChild( _animationObj )
			_animationObj:setAnimation(0, "animation", false)
			local animtime = _animationObj:call("getAnimationDuration", "animation")
			_animationObj:runAction(utils.getDelayAction(animtime, function (  )
				_animationObj:removeFromParent()
			end))
		end
	end
	local tc = utils.attachCDForLabel(timeLabel,tonumber(time)/1000,{{func=function (  )
		timeNode:setVisible(false)
		playLightAni(node)
	end}},nil,nil)
end