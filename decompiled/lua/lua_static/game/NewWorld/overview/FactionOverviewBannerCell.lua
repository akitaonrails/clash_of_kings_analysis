-- @Description: 纷争战场 总览页面banner cell
local FactionOverviewBannerCell = class("FactionOverviewBannerCell", function()
    return CCTableViewCell:new()
end)

function FactionOverviewBannerCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionOverviewBannerCell.ccbi",0,nil,true)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
end

function FactionOverviewBannerCell:refresh(param)
    local bannerData = param.params
    if bannerData then
        local picFrame = utils.getSafeSpriteFrame(bannerData[1]..'.png',"clash_overview_bg_02.png")
        if picFrame then
            self.ui.m_bgSpr:setSpriteFrame(picFrame)
        end
        self.ui.m_txt:setString(getLang(bannerData[2]))
    end
end

return FactionOverviewBannerCell