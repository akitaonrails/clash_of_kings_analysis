-- @Author: tangwen
-- @Date:   2019-06-10 15:49:21
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-17 18:12:32


local utils = utils

local event = class("utils.event")

utils.event = event

-- event.__index = event

-- function event.new( o )
-- 	o = o or {}
-- 	setmetatable(o,event)
-- 	return o
-- end

--[[

注册事件监听函数

@param selector 回调函数
@param target 回调对象
]]
function event:add(selector, target)
	if self.m_callbackArr == nil then
		self.m_callbackArr = {}
	end
	table.insert(self.m_callbackArr, {target = target, selector = selector})
end

--[[

删除事件监听函数

@param selector 回调函数
@param target 回调对象
]]
function event:remove(selector, target)

	if table.isNilOrEmpty(self.m_callbackArr) then
		return false
	end

	local idx
	for i, callback in ipairs(self.m_callbackArr) do
		if callback.target == target and callback.selector == selector then
			idx = i
			break
		end
	end

	if idx then
		table.remove(self.m_callbackArr, idx)
		return true
	end
	return false
end

--[[

注册所有事件监听函数

@param selector 回调函数
@param target 回调对象
]]
function event:removeAll()
	self.m_callbackArr = nil
end

function event:dump(  )
	dump(self.m_callbackArr,"event:dump ".. (self.m_callbackArr and #self.m_callbackArr or 0))
end

function event:hasObserver(  )
	return #(self.m_callbackArr or {}) ~= 0
end

--[[
触发事件
]]
function event:emit(...)
	if table.isNilOrEmpty(self.m_callbackArr) then
		return
	end
	
	local callbackArr = {}
	for i, callback in ipairs(self.m_callbackArr) do
		table.insert(callbackArr, callback)
	end

	for i,callback in ipairs(callbackArr) do
		if callback.target then
			callback.selector(callback.target, ...)
		else
			callback.selector(...)
		end
	end
end
