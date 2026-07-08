local FlowerMemberCell = class("FlowerMemberCell", cc.TableViewCell)

function FlowerMemberCell:create()
    local cell = FlowerMemberCell.new()
    Drequire("game.flower.FlowerMemberCell_ui"):create(cell, 0)
    return cell
end

function FlowerMemberCell:refreshCell(info, idx)
    self.info = info

    self.ui.m_text1:setString(info.name)
    self.ui.m_text2:setString(CC_CMDITOA(atoi(info.beautyValue)))

    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, info.pic, info.picfraId, atoi(info.picVer), 58)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(headIcon)
end

return FlowerMemberCell