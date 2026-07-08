local PlayerCell = class("PlayerCell", cc.TableViewCell)

function PlayerCell:create()
    local cell = PlayerCell.new()
    Drequire("game.worldCraft.match.PlayerCell_ui"):create(cell, 0)
    cell.ui.m_iconBtn:setSwallowsTouches(false)

    return cell
end

function PlayerCell:refreshCell(info, idx)
    self.info = info

    local info_pic      = info.pic
	local info_picVer   = atoi(info.picVer)
	local info_uid      = info.uid
	local info_picfraId = info.picfraId or ""
	
	local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 75)				
    headIcon:removeChildByTag(666)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(headIcon)

    if info.captain == "1" then
        self.ui.m_capStar:setVisible(true)
    else
        self.ui.m_capStar:setVisible(false)
    end
end

function PlayerCell:onClickIcon()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(self.info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
end

return PlayerCell