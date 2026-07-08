--[[
    EventCenterGloryView
    赛事中心荣耀殿堂界面
]]

local EventCenterGloryView = class("EventCenterGloryView", PopupBaseView)

function EventCenterGloryView:create()
	local view = EventCenterGloryView.new()
	Drequire("game.EventCenter.EventCenterGloryView_ui"):create(view)
	if view:initView() then
		return view
    end
end

function EventCenterGloryView:initView()
    local gloryHall = CCCommonUtilsForLua:getGroupByKey("glory_hall")
    local data = {}
    for key, value in pairs(gloryHall) do
        value.id = tonumber(value.id)
        -- value.type = tonumber(value.type)
        table.insert(data, value)
    end

    table.sort(data, function(a, b)
        return a.id < b.id
    end)

    self.ui:setTableViewDataSource("m_tableView", data)
    return true
end

function EventCenterGloryView:onEnter()
    self:setTitleName(getLang("9201386")) --  9201386=荣耀殿堂
end

function EventCenterGloryView:onExit()
    
end

function EventCenterGloryView:onClickGloryButton()
    -- 打开荣耀殿堂界面
    
end

return EventCenterGloryView