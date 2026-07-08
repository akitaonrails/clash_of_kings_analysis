-- @Author: yanwei
-- @Date:   2020-09-21 15:14:23
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-28 16:15:28
-- 主界面属性Item
local SOKMainProsItem = class('SOKMainProsItem', cc.Node)

function SOKMainProsItem:create(  )
	local item = SOKMainProsItem.new()
	item:setAnchorPoint(cc.p(0, 0))
	CCBLoadFile('SOKMainProsItem', item)
	item:initView()
	return item
end

function SOKMainProsItem:initView(  )
	self.controller = require("game.swordOfKnight.SwordOfKnightController").getInstance()
	self.sokModel = self.controller:getSOKModel()
end

function SOKMainProsItem:setActiveInfoS( info )
	-- 石中剑激活条目
	local lv = info.level
	local num = info.num
	self.m_lbl1:setPositionX(50)
	self.m_lbl1:setString(getLang('52015021', lv, num))-- 52015021=石中剑等级: {0}，当前可激活骑士之心数量: {1}
end

function SOKMainProsItem:setProsS( info )
	-- 设置石中剑主界面属性
	local effConfig = info.config
	self.m_lbl1:setPositionX(50)
	self.m_lbl1:setString(getLang(effConfig.dialog_id))
	self.m_lbl2:setVisible(true)
	self.m_lbl2:setPositionX(200)
	self.m_lbl2:setString(self.sokModel:getValueByValueType(info.value, effConfig.valuetype, effConfig.sign))
	if info.add>0 then
		self.m_lbl3:setVisible(true)
		self.m_lbl3:setPositionX(400)
		self.m_lbl3:setString(self.sokModel:getValueByValueType(info.add, effConfig.valuetype, effConfig.sign))
		self.m_lbl3:setColor(cc.c3b(0, 255, 0))
	end
end

return SOKMainProsItem