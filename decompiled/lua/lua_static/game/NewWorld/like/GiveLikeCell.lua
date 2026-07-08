local GiveLikeCell = class("GiveLikeCell",
    function()
        return CCTableViewCell:new()
    end
)

function GiveLikeCell:create()
    local cell = GiveLikeCell.new()
    Drequire("game.NewWorld.like.GiveLikeCell_ui"):create(cell)
    return cell
end

function GiveLikeCell:refreshCell(info , idx)  
    --头像
    local picPath = info.kingHeadIcon
    if (picPath == "") then
        picPath = "g044.png"
    else
        picPath = picPath .. ".png"
    end

    --头像和头像框
    self.ui.m_iconNode:removeAllChildren()
    local frameID = CCCommonUtilsForLua:call("getPropByIdGroup","status",info.kingHeadBox,"frameID")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, picPath, frameID, 0, 68)--info.kingHeadBox
    self.ui.m_iconNode:addChild(headIcon)

    --名字
    self.ui.m_nameLabel:setString(info.kingName)

    --服务器
    self.ui.m_servLabel:setString("#" .. info.serverId)

    --赛季
    self.ui.m_seasonLabel:setString("S" .. info.seasonId)
end

return GiveLikeCell