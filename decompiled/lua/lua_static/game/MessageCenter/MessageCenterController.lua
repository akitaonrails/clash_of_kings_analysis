--[[
    MessageCenterController
	公告中心
--]]

local _instance = nil
local MessageCenterController = class("MessageCenterController")
MessageCenterController.__index = MessageCenterController


function MessageCenterController.getInstance()
    if not _instance then
        _instance = MessageCenterController.new()
    end

    return _instance
end

function MessageCenterController:purge()
	if _instance then
		_instance = nil 
	end
end


function MessageCenterController:ctor()
    self.m_totalTime = 0
    return self
end

function MessageCenterController:addShowTime(showTime)
    if showTime >= 0 then
        self.m_totalTime = self.m_totalTime + showTime
    end
end

function MessageCenterController:getShowTime()
    return self.m_totalTime
end

return MessageCenterController