-- @Author: yanwei
-- @Date:   2020-09-27 14:14:59
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-28 16:12:42
-- 石中剑属性item
local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")
local SOKSSelectProItem = class('SOKSSelectProItem', CCTableViewCell)

function SOKSSelectProItem:create(  )
	local item = SOKSSelectProItem.new()
	CCBLoadFile('SOKSSelectProItem', item)
	item:initNode()
	return item
end

function SOKSSelectProItem:initNode(  )
	self.control = require('game.swordOfKnight.SwordOfKnightController').getInstance()
	self.sokModel = self.control:getSOKModel()
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function SOKSSelectProItem:refreshItem( info, idx )
	-- 刷新
	self.info = info
	local config = self.info.config
	self.m_propName:setString(getLang(config.dialog_id))
	self.m_propValue:setString(self.sokModel:getValueByValueType(info.value, config.valuetype, config.sign))
	self.m_propAdd:setVisible(info.add>0)
	if info.add>0 then
		self.m_propAdd:setString(self.sokModel:getValueByValueType(info.add, config.valuetype, config.sign))
	end
end

function SOKSSelectProItem:onEnter(  )
	
end

function SOKSSelectProItem:onExit(  )
	
end

return SOKSSelectProItem
