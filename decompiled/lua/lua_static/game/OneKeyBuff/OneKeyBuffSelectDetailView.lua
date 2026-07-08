local OneKeyBuffManager = require("game.OneKeyBuff.OneKeyBuffManager")
local OneKeyBuffSelectDetailView = class("OneKeyBuffSelectDetailView", function()
    return PopupBaseView:create()
end)
OneKeyBuffSelectDetailView.__index = OneKeyBuffSelectDetailView

------------------------------------------ OneKeyBuffSelectDetailView：主界面 Start --------------------------------------------
function OneKeyBuffSelectDetailView:create(info)
    local view = OneKeyBuffSelectDetailView.new()
    Drequire("game.OneKeyBuff.OneKeyBuffSelectDetailView_ui"):create(view, 0)
    if view:initView(info) == false then
        return nil
    end
    return view
end

function OneKeyBuffSelectDetailView:refreshBuffViewData(  )
    Dprint("OneKeyBuffSelectDetailView:refreshBuffViewData")
    self.ui:setTableViewDataSource('m_tableView', self.m_info)    
end

function OneKeyBuffSelectDetailView:initView(info)
    Dprint("OneKeyBuffSelectDetailView:initView")
    self.m_info = info
    self:refreshBuffViewData()
    return true
end

function OneKeyBuffSelectDetailView:onEnter()
    Dprint("OneKeyBuffSelectDetailView:onEnter")
    UIComponent:call("showPopupView", 0)
    self:setTitleName(getLang(self.m_info[1].buffName))
end

function OneKeyBuffSelectDetailView:onExit()
    Dprint("OneKeyBuffSelectDetailView:onExit")
end

return OneKeyBuffSelectDetailView