
local CallFriendsPointRewardListCell = class("CallFriendsPointRewardListCell", 
    function()
        return cc.Layer:create()
    end
)

function CallFriendsPointRewardListCell:create()
    local view = CallFriendsPointRewardListCell.new()
    Drequire("game.activity.CallFriends.CallFriendsPointRewardListCell_ui"):create(view)
    return view
end

function CallFriendsPointRewardListCell:refreshCell(info, idx)

    self.ui.m_listName:setString(info.friendName)
    local shipLangId = "9700333"
    if info.depth == "2" then
        shipLangId = "9700334"
    end

    self.ui.m_listRelation:setString(getLang(shipLangId))
    self.ui.m_listLevel:setString(info.mbLevel)
    self.ui.m_listServer:setString(info.friendServerId)
    -- self.ui.m_listRebate:setString(info.proportion)
    self.ui.m_listPoint:setString(info.showRebateScore)
end


function CallFriendsPointRewardListCell:onEnter()
     MyPrint("CallFriendsPointRewardListCell:onEnter")
end

function CallFriendsPointRewardListCell:onExit()
end

return CallFriendsPointRewardListCell