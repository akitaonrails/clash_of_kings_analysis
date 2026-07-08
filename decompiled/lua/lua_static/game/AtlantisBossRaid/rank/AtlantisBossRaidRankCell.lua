

local AtlantisBossRaidRankCell = class("AtlantisBossRaidRankCell", cc.Layer)

function AtlantisBossRaidRankCell:create()
    local ret = AtlantisBossRaidRankCell.new()
    Drequire("game.AtlantisBossRaid.rank.AtlantisBossRaidRankCell_ui"):create(ret)

    return ret
end

function AtlantisBossRaidRankCell:refreshCell(info , idx)
    self.m_info = info
    self.m_index = tonumber(info.rank)

    --处理名次
    self.m_numText:setVisible(false)
    self.m_numspr1:setVisible(false)
    self.m_numspr2:setVisible(false)
    self.m_numspr3:setVisible(false)

    if(self.m_index==0) then
        self.m_numspr1:setVisible(true)
    elseif(self.m_index==1) then
        self.m_numspr2:setVisible(true)
    elseif(self.m_index==2) then
        self.m_numspr3:setVisible(true)
    else
        self.m_numText:setVisible(true)
        self.m_numText:setString(CC_ITOA(self.m_index+1))
    end

    --处理联盟头像
    local info_icon = self.m_info.icon
    local pic
    if (info_icon=="") then
        pic = CCLoadSprite:call("createSprite", "Allance_flay.png")
        pic:setScale(0.6)
        self.m_headNode:addChild(pic)
        pic:setPosition(self.fixedSize.width * 0.5, self.fixedSize.height * 0.5)
    else
        local mpic = info_icon .. ".png"
        local flag = AllianceFlagPar:call("create", mpic)
        local flagLayer = tolua.cast(flag, "cc.Layer")
        flagLayer:setScale(0.6)
        self.m_headNode:addChild(flagLayer)
        flagLayer:setPosition(self.fixedSize.width * 0.5, self.fixedSize.height * 0.5)
    end

    --处理联盟名称
    local info_abbr = self.m_info.abbr
    local info_alliancename = self.m_info.allianceName
    local name = "(" .. info_abbr .. ")" .. info_alliancename
    self.m_allianceLabel:setString(name)

    --处理层数
    self.m_levelLabel:setString(self.m_info.score)

    --处理时间
    self.m_timeLabelRank:setString(CC_SECTOA(self.m_info.updateTime))
end


return AtlantisBossRaidRankCell