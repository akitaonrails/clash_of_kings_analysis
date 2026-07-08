--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          积分增加动画                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarFlyTipsNode = class("DBTerritorialWarFlyTipsNode", cc.Layer)
local tipworld_tag = 7336

function DBTerritorialWarFlyTipsNode:create(buildingId, data, parentNode, tipTag, pos)
    local node = DBTerritorialWarFlyTipsNode.new()
    if node:initView(buildingId, data, parentNode, tipTag, pos) == false then
		return nil
	end
  	return node
end

function DBTerritorialWarFlyTipsNode:initView(buildingId, data, parentNode, tip_tag, pos)
	if nil == buildingId or nil == data or parentNode == nil or pos == nil then
		return nil
	end
	local scaleNum = 1
	local tipsType = data.tipsType -- 0积分;1沙漠之手转向;2重置建筑   
	if nil == tipsType then
		return nil
	end

	CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
	local node = self:createTipNode(data, tipsType, buildingId)
	if node then
		local str = self:getBuildingTipCfg(buildingId, tipworld_tag ~= tip_tag)		
		str = tipworld_tag ~= tip_tag and "1;0.5;0;0;50" or "1.5;0.5;0;500;100" -- test
		local moveTime = 0.5
		local cityOffSetX = 0
		local cityOffSetY = 0
		local flyOffsetY = 50
		if string.isNilOrEmpty(str) == false then
			local paramsTbl = string.split(str,";")
			scaleNum = paramsTbl[1]
			moveTime = paramsTbl[2]
			cityOffSetX = paramsTbl[3]
			cityOffSetY = paramsTbl[4]
			flyOffsetY = paramsTbl[5]
		end
		
		if tipworld_tag == tip_tag and parentNode:getChildByTag(tip_tag)then
			parentNode:removeChildByTag(tip_tag)
		end
		local nodePosX = pos.x + cityOffSetX
		local nodePosY = pos.y + cityOffSetY
		node:setScale(scaleNum)
		node:setTag(tip_tag)
		node:setPosition(ccp(nodePosX, nodePosY))
		node:setLocalZOrder(1000)
		parentNode:addChild(node)

		local moveto = cc.MoveTo:create(moveTime, cc.p(nodePosX, nodePosY + flyOffsetY))
		node:runAction(cc.Sequence:create(moveto, cc.DelayTime:create(2), cc.FadeIn:create(0.5), cc.CallFunc:create(function (  )
			node:removeFromParent(true)
		end)))
	end
end

function DBTerritorialWarFlyTipsNode:createTipNode( data, tipsType,buildingId )
	if data.campId == nil or data.campId == DBTerritorialWarController.CampType.NONE then
		return nil
	end

	if tipsType == 0 and data.scoreType ~= "0" then --积分获得:0 马车上缴 1 持续占领
		return nil
	end

	local node = cc.Node:create()
	-- bg
	local nameBg = CCLoadSprite:call("createSprite", "buildingtitle_bg.png")
	nameBg:setScaleX(0.8)
	node:addChild(nameBg)
	-- 阵营
	local campNameId = data.campId == DBTerritorialWarController.CampType.RED and  "52525289" or "52525290"
	local cColor = data.campId == DBTerritorialWarController.CampType.RED and cc.c3b(255, 87, 94) or cc.c3b(0, 230, 255)
	local campLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
	campLabel:setString(getLang(campNameId))
	campLabel:setColor(cColor)
	campLabel:setPositionX(-50)
	node:addChild(campLabel)
	
	if tipsType == 0 then
		-- 图标
		local icon = CCLoadSprite:createSprite("eicon_01.png")
		icon:setAnchorPoint(cc.p(0.5, 0.5))
		icon:setPosition(cc.p(10, 0))
		icon:setScale(0.4)
		node:addChild(icon)
		-- 数量
		local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
		numLabel:setString(getLang("52525492",data.addScore))
		numLabel:setColor(cColor)
		numLabel:setPositionX(50)
		node:addChild(numLabel)
	else
		local config = DBTerritorialWarController.getInstance():getBuildingConfig(buildingId)
		local buildingNameId = config and config.name or ""
		-- 描述
		local strLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
		local descId = tipsType == 1 and "360050" or "360051"
		strLabel:setString(getLang(descId)..getLang(buildingNameId))
		strLabel:setColor(cColor)
		strLabel:setPositionX(60)
		node:addChild(strLabel)
	end
	
	return node
end

 --[[********************************************************************************************
 * getBuildingTipCfg -- 获取建筑提示配置                                                          *
 *                                                                                             *
 *=============================================================================================]]
 function DBTerritorialWarFlyTipsNode:getBuildingTipCfg(buildId, isMiniMap)
    local config = DBTerritorialWarController.getInstance():getBuildingConfig(buildId)
	if config == nil then
		return ""
	end
	local str = isMiniMap and config.tipFlyParasMini or  config.tipFlyParas
    return str
end

return DBTerritorialWarFlyTipsNode