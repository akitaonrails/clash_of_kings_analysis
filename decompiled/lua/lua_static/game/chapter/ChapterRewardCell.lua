local ChapterRewardCell = class("ChapterRewardCell")


ChapterRewardCell.__index = ChapterRewardCell
local ChapterRewardCell = class("ChapterRewardCell", 
	function() 
		return cc.Layer:create()
	end
)

function ChapterRewardCell:create(data,index)

	local view = ChapterRewardCell.new()
	require("game.chapter.ChapterRewardCell_ui"):create(view,1)
	if view:initView(data,index) == true then
		return view
	end
end

function ChapterRewardCell:initView(data,index)
	dump(data,"ChapterRewardCell data")
	local item_id = data.value.id
	local type = data.type
	local num  = data.value.num
	local icon_file = CCCommonUtilsForLua:getPropById(item_id,"icon")
	self.item_id = item_id
	self.m_index = index
	if data.value.num == nil then 
		num = data.value
	end
	MyPrint("ChapterRewardCell num ",num)
 	if icon_file == nil or icon_file == "" then 
		icon_file = RewardController:call("getPicByType", tonumber(type), tonumber(num))
	else 
		icon_file = string.format("%s.png",icon_file)
	end
	
	MyPrint("icon_file  ",icon_file)
	MyPrint("ChapterRewardCell m_index",self.m_index)
	local img = CCLoadSprite:call("createSprite",tostring(icon_file))
	if img ~= nil then 
		self.ui.m_picNode:addChild(img)	
	end
	self.ui.m_numLabel:setString(num)

	self:initTouch()

	self:setIconBg()
	return true
end

function ChapterRewardCell:setIconBg()
	local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.item_id, "color"))
	local colorstr = CCCommonUtilsForLua:call("getToolBgByColor", color)
	self.ui.m_colourSprite:setSpriteFrame(colorstr)
end

function ChapterRewardCell:initTouch( )
	if self.m_index == nil then
		return 
	end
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



function ChapterRewardCell:onTouchBegan(x, y)
	self:removeChildByTag(123123)
	self:setLocalZOrder(99)
	MyPrint("ChapterRewardCell:onTouchBegan")
	return touchInside(self, x, y) 
end

function ChapterRewardCell:onTouchEnded( x,y)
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

return ChapterRewardCell
