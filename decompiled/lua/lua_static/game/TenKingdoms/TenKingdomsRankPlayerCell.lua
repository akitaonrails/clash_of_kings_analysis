--十大王国 王国榜 王国排行TableViewCell
local PlayerCellView = Drequire("game.CommonPopup.commonRank.CommonRankPlayerTblCell")
local TenKingdomsRankPlayerCell = class("TenKingdomsRankPlayerCell", PlayerCellView)

function TenKingdomsRankPlayerCell:create(idx)
    local view = TenKingdomsRankPlayerCell.new()
    Drequire("game.CommonPopup.commonRank.CommonRankPlayerTblCell_ui"):create(view, 0)
    return view
end

function TenKingdomsRankPlayerCell:refreshViewByType(info, type)
    self.info = info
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
        local kingName =  info.data.kingName ~= "" and info.data.kingName or getLang("682328")
        self.ui.m_sNumLabel:setString(getLang("110025", kingName))
       

        local str = nil

        -- if info.hideKing == "1" or info.data.anonymous_state == 1 then
        if self:isHideKing() then
            str = getLang("9800069") -- 9800069=王国信息已隐藏
        else
            str = getLang("110023", info.data.id)
        end

        if str then
            self.ui.m_pNameLabel:setString(str)
        end

        self.ui.m_headNode:removeAllChildren()

        if not self:isHideKing() then
            local pic = info.data.pic ~= "" and info.data.pic or "g044.png"
            local picVer = tonumber( info.data.picVer or 0)
            local uid = info.data.uid
            local picfraId =  info.data.picfraId
            picfraId = picfraId or ""
            
            local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 68)
            self.ui.m_headNode:addChild(headIcon)
        end
    end
end


function TenKingdomsRankPlayerCell:onClickPicBtn(pSender, event)
    -- if self.m_info.hideKing == "1" or self.m_info.data.anonymous_state == 1 then
    if self:isHideKing() then
        return
    end
    require("game.TenKingdoms.TenKingdomsController").getInstance():openSendView(self.info.data.sid)
end
function TenKingdomsRankPlayerCell:isHideKing()
    return false
end
return TenKingdomsRankPlayerCell
