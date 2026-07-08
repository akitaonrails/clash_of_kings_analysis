local ChapterRewardCellV2 = class("ChapterRewardCellV2")


ChapterRewardCellV2.__index = ChapterRewardCellV2
local ChapterRewardCellV2 = class("ChapterRewardCellV2", 
	function() 
		return cc.Layer:create()
	end
)

function ChapterRewardCellV2:create(data,index)
	local view = ChapterRewardCellV2.new()
	Drequire("game.chapter.ChapterRewardCellV2_ui"):create(view,1)
	if view:initView(data,index) == true then
		return view
	end
end

function ChapterRewardCellV2:create2(ccb_ui,data,index)
	local view = ChapterRewardCellV2.new()
	ccb_ui = ccb_ui or "game.chapter.ChapterRewardCellV2_ui"
	Drequire(ccb_ui):create(view,1)
	if view:initView(data,index) == true then
		return view
	end
end

function ChapterRewardCellV2:initView(data,index)
	dump(data,"ChapterRewardCellV2 data")
	local item_id = data.value.id
	local type = data.type
	local num  = data.value.num
	local icon_file = CCCommonUtilsForLua:getPropById(item_id,"icon")
	self.item_id = item_id
	self.m_index = index
	if data.value.num == nil then 
		num = data.value
	end
	MyPrint("ChapterRewardCellV2 num ",num)
 	if icon_file == nil or icon_file == "" then 
		icon_file = RewardController:call("getPicByType", tonumber(type), tonumber(num))
	else 
		-- icon_file = icon_file .. ".png"
		icon_file = string.format("%s.png",icon_file)
	end
	
	MyPrint("icon_file  ",icon_file)
	MyPrint("ChapterRewardCellV2 m_index",self.m_index)
	local img = CCLoadSprite:call("createSprite",tostring(icon_file))
	if img ~= nil then 
		self.ui.m_picNode:addChild(img)	
		img:setScale(0.65)
	end
	
	local desc = CCCommonUtilsForLua:getPropById(item_id,"name")
	self.ui.m_numLabel:setString(num)
	self.ui.m_nameLabel:setString(_lang(desc))

	self:initTouch()
	self:setIconBg()
	return true
end

function ChapterRewardCellV2:setIconBg()
	local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.item_id, "color"))
	local colorstr = CCCommonUtilsForLua:call("getToolBgByColor", color)
	-- local spr = CCLoadSprite:call("createSprite", colorstr)

	-- self.m_bgNode:addChild(spr)
	self.ui.m_colourSprite:setSpriteFrame(colorstr)
end

function ChapterRewardCellV2:initTouch( )
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			--self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end



function ChapterRewardCellV2:onTouchBegan(x, y)
	self:removeChildByTag(123123)
	self:setLocalZOrder(99)
	MyPrint("ChapterRewardCell:onTouchBegan")
	return touchInside(self, x, y) 
end

function ChapterRewardCellV2:onTouchEnded( x,y)
	-- body
	if self.m_index == nil then
		return 
	end
	self:setLocalZOrder(100)
	local name = CCCommonUtilsForLua:call("getNameById", tostring(self.item_id))
    local desc = CCCommonUtilsForLua:call("getPropById", tostring(self.item_id), "description")
    desc = getLang(desc)
    local node = CommonItemDescNode:call("create", name, desc)
    self:addChild(node)
    local size = node:getContentSize()
    local selfposx = self:getPositionX()
    if self.m_index ~= nil and self.m_index <=3  then 
   	 	node:setPositionX(self.m_index * 30 + 100)
   	else 
   		node:setPositionX(60)
   	end
    node:setPositionY( - size.height * 0.5 )
    node:setTag(123123)
	MyPrint( "ChapterRewardCell:onTouchend" ,self.item_id)
end

return ChapterRewardCellV2
