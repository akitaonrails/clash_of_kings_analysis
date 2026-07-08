

local SevenDayTaskRewardCell = class("SevenDayTaskRewardCell", function()
	return cc.Layer:create()
end)

function SevenDayTaskRewardCell:create()
	local view = SevenDayTaskRewardCell.new()
	Drequire("game.SevenDayTask.view.SevenDayTaskRewardCell_ui"):create(view, 0)
	return view
end


function SevenDayTaskRewardCell:refreshCell(info, idx)
    if info then
        self.ui.m_nodeTitleIcon:removeAllChildren()
        local _iconName = info.icon..".png"
        local _iconFrame = CCLoadSprite:call("getSF", _iconName)
        if _iconFrame then
            local _iconSpr = CCLoadSprite:createSprite(_iconName)
            if _iconSpr then
                CCCommonUtilsForLua:call("setSpriteMaxSize", _iconSpr, 65, false)
                self.ui.m_nodeTitleIcon:addChild(_iconSpr)
            end
        end
        self.ui.m_num:setString(info.num)
    end
end

return SevenDayTaskRewardCell