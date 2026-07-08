-- @Author: yanwei
-- @Date:   2020-09-27 11:46:30
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-29 10:59:15
-- 石中剑选择界面item
local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")
local SwordPartIconS = Drequire('game.swordOfKnight.main.SwordPartIconS')
local SOKSSelectItem = class('SOKSSelectItem', cc.Node, SwordPartIconS)

function SOKSSelectItem:create(  )
	local item = SOKSSelectItem.new()
	CCBLoadFile('SOKSSelectItem', item)
	item:initNode()
	return item
end

function SOKSSelectItem:ctor(  )
	
end

function SOKSSelectItem:initNode(  )
	self.control = require('game.swordOfKnight.SwordOfKnightController').getInstance()
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_touchBtn:setSwallowsTouches(false)
end

function SOKSSelectItem:refreshItem( info, idx )
	-- 刷新
	self.info = info
	self.idx = idx
	self:refresh(info)
	self:updateSelect()
end

function SOKSSelectItem:setIdx( idx )
	-- body
end

function SOKSSelectItem:updateSelect( idx )
	-- 更新选中状态
	local selectIdx = idx or self.control.sokSSelectIdx
	self.m_sprSelect:setVisible(selectIdx == self.idx)
end

function SOKSSelectItem:onClickSelf(  )
	if self.control.sokSSelectIdx == self.idx then
		return
	end
	gNotifierCenter:trigger(CONST_DATA.NOTIFI.SOKSSelectIdx, self.idx)
end

function SOKSSelectItem:onItemClick( idx )
	self:updateSelect(idx)
end

function SOKSSelectItem:onEnter(  )
	gNotifierCenter:listen(CONST_DATA.NOTIFI.SOKSSelectIdx, self.onItemClick, self)
end

function SOKSSelectItem:onExit(  )
	gNotifierCenter:ignoreScope(self)
end

return SOKSSelectItem