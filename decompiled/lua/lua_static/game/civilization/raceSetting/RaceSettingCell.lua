local iconWidth = 70
local heightAdd = 20
-------------------------------------------- RaceSettingCell Start --------------------------------------------
local RaceSettingCell = class("RaceSettingCell", function()
    return cc.Layer:create()
end)

function RaceSettingCell:create(idx)
    local ret = RaceSettingCell.new()
    Drequire("game.civilization.raceSetting.RaceSettingCell_ui"):create(ret)
    return ret
end

function RaceSettingCell:refreshCell(info , idx)
    if info and info.desc and info.name and info.icon and info.type and info.special then
        local spr = CCLoadSprite:call("createSprite", info.icon .. ".png")
        if spr then
            self.ui.m_otherPicNode:removeAllChildren()
            self.ui.m_otherPicNode:addChild(spr)
        end
        self.ui.m_nameLabel:setString(getLang(info.name))

        --hyper
        local dateLabel = IFHyperlinkText:call("create","<s 18><c ad9d42ff>"..getLang(info.special) .. "<n> <n>" .. "<c dededeff>" .. getLang(info.desc),cc.size(370,0), false, false)
        dateLabel:setAnchorPoint(cc.p(0,1))
        dateLabel:setTag(999)
        dateLabel:setPosition(cc.p(15,190))
        self.ui.node_common:removeChildByTag(999)
        self.ui.node_common:addChild(dateLabel)
        
        local labelHeight = dateLabel:getContentSize().height 
        local bgWidth = self.ui.m_midDesSprite:getContentSize().width
        local bgHeight= self.ui.m_midDesSprite:getContentSize().height 
        local deltaHeight = 0
        if labelHeight > 200 then
            deltaHeight = labelHeight - bgHeight + heightAdd
        end
        bgHeight = bgHeight + deltaHeight
        self.ui.node_common:setPositionY(deltaHeight)
        if tonumber(info.type) == 1 then
            self.ui.node_jp:setVisible(false)
            self.ui.node_vik:setVisible(false)
            self.ui.node_mid:setVisible(true)
            self.ui.node_cn:setVisible(false)
            self.ui.node_arab:setVisible(false)
            self.ui.m_midDesSprite:setContentSize(cc.size(bgWidth , bgHeight))
            self.ui.node_mid:setPositionY(deltaHeight)
        elseif tonumber(info.type) == 2 then
            self.ui.node_jp:setVisible(false)
            self.ui.node_vik:setVisible(true)
            self.ui.node_mid:setVisible(false)
            self.ui.node_cn:setVisible(false)
            self.ui.node_arab:setVisible(false)
            self.ui.m_vikDesSprite:setContentSize(cc.size(bgWidth , bgHeight))
            self.ui.node_vik:setPositionY(deltaHeight)
        elseif tonumber(info.type) == 3 then
            self.ui.node_jp:setVisible(true)
            self.ui.node_vik:setVisible(false)
            self.ui.node_mid:setVisible(false)
            self.ui.node_cn:setVisible(false)
            self.ui.node_arab:setVisible(false)
            self.ui.m_jpDesSprite:setContentSize(cc.size(bgWidth , bgHeight))
            self.ui.node_jp:setPositionY(deltaHeight)
        elseif tonumber(info.type) == 4 then
            self.ui.node_jp:setVisible(false)
            self.ui.node_vik:setVisible(false)
            self.ui.node_mid:setVisible(false)
            self.ui.node_cn:setVisible(true)
            self.ui.node_arab:setVisible(false)
            self.ui.m_jpDesSprite:setContentSize(cc.size(bgWidth , bgHeight))
            self.ui.node_jp:setPositionY(deltaHeight)
        elseif tonumber(info.type) == 5 then
            self.ui.node_jp:setVisible(false)
            self.ui.node_vik:setVisible(false)
            self.ui.node_mid:setVisible(false)
            self.ui.node_cn:setVisible(false)
            self.ui.node_arab:setVisible(true)
            self.ui.m_jpDesSprite:setContentSize(cc.size(bgWidth , bgHeight))
            self.ui.node_arab:setPositionY(deltaHeight)
        end
    end
end

function RaceSettingCell:onEnter()
end

function RaceSettingCell:onExit()
end


-------------------------------------------- RaceSettingCell End --------------------------------------------

return RaceSettingCell