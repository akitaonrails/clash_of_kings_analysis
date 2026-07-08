local CommonEventNewController = class("CommonEventNewController")

local _instance = _instance or nil

function CommonEventNewController.getInstance()
    if not _instance then
        _instance = CommonEventNewController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function CommonEventNewController.purgeData()
    if self.m_nodeList then
        for k, node in pairs(self.m_nodeList) do
            self.m_nodeList[k] = nil
        end
    end

    self.m_nodeList = nil

	if _instance then
		_instance = nil 
	end
end

function CommonEventNewController:ctor()
    self.m_nodeList = {}
    self.m_eventId = 0
end

function CommonEventNewController:registerEvent(eventName, handler, params, needDestroy)
    local eventId = self:getEventId()
    local evt = eventName
    local p = params
    local function func(dict)
        Dprint("CommonEventNewController evt = "..evt .. tostring(eventId))
        if type(handler) == "function" then
            local t = {
                params = p,
                dict = dict
            }
            handler(t)
        end
        if needDestroy then
            self:unRegisterEvent(eventId, evt)
        end
    end
    local node = self:getANode(eventId)
    CCSafeNotificationCenter:registerScriptObserver(node, node:registerHandler(func), eventName)
end

function CommonEventNewController:getANode(eventId)
    local node = cc.Node:create()
    node:retain()
    local function onNodeEvent(event)
        if event == "cleanup" then
            self:onCleanup()
        end
    end
    node:registerScriptHandler(onNodeEvent)
    self.m_nodeList[eventId] = node
    return node 
end

function CommonEventNewController:getEventId()
    self.m_eventId = self.m_eventId + 1
    return self.m_eventId
end

function CommonEventNewController:unRegisterEvent(eventId, eventName)
    if self.m_nodeList[eventId] then
        CCSafeNotificationCenter:unregisterScriptObserver(self.m_nodeList[eventId], eventName)
        self.m_nodeList[eventId] = nil
    end
end

return CommonEventNewController