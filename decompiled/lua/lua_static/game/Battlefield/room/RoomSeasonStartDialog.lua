--[[ 
    赛季开始对话框
    @author: Awen
    @date: 2021-09-08
 ]]
local RoomSeasonStartDialog = class("RoomSeasonStartDialog", function() return PopupBaseView:create() end)

function RoomSeasonStartDialog.create(dialogId)
    local view = RoomSeasonStartDialog.new()
    Drequire("game.Battlefield.room.RoomSeasonStartDialog_ui"):create(view, 0)
    view:initView()
    return view
end

function RoomSeasonStartDialog:initView(dialogId)
    registerTouchHandler(self)
    self.ui.m_labelText:setString(getLang(dialogId))
end

-------------------------------------------------------------- 
function RoomSeasonStartDialog:onTouchBegan(x, y)
    return true
end

function RoomSeasonStartDialog:onTouchMoved(x, y)
end

function RoomSeasonStartDialog:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_nodeRoot, x, y) == false then
        self:closeSelf()
    end
end

return RoomSeasonStartDialog