local HistoryCell = class("HistoryCell", cc.TableViewCell)

function HistoryCell:create()
    local cell = HistoryCell.new()
    Drequire("game.worldCraft.duel.HistoryCell_ui"):create(cell, 0)
    return cell
end

function HistoryCell:ctor()
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function HistoryCell:refreshCell(info, idx)
    local player = info.player
    table.sort(player, self.ctrl.sortByCamp)

    self.ui.m_text1:setString(getLang("45000339"))
    self.ui.m_text2:setString(getLang("45000339"))

    self.ui.m_campBg1:setVisible(false)
    self.ui.m_campBg2:setVisible(false)

    for _, data in ipairs(player) do
        local index = atoi(data.camp)

        self.ui["m_campBg" .. index]:setVisible(data.win == "1")
        self.ui["m_text" .. index]:setString(data.name)

        local info_pic      = data.pic
        local info_picVer   = atoi(data.picVer)
        local info_uid      = data.uid
        local info_picfraId = data.picfraId or "" 

        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 80)				
        self.ui["m_iconNode" .. index]:removeAllChildren()
        self.ui["m_iconNode" .. index]:addChild(headIcon)

        local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(data.banner)
        local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
        local sf = CCLoadSprite:call("loadResource", banner)
        if sf then
            self.ui["m_bannerIcon" .. index]:setSpriteFrame(sf)
        end
    end
end

return HistoryCell
