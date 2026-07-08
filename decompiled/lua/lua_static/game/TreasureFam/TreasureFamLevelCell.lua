local TreasureFamLevelCell = class("TreasureFamLevelCell", function()
        return cc.Layer:create()
    end
)

TreasureFamLevelCell.__index = TreasureFamLevelCell
function TreasureFamLevelCell:create(idx)
	MyPrint("TreasureFamLevelCell:create")
	local cell = TreasureFamLevelCell.new()
	Drequire("game.TreasureFam.TreasureFamLevelCell_ui"):create(cell)
	if cell:initView(idx) == false then
      return nil
    end
	return cell 
end

function TreasureFamLevelCell:initView( idx )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then

		else
			return self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false) 
	return true
end

function TreasureFamLevelCell:refreshCell( info, idx )
	MyPrint("TreasureFamLevelCell:refreshCell")
	self.m_idx = idx
	self.m_info = info 
	-- self.m_index = self.m_info.index
	self.m_mineList = self.m_info.mineList
	-- for i=1, 9 do
	-- 	self.m_idList[i] = self.m_mineList[(self.m_index-1)*9+i]
	-- end
end

function TreasureFamLevelCell:createNeutralResourceTileCity( id, index )
	local node = self.ui.m_Node0
	if index == 1 then
		node = self.ui.m_Node0
	elseif index == 2 then 
		node = self.ui.m_Node1
	elseif index == 3 then  
		node = self.ui.m_Node2
	elseif index == 4 then  
		node = self.ui.m_Node3
	elseif index == 5 then  
		node = self.ui.m_Node4
	elseif index == 6 then  
		node = self.ui.m_Node5
	elseif index == 7 then  
		node = self.ui.m_Node6
	elseif index == 8 then  
		node = self.ui.m_Node7
	elseif index == 9 then  
		node = self.ui.m_Node8
	end
	local pic = "0017.png"
	local picAdd = ""
    local range = 1
    -- if dataMap.grid ~= nil then
    -- 	range = tonumber(dataMap.grid)
    -- end
    local resId = self.m_idList[index]
    local resType = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "type"))
    local itemId = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "goods"))
    local level = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "level"))
    if resType == 2 then -- 资源矿
    	if itemId == WorldResourceType.Wood then
    		pic = "0017.png"
    	elseif itemId == WorldResourceType.Stone then
    		pic = "0018.png"
    	elseif itemId == WorldResourceType.Iron then
    		pic = "0019.png"
    	elseif itemId == WorldResourceType.Food then
    		pic = "0020.png"
    	elseif itemId == WorldResourceType.Gold then
    		pic = "0021.png"
    	end
    elseif resType == 1 then -- 道具矿
    	pic = "goodsResBg.png"
    	picAdd = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
    	MyPrint("picAdd is "..tostring(picAdd))
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setScale(range * _tile_width / spr:getContentSize().width)
    spr:setAnchorPoint(cc.p(0 , 0))
    spr:setPosition(cc.p(range * -0.5 * _tile_width, -0.5 * _tile_height))
    node:addChild(spr)
    node:setLocalZOrder(cityIndex)
	node:setPosition(cc.p(x, y))
	node:setTag(cityIndex)
	batchNode:addChild(node)
	ret[#ret + 1] = node

	if picAdd ~= "" then -- 道具矿添加道具图片
		local sprAdd = CCLoadSprite:call("createSprite", picAdd, CCLoadSpriteType.CCLoadSpriteType_GOODS)
		sprAdd:setScale(0.7)
		sprAdd:setAnchorPoint(cc.p(0.5, 0.5))
		sprAdd:setPosition(cc.p(-10, 50))
		node:addChild(sprAdd)
	end

	if resType == 1 then -- 道具矿添加特效
		for i=0,3 do
			local par = ParticleController:call("createParticle", string.format("PVPmineral_%d", i))
			WorldMapView:call("addParticleToBatch", par, 200, cityIndex)
			par:setPosition(cc.p(x - 10, y + 30))
			ret[#ret + 1] = par
		end
	end
	
	WorldMapView:call("addBatchItem", 1, cityIndex)
	local labelBatch = WorldMapView:call("getLabelNode")
    local lv = CCLabelBatch:call("create", tostring(level), labelBatch)
    lv:setScale(0.6*0.8);
    lv:setSkewY(22.5);
    lv:setPosition(cc.p(30 + x, -30 + y));
	ret[#ret + 1] = lv
end


function TreasureFamLevelCell:update( dt )

end

function TreasureFamLevelCell:onTouchBegan( x,y )
	self.m_touchPoint = ccp(x,y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
		return true
	end
end
function TreasureFamLevelCell:onTouchEnded( x,y )
	if math.abs(self.m_touchPoint.y - y) < 30 and isTouchInside(self.ui.m_touchNode, x, y)  then
		if self.m_status == 0 then 
			local view = Drequire("game.AllianceLegend.AllianceLegendSubView"):create(self.m_info)
			PopupViewController:addPopupView(view)
		else
			YesNoDialog:show(getLang("160653"))
		end
	end
end

function TreasureFamLevelCell:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function TreasureFamLevelCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end



return TreasureFamLevelCell