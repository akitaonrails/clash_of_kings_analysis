--[[
--@Description: 节日活动宝箱预览界面Cell
--@Author: HanXiaoQiang
--@Date: 2019-12-10 14:01:19
--@LastEditTime: 2019-12-10 17:57:23
--@LastEditors: HanXiaoQiang
]]

local FestivalLuckyDrawPreCell = class("FestivalLuckyDrawPreCell", function () return CCTableViewCell:new() end)
function FestivalLuckyDrawPreCell:create()
    local cell = FestivalLuckyDrawPreCell.new()
    Drequire("game.FestivalActivities.luckyDraw.FestivalLuckyDrawPreCell_ui"):create(cell)
    return cell	
end

function FestivalLuckyDrawPreCell:refreshCell(info, idx)
    if info and info.title then
        self.ui.m_nodeTitle:setVisible(true)
        self.ui.m_nodeItem:setVisible(false)
        -- 图标
        -- self.ui.m_nodeTitleIcon:removeAllChildren()
        -- 标题
        self.ui.m_labelTitle:setString(getLang(info.title))
    else
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeItem:setVisible(true)

        -- 图标
        self.ui.m_nodeItemIcon:removeAllChildren()
        LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_nodeItemIcon, 60, self.ui.m_labelName, self.ui.m_numLabel, nil, true)
        -- 概率
        if info.rate then
            self.ui.m_labelCount:setString(info.rate.."%")
        else
            self.ui.m_labelCount:setString("")
        end

        --特效
        if info.effect and info.effect == "1" then
            local params = {}	
            params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
            params.tblPositions = {cc.p(38,38),cc.p(38,38),cc.p(38,38)}
            params.isCreateNewParNode = true
            params.scale = 1.5
            local particleNode = self.ui.m_nodeItemIcon:getChildByTag(GOODS_BG_TAG)
            if particleNode then
                particleNode:addChild(createParticlesNode(params))
            end
        end
    end
end

return FestivalLuckyDrawPreCell