local RecordCell = class("RecordCell", cc.TableViewCell)

local ResultMap = 
{
    "45000272", --+{0}(王座占领)
    "45000273", --+{0}(积分领先)
    "45000275", --+{0}(王座失败)
    "45000274", --+{0}(积分落败)
}

function RecordCell:create()
    local cell = RecordCell.new()
    Drequire("game.worldCraft.match.RecordCell_ui"):create(cell, 0)
    return cell
end

function RecordCell:refreshCell(info, idx)
    self.info = info

    local resultDialog = ResultMap[atoi(info.result)]
    self.ui.m_resultText:setString(getLang(resultDialog, CC_CMDITOA(info.point)))

    if resultDialog == "45000272" or resultDialog == "45000273" then
        self.ui.m_winSp:setVisible(true)
        self.ui.m_loseSp:setVisible(false)
    else
        self.ui.m_winSp:setVisible(false)
        self.ui.m_loseSp:setVisible(true)
    end

    local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(info.banner)
    local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    local sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_bannerIcon:setSpriteFrame(sf)
    end

    self.ui.m_nameLabel:setString(getLang("45000268", info.name))
end

return RecordCell