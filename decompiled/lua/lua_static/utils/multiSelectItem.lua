-- @Author: tangwen
-- @Date:   2019-05-24 15:31:39
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-05-24 15:42:19

local utils = utils
local multiSelectItem = class("multiSelectItem",cc.Node)
utils.multiSelectItem = multiSelectItem

function multiSelectItem:ctor(itemId,viewSize,ui_cfg)
	self:initView(itemId,viewSize,ui_cfg)
end

function multiSelectItem:create( itemId,viewSize,ui_cfg )
	return multiSelectItem.new(itemId,viewSize,ui_cfg)
end

function multiSelectItem:getFinalSelectEvent(  )
	return self.m_finalSelectEvent
end

function multiSelectItem:getItemId(  )
	return self.itemId
end

function multiSelectItem:getMaxSelect(  )
	return self.maxSelCount
end

function multiSelectItem:getShowSize(  )
	local all_num = #self.m_allItemData
	return cc.size( (self.m_maxInOneRow - 1) * self.ui_cfg[2].x + self.ui_cfg[4].width + 2,
	 math.floor( (all_num - 1) / self.m_maxInOneRow ) * self.ui_cfg[2].y + self.ui_cfg[4].height + 5 )
end

function multiSelectItem:setDebug( isDebug )
	local debugLayer = self.m_debugLayer
	if not debugLayer then
		local s = self:getShowSize()
		debugLayer = cc.LayerColor:create(cc.c4b(255, 0, 0, 122), s.width, s.height)
		self.m_debugLayer = debugLayer

		debugLayer:setPosition(cc.p(self.ui_cfg[1].x,-s.height + self.ui_cfg[1].y))
		self:addChild(debugLayer,0)
	end
	debugLayer:setVisible(not not isDebug)
end

--[[
	param1: itemId ,物品id
	param2: 区域大小
	param3: 其它ui 细节
]]
function multiSelectItem:initView( itemId,viewSize,ui_cfg )
	assert(not string.isNilOrEmpty(itemId))
	self.itemId = itemId
	ui_cfg = ui_cfg or {cc.p(0,0),cc.p(110,110),5,cc.size(96,96),
	{cc.c3b(65, 183, 40),22}}
	self.ui_cfg = ui_cfg
	self.config = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "convert"))
	assert(not table.isNilOrEmpty(self.config),"no convert for "..itemId)

	self.itemInfo = ToolController:call("getToolInfoByIdForLua", tonumber( itemId))
	assert(self.itemInfo,"no tool info for "..itemId)

	local convertId = CCCommonUtilsForLua:getPropByIdGroup("goods", itemId, "para1")
	assert(convertId,"no convertId for " .. itemId .. "para1")

	self.m_curSelCount = 0
	self.maxSelCount = tonumber(CCCommonUtilsForLua:getPropByIdGroup("convert", convertId, "count"))
	dump(self.maxSelCount,"self.maxSelCount is ")

	local equipmentVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("convert", convertId, "equipment"),"|")
	local goodsVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("convert", convertId, "goods"),"|")
	
	local r = {}
	self:_pareseVec(equipmentVec,r)
	self:_pareseVec(goodsVec,r)
	self.m_allItemData = r
	
	local _,delta_pos,maxRowNum,iconSize,font_cfg = unpack(ui_cfg)
	self.m_maxInOneRow = maxRowNum

	self.m_finalSelectEvent = utils.getEventClass():new()

	local showSize = self:getShowSize()
	viewSize = viewSize or showSize
	viewSize = cc.size(math.min(showSize.width,viewSize.width),math.min(showSize.height,viewSize.height))
	local tn = cc.ScrollView:create()
    tn:setViewSize(viewSize)
    tn:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tn:setClippingToBounds(true)
    tn:setBounceable(true)
    tn:setContentSize(self:getShowSize())
    tn:setPosition(cc.p(0,-viewSize.height))
    self:addChild(tn)

    tn:getContainer():setPositionY(viewSize.height - showSize.height)

    local start_pos = cc.p(0,showSize.height)

	self.m_allItems = {}
	for i,v in ipairs(r) do
		local id,names,icon,num = unpack(v)
		local item = self:getOneItem(id,names,icon,num,font_cfg)
		item:setPosition(cc.p(start_pos.x + (i - 1) % maxRowNum * delta_pos.x,
			start_pos.y - math.floor( (i - 1) / maxRowNum) * delta_pos.y ))
		tn:addChild(item)
		item.m_itemId = id
		table.insert(self.m_allItems,item)
	end

	self.m_isSelEnabled = true
end

function multiSelectItem:_pareseVec( itemVec,result )
	if not table.isNilOrEmpty(itemVec) and not table.findVar(itemVec,"") then
		for _,v in ipairs(itemVec) do
			local str_arr = string.split(v,';')
			local r_id,r_num = unpack(str_arr)
			r_num = r_num or "1"
			local name = CCCommonUtilsForLua:getPropById(r_id, "name")
			local icon = CCCommonUtilsForLua:getPropById(r_id, "icon")
			table.insert(result,{r_id,name,icon,r_num})
		end
	end
end

function multiSelectItem:cleanPicks(  )
	for _,v in ipairs(self.m_allItems) do
		self:selectItem(v,false)
	end

	self.m_curSelCount = 0
