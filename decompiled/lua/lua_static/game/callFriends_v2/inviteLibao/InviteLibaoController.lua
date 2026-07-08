-- @Author:fenghaibin 
-- @Date: 2020-06-30
-- @Description: 新召回礼包控制类
local superClass = require("game.callFriends_v2.CallFriendsTemplateController")
local InviteLibaoController = class("InviteLibaoController",superClass)
local _inviteLibaoController = _inviteLibaoController or nil

local InviteLibaoShowType = "287"
function InviteLibaoController.getInstance()
    if not _inviteLibaoController then 
        _inviteLibaoController = InviteLibaoController.new() 
    end
    return _inviteLibaoController
end

function InviteLibaoController:purge( )
    superClass.purge(self)
    _inviteLibaoController = nil
end

function InviteLibaoController:getInfoEvent()
	local infoEvent = self.m_infoEvent
	if not infoEvent then
	    infoEvent = utils.getEventClass(  ):create()
	    self.m_infoEvent = infoEvent
	end
	return infoEvent
end

function InviteLibaoController:createView( viewSize )
    local view = Drequire("game.callFriends_v2.inviteLibao.InviteLibaoView"):create(viewSize)
    if view then
        return view
    end
end

function InviteLibaoController:checkOpen()
    local allInviteLibaoList = self:getAllInviteLibaoList()
    return self._isOpen and not table.isNilOrEmpty(allInviteLibaoList)
end

function InviteLibaoController:getAllInviteLibaoList()
    return LiBaoController.getInstance():getExchangeListByShowType(InviteLibaoShowType)
end

return InviteLibaoController