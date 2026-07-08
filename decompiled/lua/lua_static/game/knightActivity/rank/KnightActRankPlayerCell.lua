--玩家排行TableViewCell
local KnightActRankPlayerCell = class("KnightActRankPlayerCell",
    function()
        return cc.Layer:create()
    end
)

function KnightActRankPlayerCell:create(idx)
    local view = KnightActRankPlayerCell.new()
    utils.getExtendClass("Template_ui"):create(view,"KnightActRankPlayerCell.ccbi",0,nil,true,{"onClickPicBtn","onMoreButtonClick","onClickInfoBtn"})    
    return view
end

function KnightActRankPlayerCell:refreshViewByType(info, type)
    -- dump(info,"hxq info is ")
    if not info.data then
        return
    end
    if type == 1 then
        local rankStr = "0"
        if info.data.rank and info.data.rank ~= "" then
            rankStr = info.data.rank
        end
        if (tonumber(rankStr) or 0) <= 0 then
            rankStr = getLang("150290")
        end
        self.ui.m_rankLabel:setPositionY(0)
        self.ui.m_rankLabel:setString(rankStr)
        local totalScore = tonumber(info.data.totalScore) or 0
        self.ui.m_numLabel:setString(CC_CMDITOAL(totalScore))
        --骑士称号
        if info.data.knightTitle then
            self.ui.m_titleLabel:setString(info.data.knightTitle)
        end
        --骑士icon
        if info.data.knightIcon then
            local icon_spr = CCLoadSprite:createSprite(info.data.knightIcon)
            self.ui.m_titleIconNode:removeAllChildren()
            self.ui.m_titleIconNode:addChild(icon_spr)
            CCCommonUtilsForLua:setSpriteMaxSize(icon_spr, 50, true)
        end
        local lastUpgradeTime = atoi(info.data.lastUpgradeTime)/1000
        if lastUpgradeTime > 0 then
            local ymdThumb = CCCommonUtilsForLua:call("timeStampToYMD", lastUpgradeTime)
            self.ui.m_sTimeLabel:setString(ymdThumb)
        end        

        -- 玩家是否隐藏名字
        -- if not info.isSelf and (info.hideKing == "1" or info.data.anonymous_state == 1 or not info.data) then
        if self:isHideKing() then
            self.ui.m_pNameLabel:setString(getLang("140473")) -- 140473=领主ID已隐藏
        else
            local str = info.data.name
            if info.data.abbr and info.data.abbr ~= "" then
                str = "(" .. info.data.abbr .. ") " .. str
            end
            self.ui.m_pNameLabel:setString(str)
        end

        local str = nil
        if self:isHideKing() then
            str = ""
        else
            str = getLang("138027") .. ": " -- 138027=王国
            if info.data.sid and info.data.sid ~= "" then
                local serverId = resetGreenServerId(info.data.sid)                               
                str = str .. serverId 
            end
        end

        if str then
            self.ui.m_sNumLabel:setString(str)
        end

        self.ui.m_headNode:removeAllChildren()

        if not self:isHideKing() then
            local pic = info.data and info.data.pic
            if not pic or pic == "0" then
                pic = "g044.png"
            else
                pic = pic .. ".png"
            end
            local head = CCLoadSprite:call("createSprite", pic)
            head:setScale(0.5)
            self.ui.m_headNode:addChild(head)
            local picVer = tonumber(info.data and info.data.picVer or 0)
            local uid = info.data.uid
            local picfraId = info.data and info.data.picfraId
            picfraId = picfraId or ""
            
            local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 68)
            self.ui.m_headNode:addChild(headIcon)
        end

    elseif type == 2 then
        if info.data.dataType == 1 then
            self.ui.m_moreTxt:setString(getLang("221126"))
        else -- if self.m_info.dataType == 2 then
            self.ui.m_moreTxt:setString(getLang("221127"))
        end
    elseif type == 3 then
        self.ui.m_tNameLabel:setString(info.data.name)
        self.ui.m_tPowerLabel:setString(info.data.power)
        self.ui.m_tServerLabel:setString(info.data.server)
        -- self.ui.m_tipsLabel:setString(info.data.tips)
    elseif type == 4 then
        local tbl = info.data.rankList
        for idx = 1, 3 do
            local oneInfo = tbl and tbl[idx]
            if oneInfo then
                oneInfo.config = info.config
            end
            self.ui["m_rankNode" .. idx]:removeAllChildren()
            local path = info.data.luaFile
            local rankNode = Drequire(path):create(idx, oneInfo, self.parent)
            self.ui["m_rankNode" .. idx]:addChild(rankNode)
        end
        if self.ui.m_pLabelTTF152 then
            self.ui.m_pLabelTTF152:setString(getLang("682224"))
        end
    end
end

function KnightActRankPlayerCell:refreshCell(info, idx)
    -- self.ui.m_tipsLabel:setString(getLang("221125"))
    if nil == info or type(info) ~= "table" then
        return
    end
    self.m_info = info
    self.parent = info.parent
    local type = info.type or 1

    local cells = {
        self.ui.m_rankCellRoot,
        self.ui.m_moreRoot,
        self.ui.m_rankTitleRoot,
        self.ui.m_top3RankRoot
    }
    for _, v in ipairs(cells) do
        v:setVisible(false)
    end
    cells[type]:setVisible(true)
    local size = cells[type]:getContentSize()
    self:setContentSize(size)
    self.cellSize = size
    self:refreshViewByType(info, type)
end

function KnightActRankPlayerCell:cellSizeForTable(tv, idx)
    if not self.cellSize then
        return self:getContentSize()
    else
        return self.cellSize
    end
end

function KnightActRankPlayerCell:onClickPicBtn(pSender, event)
    -- if self.m_info.hideKing == "1" or self.m_info.data.anonymous_state == 1 then
    if self:isHideKing() then
        return
    end

    if self.m_info.data.uid then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("GeneralsPopupView"), "name")
        dict:setObject(CCString:create(self.m_info.data.uid), "uid")
        LuaController:call("openPopViewInLua", dict)
    end
end

function KnightActRankPlayerCell:onMoreButtonClick(pSender, event)
    if self.m_info.data.getMoreRank then
        self.m_info.data.getMoreRank()
    end
end

function KnightActRankPlayerCell:isHideKing()
    return false
end

function KnightActRankPlayerCell:onClickInfoBtn()
    if self.m_info.data.showInfoView then
        self.m_info.data.showInfoView()
    end
end

return KnightActRankPlayerCell