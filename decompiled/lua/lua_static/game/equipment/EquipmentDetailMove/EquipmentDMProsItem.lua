-- @Author: yanwei
-- @Date:   2020-07-22 11:22:05
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-22 18:03:07
--每一条属性的条目
local EquipmentDMProsItem = class('EquipmentDMProsItem', cc.Node)

function EquipmentDMProsItem:create(  )
	local node = EquipmentDMProsItem.new()
	CCBLoadFile('NewEquipmentDMProsItem', node)
	node:initView()
	return node
end

function EquipmentDMProsItem:initView(  )
	
end

function EquipmentDMProsItem:setParams( parms )
	-- 参数 width前边的长度 scale缩放
	local size = self.m_dialog:getContentSize()
	local width = parms.width
	if width then
		local d = size.width-width
		self.m_dialog:setContentSize(cc.size(width, size.height))
		self.m_value:setPositionX(self.m_value:getPositionX()-d)
	end
	local scale = parms.scale or 1
	self:setScale(scale)
end

function EquipmentDMProsItem:refresh( data )
	self.m_dialog:setString(data.name)
	self.m_value:setString(data.value)
	if data.color then
		self.m_dialog:setColor(data.color)
		self.m_value:setColor(data.color)
	end
	if data.gemIcon then
		local icon = CCLoadSprite:createSprite(string.format("%s.png", data.gemIcon))
		CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 35)
		icon:setPosition(-20, 15)
		self.m_dialog:getParent():addChild(icon)
	end
end

return EquipmentDMProsItem