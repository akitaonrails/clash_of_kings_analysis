local TeamListCell = class("TeamListCell", cc.TableViewCell)

function TeamListCell:create()
    local cell = TeamListCell.new()
    Drequire("game.worldCraft.match.TeamListCell_ui"):create(cell, 0)
    return cell
end

function TeamListCell:refreshCell(info, idx)
    self.info = info

    local captainName = self:getCaptainName()
    self.ui.m_nameLabel:setString(getLang("45000331", captainName))
    self.ui.m_powerLabel:setString(getLang("45000263", CC_CMDITOA(info.power)))

    local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(info.banner)
    local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    local sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_bannerIcon:setSpriteFrame(sf)
    end

    self.ui.m_applyBtn:setSwallowsTouches(false)

    self.ui:setTableViewDataSource("m_listView", info.members)

    if atoi(info.state) == 0 then
        self.ui.m_applyBtn:setVisible(true)
        self.ui.m_cancelBtn:setVisible(false)
    else
        self.ui.m_applyBtn:setVisible(false)
        self.ui.m_cancelBtn:setVisible(true)
    end

    local str = getLang("101284", info.now, info.max)
    self.ui.m_memberCntText:setString(str)
end

function TeamListCell:getCaptainName()
    for _, member in ipairs(self.info.members) do
        if member.captain == "1" then
            return member.name
        end
    end

    return ""
end

function TeamListCell:onClickApply()
    if self.info.applyCb then
        self.info.applyCb(self.info.uuid)
    end
end

function TeamListCell:onClickCancel()
    if self.info.cancelCb then
        self.info.cancelCb(self.info.uuid)
    end
end

function TeamListCell:tableCellTouched(tab, cell)
    -- if cell.info.uid then
    --     local dict = CCDictionary:create()
    --     dict:setObject(CCString:create("RoleInfoView"), "name")
    --     dict:setObject(CCString:create(cell.info.uid), "uid")
    --     LuaController:call("openPopViewInLua", dict)
    -- end
end

return TeamListCell