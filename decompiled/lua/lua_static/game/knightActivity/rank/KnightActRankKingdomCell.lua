--玩家排行TableViewCell
local PlayerCellView = Drequire("game.knightActivity.rank.KnightActRankPlayerCell")
local KnightActRankKingdomCell = class("KnightActRankKingdomCell", PlayerCellView)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightActRankKingdomCell:ctor()
    self.rankShowPeople = CCCommonUtilsForLua:isFunOpenByKey(KnightActConstData.rankShowPeople)
end

function KnightActRankKingdomCell:create(idx)
    local view = KnightActRankKingdomCell.new()
    utils.getExtendClass("Template_ui"):create(view,"KnightActRankKingdomCell.ccbi",0,nil,true,{"onClickPicBtn","onMoreButtonClick","onClickInfoBtn"})
    return view
end

function KnightActRankKingdomCell:refreshViewByType(info, type)
    if type == 1 then 
        local rankStr = "0"
        if info.data.rank and info.data.rank ~= "" then
            rankStr = info.data.rank
        end
        self.ui.m_rankLabel:setPositionY(0)
        self.ui.m_rankLabel:setString(rankStr)
        --开关打开，显示
        if self.rankShowPeople then
            local passNum = tonumber(info.data.knightUpgradeNum) or 0
            self.ui.m_passNumLbl:setString(CC_CMDITOAL(passNum))
            local totalNum = tonumber(info.data.knightNum) or 0
            self.ui.m_totalNumLbl:setString(CC_CMDITOAL(totalNum))
        end
        local knightScore = tonumber(info.data.knightScore) or 0
        self.ui.m_scoreLbl:setString(CC_CMDITOAL(knightScore))
        
        --服务器Id
        if info.data.sid and info.data.sid ~= "" then
            self.ui.m_sNumLabel:setString(" "..info.data.sid)
        end

        --王国名称
        local str=""
        if info.data.name and info.data.name ~= "" then
            str = info.data.name
        end
        str = getLang("110023", str)
        self.ui.m_pNameLabel:setString(str)
        --国王名称
        if info.data.kingName and info.data.kingName ~= "" then
            self.ui.m_sTimeLabel:setVisible(true)
            self.ui.m_sTimeLabel:setString(getLang("110025", info.data.kingName))
        else
            self.ui.m_sTimeLabel:setVisible(false)
        end
        if not self.rankShowPeople then
            local bigRrea = cc.rect(0,0,220,20)
            self.ui.m_sTimeLabel:setArea(bigRrea)
            self.ui.m_pNameLabel:setArea(bigRrea)
        end

        self.ui.m_headNode:removeAllChildren()

        if not self:isHideKing() then
            local bPath = CCCommonUtilsForLua:call("getCountryIconByName", info.data.banner or "")
            local banner = CCLoadSprite:call("createSprite", bPath)
            CCCommonUtilsForLua:call("setSpriteMaxSize", banner, 68, true)
            self.ui.m_headNode:addChild(banner)
        end
    elseif type == 3 then
        self.ui.m_tNameLabel:setString(info.data.name)        
        self.ui.m_tScoreLabel:setString(info.data.server)        
        if self.rankShowPeople then
            self.ui.m_tPowerLabel:setString(info.data.power)
            self.ui.m_tServerLabel:setString(info.data.number)
        end
    else
        self.super.refreshViewByType(self, info, type)
    end
end

function KnightActRankKingdomCell:onClickPicBtn(pSender, event)
    if self:isHideKing() then
        return
    end
    if self.parent and self.parent.openKingdomViewByRankInfo then
        self.parent:openKingdomViewByRankInfo(self.m_info)
    end
end

function KnightActRankKingdomCell:isHideKing()
    return false
end

return KnightActRankKingdomCell
