local SelectCell = class("SelectCell", cc.TableViewCell)

function SelectCell:create()
    local cell = SelectCell.new()
    Drequire("game.worldCraft.duel.SelectCell_ui"):create(cell, 0)
    return cell
end

function SelectCell:refreshCell(info, idx)
    self.info = info

    local info_pic      = info.pic
	local info_picVer   = atoi(info.picVer)
	local info_uid      = info.uid
	local info_picfraId = info.picfraId or ""
	
	local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 100)				
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(headIcon)

    self.ui.m_text1:setString(getLang("108595", info.name, ""))
    self.ui.m_text2:setString(getLang("45000232", info.level))
    self.ui.m_text3:setString(getLang("45000233", CC_CMDITOA(info.power)))

    self:refreshSelect()
end

function SelectCell:refreshSelect()
    if self.info.scb then
        local beSelected = self.info.scb(self.info.uid)
        self.ui.m_selectSp:setVisible(beSelected)
    end
end

function SelectCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "msg.craft.select")
end

function SelectCell:onExit()
    unregisterScriptObserver(self, "msg.craft.select")
end

return SelectCell
