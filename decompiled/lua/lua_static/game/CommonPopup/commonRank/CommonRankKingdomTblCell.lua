--玩家排行TableViewCell
local PlayerCellView = Drequire("game.CommonPopup.commonRank.CommonRankPlayerTblCell")
local CommonRankKingdomTblCell = class("CommonRankKingdomTblCell", PlayerCellView)

function CommonRankKingdomTblCell:create(idx)
    local view = CommonRankKingdomTblCell.new()
    Drequire("game.CommonPopup.commonRank.CommonRankPlayerTblCell_ui"):create(view, 0)
    return view
end

function CommonRankKingdomTblCell:refreshViewByType(info, type)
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

        local str = nil

        -- if info.hideKing == "1" or info.data.anonymous_state == 1 then
        if self:isHideKing() then
            str = getLang("9800069") -- 9800069=王国信息已隐藏
        else
            str = ""
            if info.data.name and info.data.name ~= "" then
                str = str .. info.data.name
            end
            str = getLang("110023", str)
        end

        if str then
            self.ui.m_pNameLabel:setString(str)
        end

        self.ui.m_headNode:removeAllChildren()

        if not self:isHideKing() then
            local bPath = CCCommonUtilsForLua:call("getCountryIconByName", info.data.banner or "")
            local banner = CCLoadSprite:call("createSprite", bPath)
            CCCommonUtilsForLua:call("setSpriteMaxSize", banner, 68, true)
            self.ui.m_headNode:addChild(banner)
        end
    end
end

function CommonRankKingdomTblCell:onClickPicBtn(pSender, event)
    -- if self.m_info and self.m_info.hideKing == "1" or self.m_info.data.anonymous_state == 1 then
    if self:isHideKing() then
        return
    end
    if self.parent and self.parent.openKingdomViewByRankInfo then
        self.parent:openKingdomViewByRankInfo(self.m_info)
    end
end

function CommonRankKingdomTblCell:isHideKing()
    local info = self.m_info
    if not info or not info.data then
        return true
    end
    if not info.config or not info.config.getAnonymousOpen or not info.config:getAnonymousOpen() then
        return false
    end
    if not info.isSelf and (info.hideKing == "1" or tonumber(info.data.anonymous_state) == 1) then
        -- if self.m_info and not self.isSelfFixed and (self.m_info.hideKing == "1" or self.m_info.data.anonymous_state == 1) then
        return true
    end
    return false
end

return CommonRankKingdomTblCell
