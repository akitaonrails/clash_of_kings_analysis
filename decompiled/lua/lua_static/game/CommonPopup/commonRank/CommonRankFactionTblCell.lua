--玩家排行TableViewCell
-- local tblCell = Drequire("game.CommonPopup.commonRank.CommonRankKingdomTblCell")
-- local CommonRankFactionTblCell = class("CommonRankFactionTblCell", tblCell)

local PlayerCellView = Drequire("game.CommonPopup.commonRank.CommonRankPlayerTblCell")
local CommonRankFactionTblCell = class("CommonRankFactionTblCell", PlayerCellView)

function CommonRankFactionTblCell:create(idx)
    local view = CommonRankFactionTblCell.new()
    Drequire("game.CommonPopup.commonRank.CommonRankPlayerTblCell_ui"):create(view, 0)
    return view
end

function CommonRankFactionTblCell:refreshViewByType(info, type)
    if type ~= 1 then
        self.super.refreshViewByType(self, info, type)
    else
        local rankStr = "0"
        if info.data.rank and info.data.rank ~= "" then
            rankStr = info.data.rank
        end
        local showSearch = info.showSearch
        if (tonumber(rankStr) or 0) <= 0 then
            rankStr = getLang("150290")
            showSearch = false
        end
        if not showSearch then
            self.ui.m_rankLabel:setPositionY(0)
            self.ui.m_searchBtn:setVisible(false)
        end
        self.ui.m_rankLabel:setString(rankStr)
        local _score = tonumber(info.data.score) or 0
        self.ui.m_numLabel:setString(CC_CMDITOAL(_score))

        if info.data.kingName and info.data.kingName ~= "" then
            self.ui.m_sNumLabel:setVisible(true)
            self.ui.m_sNumLabel:setString(getLang("110025", info.data.kingName))
        else
            self.ui.m_sNumLabel:setVisible(false)
        end

        local str = ""
        if info.data.name and info.data.name ~= "" then
            str = str .. info.data.name
        end

        if str then
            self.ui.m_pNameLabel:setString(str)
        end

        self.ui.m_headNode:removeAllChildren()
        local spr = require("game.NewWorld.FactionController").getInstance():getAvatarIcon(tonumber(info.data.avatar))
        spr:setScale(0.26)
        spr:setPositionY(-5)
        self.ui.m_headNode:addChild(spr)

    end
end

-- function CommonRankFactionTblCell:onClickPicBtn(pSender, event)
--     -- if self.m_info and self.m_info.hideKing == "1" or self.m_info.data.anonymous_state == 1 then
--     if self:isHideKing() then
--         return
--     end
--     if self.parent and self.parent.openKingdomViewByRankInfo then
--         self.parent:openKingdomViewByRankInfo(self.m_info)
--     end
-- end

-- function CommonRankFactionTblCell:isHideKing()
--     local info = self.m_info
--     if not info or not info.data then
--         return true
--     end
--     if not info.config or not info.config.getAnonymousOpen or not info.config:getAnonymousOpen() then
--         return false
--     end
--     if not info.isSelf and (info.hideKing == "1" or tonumber(info.data.anonymous_state) == 1) then
--         -- if self.m_info and not self.isSelfFixed and (self.m_info.hideKing == "1" or self.m_info.data.anonymous_state == 1) then
--         return true
--     end
--     return false
-- end

return CommonRankFactionTblCell