end

function multiSelectItem:setSelectEnabled( isEnabled )
	self.m_isSelEnabled = isEnabled
end

function multiSelectItem:selectItem( tn,isSel )
	tn.m_hadSelected = isSel
	tn.m_duiHao:setVisible(not not isSel)

	self.m_curSellArr = self.m_curSellArr or {}
	if isSel then
		table.insert(self.m_curSellArr,tn)
	else
		table.removebyvalue(self.m_curSellArr,tn)
	end
end

function multiSelectItem:getOneItem( id,name,icon,num,font_cfg )
	local iconSize = self.ui_cfg[4]

	local tn = cc.Node:create()

	local onClick = nil
	onClick = function( pSender )
		if not self.m_isSelEnabled then
			return
		end
		if not pSender.m_hadTouched then
			return
		end
		cclog("getOneItem onClick %s",pSender)
		local pa = pSender:getParent()
		if self.m_curSelCount < self.maxSelCount then
			
			if not pa.m_hadSelected then
				self:selectItem(pa,true)
				self.m_curSelCount = self.m_curSelCount + 1

				if self.m_curSelCount == self.maxSelCount then
					local sel_ids = {}
					for _,v in ipairs(self.m_allItems) do
						if v.m_hadSelected then
							table.insert(sel_ids,v.m_itemId)
						end
					end

					self.m_lastSelOk = true
					self.m_finalSelectEvent:emit(sel_ids,self.itemId)
				end
			else
				self:selectItem(pa,false)
				self.m_curSelCount = self.m_curSelCount - 1
			end
		else
			if pa.m_hadSelected then
				self:selectItem(pa,false)
				self.m_curSelCount = self.m_curSelCount - 1

				if self.m_lastSelOk then
					self.m_finalSelectEvent:emit(nil,self.itemId)
				end
			else
				local r = self.m_curSellArr and self.m_curSellArr[1]
				if r then
					self:selectItem(r,false)
					self.m_curSelCount = self.m_curSelCount - 1
					onClick(pSender)
				end
			end
		end
	end

	local btn = cc.ControlButton:create("", "Helvetica", 22)
	CCCommonUtilsForLua:call("setButtonSprite", btn, "blankFrame.png")
	btn:setPreferredSize(iconSize)
	btn:setPosition(cc.p(iconSize.width/2,-iconSize.height/2))
	btn:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
	btn:addHandleOfControlEvent(function ( pSender,event_type )
		pSender.m_hadTouched = false
	end, cc.CONTROL_EVENTTYPE_DRAG_OUTSIDE)

	btn:addHandleOfControlEvent(function ( pSender,event_type )
		pSender.m_hadTouched = true
	end, cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
	tn:addChild(btn,-1)
	if not self.m_isTest then
		self.m_isTest = true
		dump(btn,"btn dump from here")
	end
	-- assert(btn.m_touchListener)
	btn:setSwallowsTouches(false)

	-- local btn1 = tolua.cast(btn, "cc.Control")
	-- btn1:setSwallowsTouches(false)


	local iconNode = cc.Node:create()
	tn:addChild(iconNode,1)
	iconNode:setPosition(cc.p(iconSize.width/2,-iconSize.height/2))

	local sprNode = cc.Node:create()
    iconNode:addChild(sprNode)
    tn.m_sprNode = sprNode



	local frames = {
		{"icon_kuang.png","icon_kuang.png"},
		-- {icon .. ".png","MonsterAttack_4.png"},
		{"ICON_duihao.png","ICON_duihao.png"}
	}
	for i,v in ipairs(frames) do
		local t_sp = self:getOneSpr(iconSize,unpack(v))
		tn:addChild(t_sp)

		t_sp:setPosition(cc.p(iconSize.width/2,-iconSize.height/2))

		if i == 2 then
			tn.m_duiHao = t_sp
			t_sp:setLocalZOrder(2)
			t_sp:setVisible(false)
		end
	end

	local t_name = nil
	if not table.isNilOrEmpty(font_cfg) then
		local fc,fs = unpack(font_cfg)
		fc = fc or cc.c3b(65, 183, 40)
		fs = fs or 18

		t_name = cc.LabelTTF:create()
        t_name:setColor(fc)
        t_name:setFontSize(fs)
        t_name:setPosition(cc.p(-5 + iconSize.width/2,-iconSize.height/2 + 5))
        t_name:setAnchorPoint(cc.p(1,0))


        t_name:setString("x" .. num)
        iconNode:addChild(t_name,2)
	end
	local rewardInfo = {
		type = "7",
		value = {id=id,num=num},
		txtBg = true
	}
	LibaoCommonFunc.createRewardItemInfo(rewardInfo, sprNode, self.ui_cfg[2].x - 24, nil, t_name, nil, true, nil, nil)

	return tn
end

function multiSelectItem:getOneSpr( iconSize,ori_res,default_res )
	local spr = utils.getSafeSprite(ori_res,default_res)
	local spr_size = spr:getContentSize()
	local ts = iconSize.width / spr_size.width
	spr:setScale(ts)
	return spr
end

function multiSelectItem:findScale( size1,size2 )
	return size1.width / size2.width
end

return multiSelectItem