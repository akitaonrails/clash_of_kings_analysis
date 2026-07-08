local DragonBattleRewardCell1 = class("DragonBattleRewardCell1", cc.TableViewCell)

function DragonBattleRewardCell1:create()
    local cell = DragonBattleRewardCell1.new()
    Drequire("game.dragonBattle.DragonBattleRewardCell1_ui"):create(cell, 0)
    return cell
end

function DragonBattleRewardCell1:refreshCell(info, idx)
    self.info = info
    self.idx = idx

    if self.info.title1 then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_rewardNode2:setVisible(false)
        self.ui.m_arrowSp:setVisible(self.info.showType == 1)
        self.ui.m_bg1:setVisible(false)
        self.ui.m_bg2:setVisible(true)
        self.ui.m_titleLabel1:setVisible(true)
        self.ui.m_titleLabel2:setVisible(false)
        self.ui.m_titleLabel1:setString(self.info.title1)
        if self.info.open then
            self.ui.m_arrowSp:setRotation(90)
        else
            self.ui.m_arrowSp:setRotation(0)
        end

        self:setLabelTime(self.info)

    elseif self.info.title2 then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_rewardNode2:setVisible(false)
        self.ui.m_arrowSp:setVisible(true)
        self.ui.m_bg1:setVisible(true)
        self.ui.m_bg2:setVisible(false)
        self.ui.m_titleLabel1:setVisible(false)
        self.ui.m_titleLabel2:setVisible(true)
        self.ui.m_titleLabel2:setString(self.info.title2)

        if self.info.offset then
            self.ui.m_titleLabel2:setPositionX(68)
            self.ui.m_bg1:setVisible(false)
            self.ui.m_bg2:setVisible(true)
        else
            self.ui.m_titleLabel2:setPositionX(18)
        end

        if self.info.fontSize then
            self.ui.m_titleLabel2:setSystemFontSize(self.info.fontSize)
        end

        if self.info.open then
            self.ui.m_arrowSp:setRotation(90)
        else
            self.ui.m_arrowSp:setRotation(0)
        end

        self:setLabelTime(self.info)

    else
        self.ui.m_titleNode:setVisible(false)
        local parent = self.ui.m_iconNode
        local nameLabel = self.ui.m_nameLabel
        local numLabel = self.ui.m_numLabel
        if self.info.des then
            self.ui.m_rewardNode:setVisible(false)
            self.ui.m_rewardNode2:setVisible(true)
            self.ui.m_iconNode2:removeAllChildren()
            parent = self.ui.m_iconNode2
            nameLabel = self.ui.m_nameLabel2
            numLabel = self.ui.m_numLabel2
            -- self.ui.m_nameLabelDes:setString(self.info.des)
            self.ui.m_nameLabelDes2:setString(self.info.des2)
        else
            self.ui.m_rewardNode:setVisible(true)
            self.ui.m_rewardNode2:setVisible(false)
            self.ui.m_iconNode:removeAllChildren()
        end

        local name = ""
        local icon  = ""

        local rewardType = tonumber(info.type) or 0
        --MyPrint("rewardType", rewardType)
        local value = tonumber(info.value) or 0
        local id = 0
        if rewardType == RewardTypeConfig.R_GOODS then
            local valueObj = info.value
            id = tonumber(valueObj.id) or 0
            name = RewardController:call("getNameByType", rewardType, id)
            icon = RewardController:call("getPicByType", rewardType, id)
            value = tonumber(valueObj.num) or 0
        elseif rewardType == RewardTypeConfig.R_EFFECT then
            name = CCCommonUtilsForLua:call("getNameById", tostring(value))
            if name == "" then
                if value == 502600 then
                name = getLang("138074")
                elseif value == 502601 then
                name = getLang("138075")
                elseif value == 502602 then
                name = getLang("138076")
                end
            end

            icon = CCCommonUtilsForLua:call("getICon", tostring(value))
            value = 1
        else
            if rewardType == RewardTypeConfig.R_DRAGON_MODEL then
                name = getLang("140357")
            elseif rewardType == RewardTypeConfig.R_DRAGON_RING then
                name = getLang("140358")
            else 
                name = RewardController:call("getNameByType", rewardType, id)
            end

            icon = RewardController:call("getPicByType", rewardType, value)
        end

        nameLabel:setString(name)

        local t = "X" .. CC_CMDITOA(value)
        if rewardType == RewardTypeConfig.R_EFFECT then t = "" end
        numLabel:setString(t)

        local color = 2
        if rewardType == RewardTypeConfig.R_GOODS then
            local toolInfo = ToolController:call("getToolInfoByIdForLua", id)
            if toolInfo then
                color = toolInfo:getProperty("color")
            end
        elseif (rewardType == RewardTypeConfig.R_EFFECT or rewardType == RewardTypeConfig.R_CRYSTAL or rewardType == RewardTypeConfig.R_WIN_POINT 
        or rewardType == RewardTypeConfig.R_GOLD or rewardType == RewardTypeConfig.R_DRAGON_MODEL or rewardType == RewardTypeConfig.R_DRAGON_RING) then
            color = 5
        end
        --MyPrint("DragonWorldCupRewardCell color", color)
        local colorBg = CCCommonUtilsForLua:call("getToolBgByColor", color)
        local iconBg = CCLoadSprite:call("createSprite", colorBg)
        CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 60, true)
        parent:addChild(iconBg, -100)

        local spr = CCLoadSprite:call("createSprite", icon)
        CCCommonUtilsForLua:setSpriteMaxSize(spr, 50)
        parent:addChild(spr)
    end
end

function DragonBattleRewardCell1:setLabelTime(info)
    if info.time then
        if info.title1 then
            self.ui.m_lbTime2:setVisible(false)
            self.ui.m_lbTime1:setVisible(true)
            self.ui.m_titleNode:setPositionY(40)
        else
            self.ui.m_lbTime1:setVisible(false)
            self.ui.m_lbTime2:setVisible(true)
        end
    else
        self.ui.m_bgTime:setVisible(false)
        self.ui.m_lbTime1:setVisible(false)
        self.ui.m_lbTime2:setVisible(false)
        self.ui.m_titleNode:setPositionY(0)
    end
end

function DragonBattleRewardCell1:setTimeStr(str)
    self.ui.m_lbTime1:setString(str)
    self.ui.m_lbTime2:setString(str)
end

return DragonBattleRewardCell1