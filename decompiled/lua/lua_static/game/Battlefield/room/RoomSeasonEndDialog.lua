--[[ 
    赛季介绍对话框
    @author: Awen
    @date: 2021-09-08
 ]]
local RoomSeasonEndDialog = class("RoomSeasonEndDialog", function() return PopupBaseView:create() end)

function RoomSeasonEndDialog.create(dialogId)
    local view = RoomSeasonEndDialog.new()
    Drequire("game.Battlefield.room.RoomSeasonEndDialog_ui"):create(view, 0)
    view:initView()
    return view
end

function RoomSeasonEndDialog:initView(dialogId)
    registerTouchHandler(self)
end

-------------------------------------------------------------- 
function RoomSeasonEndDialog:onTouchBegan(x, y)
    return true
end

function RoomSeasonEndDialog:onTouchMoved(x, y)
end

function RoomSeasonEndDialog:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_layerBg, x, y) then
        self:closeSelf()
    end
end

return RoomSeasonEndDialog