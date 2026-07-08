-- @Author: yanwei
-- @Date:   2019-12-30 10:41:23
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-14 16:16:03
-- lua的消息传递,只适用于lua对象的传递
-- gNotifierCenter是全局对象，常用方法  listen：监听消息、trigger：发送消息、ignore移除消息
require('game.formationTrain.utils.Events')
local NotifierCenter = class('NotifierCenter')

function NotifierCenter.creat( key )
	local notifier = NotifierCenter.new()
	notifier:init(key)
	return notifier
end

function NotifierCenter:init( key )
	self._key = key
	self._TAG = string.format("[%s/NotifierCenter]", key)
	self.events = {}
end

function NotifierCenter:listen( eventName, handler, scope, isOnce )
	if type(eventName) ~= 'string' or type(handler) ~= 'function'  then
		Dprint(self._TAG, 'NotifierCenter listen err')
		return
	end
    local observers = self.events[eventName] or {}
    for i,v in pairs(observers) do
        local obs = observers[i]
        if (obs.scope == scope and obs.handler == handler) then
            Dprint(self._TAG, 'duplicate notice:' .. eventName);
            return;
        end
    end
    observers[#observers+1] = {handler = handler, scope = scope, isOnce =isOnce}
    self.events[eventName] = observers
end

function NotifierCenter:ignore( eventName, handler, scope )
	if (type(eventName) ~= 'string') then
		self:ignoreScope(eventName);
		return
    end
    if (type(eventName) ~= 'string' or type(handler) ~= 'function') then
        Dprint(self._TAG, 'NotifierCenter remove err: eName :'.. eventName)
        return
    end

    local observers = self.events[eventName]
    if (not observers or #observers == 0) then
        return
    end
    local left = {}
    for i = #observers, 1, -1 do
    	local obs = observers[i]
    	if obs.scope ~= scope or obs.handler ~= handler then
    		left[#left+1] = obs
    	end
    end
    self.events[eventName] = left
end

function NotifierCenter:trigger( eventName, ... )
	if (type(eventName) ~= 'string') then
		Dprint(self._TAG, ' trigger err: eventName :' .. eventName)
		return
    end
    local observers = self.events[eventName]
    if (not observers or #observers == 0) then
    	return
    end
    for i = #observers, 1, -1 do
    	local obs = observers[i]
    	if obs.scope then
    		obs.handler(obs.scope, ...)
    	else
    		obs.handler(...)
    	end
		Dprint(self._TAG, ' trigger: eventName :' .. eventName)
    end
    --isOnce
    observers = self.events[eventName];
    if (not observers or #observers == 0) then
    	return
    end
    local left = {}
    for i = #observers, 1, -1 do
    	local obs = observers[i]
    	if not obs.isOnce then
    		left[#left+1] = obs
    	end
    end
    self.events[eventName] = left
end

function NotifierCenter:ignoreScope( scope )
	for eventName, observers in pairs(self.events) do
		if observers and #observers > 0 then
			local left = {}
			for i = #observers, 1, -1 do
				local obs = observers[i]
				if obs.scope ~= scope then
					left[#left+1] = obs
				end
			end
			self.events[eventName] = left
		end
	end
end

function NotifierCenter:ignoreName( eventName )
	self.events[eventName] = {}
end

function NotifierCenter:printEvents(  )
    dump(self.events, 'NotifierCenter:printEvents')
end

function NotifierCenter:purge(  )
	self.events = {}
end

gNotifierCenter = gNotifierCenter or NotifierCenter.creat('global_notifierCenter')

return NotifierCenter

