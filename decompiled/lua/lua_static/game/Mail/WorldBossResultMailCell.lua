local WorldBossResultMailCell = class("WorldBossResultMailCell",function ( )
    return CCTableViewCell:new()
end)
-- WorldBossResultMailCell
function WorldBossResultMailCell:create()
    local cell = WorldBossResultMailCell.new()
    Drequire("game.Mail.WorldBossResultMailCell_ui"):create(cell)
    return cell
end  

function WorldBossResultMailCell:refreshCell(info,rwded)
    local vector1 = splitString(info, ",")
    local type = 0
    local value = 0
    local num = 0
    if #vector1 >= 3 then
        type = RewardController:call("getTypeByName", vector1[1])
        value = tonumber(vector1[2])
        num = tonumber(vector1[3])
    end
    self.ui.m_rwdPicNode:removeAllChildren()
    if type == RewardTypeConfig.R_GOODS then
        CCCommonUtilsForLua:call("createGoodsIcon", value, self.ui.m_rwdPicNode, CCSize(85, 85))
    else
        local name = RewardController:call("getPicByType", type, -1)
        local spr = CCLoadSprite:createSprite(name,type)
        self.ui.m_rwdPicNode:addChild(spr)
        CCCommonUtilsForLua:call('setSpriteMaxSize', spr, 85, true)
    end
    self.ui.m_rwdNum:setString(tostring(num))
    self:refreshCover(rwded)
end 

function WorldBossResultMailCell:refreshCover(isShow)
    self.ui.m_rwdCover:setVisible(isShow) --领过奖，图片显示灰色
end

return WorldBossResultMailCell