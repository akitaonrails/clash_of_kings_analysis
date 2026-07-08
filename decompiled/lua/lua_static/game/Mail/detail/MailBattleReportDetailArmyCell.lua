--[[ 
    战报详情：部队单元
    @author: Awen
    @date: 2020-05-18
 ]]
local MailBattleReportDetailArmyCell = class("MailBattleReportDetailArmyCell", function() return CCLayer:create() end)

function MailBattleReportDetailArmyCell.create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "SoldierTraining_face")
    local cell = MailBattleReportDetailArmyCell.new()
    Drequire("game.Mail.detail.MailBattleReportDetailArmyCell_ui"):create(cell, 0)
    cell:initView(data)
    return cell
end

function MailBattleReportDetailArmyCell:initView(data)
    -- dump(data, "MailBattleReportDetailArmyCell:initView")
    self.data = data
    self.ui.m_labelName:setString(data.name)

    -- 存活
    if string.isNilOrEmpty(data.item.num) then
        self.ui.m_labelLive:setString("~")
    else
        self.ui.m_labelLive:setString(data.item.num)
    end
    -- 损失
    if string.isNilOrEmpty(data.item.dead) then
        self.ui.m_labelLost:setString("~")
    else
        self.ui.m_labelLost:setString(data.item.dead)
    end    
    -- 消灭
    if string.isNilOrEmpty(data.item.kill) then
        self.ui.m_labelKill:setString("~")
    else
        self.ui.m_labelKill:setString(data.item.kill)
    end
    -- 受伤
    if string.isNilOrEmpty(data.item.hurt) then
        self.ui.m_labelHurt:setString("~")
    else
        self.ui.m_labelHurt:setString(data.item.hurt)
    end
    
    -- 头像
    if string.isNilOrEmpty(data.icon) == false then
        local iconNode = nil
        if string.isNilOrEmpty(data.item.armId) then
            iconNode = CCLoadSprite:createSprite(data.icon)
            CCCommonUtilsForLua:call('setSpriteMaxSize', iconNode, 90)
        else
            if GlobalDataCtr.getPlayerName() == data.playerName then
                local star = ArmyController:call('getStarlvById', data.item.armId)
                iconNode = SoldierIconCell:call("create", data.icon, 90, data.item.armId, true, star)
            else
                iconNode = SoldierIconCell:call("create", data.icon, 90, data.item.armId, false, tonumber(data.item.star) or 0)
            end
        end
        self.ui.m_nodeIcon:addChild(iconNode)
    end

    -- 等级
    if string.isNilOrEmpty(data.icon1) then
        self.ui.m_levelSprNode:setVisible(false)
    else
        self.ui.m_levelSprNode:setVisible(true)
        local spr = CCLoadSprite:createSprite(data.icon1)
        self.ui.m_levelSprNode:addChild(spr)
        self.ui.m_labelName:setString("")
    end

    -- 养成
    local offsetY = 0
    if data.item.killNum then
        self.ui.m_labelTraining:setString(CC_CMDITOA(data.item.killNum))
        self.ui.m_labelTraining:setVisible(true)
        self.ui.m_sprTraining:setVisible(true)
        offsetY = offsetY + 35
        local configData = require("game.SoldierTraining.SoldierTrainingController").getInstance():getArmySkillDataById(data.item.armId)
        local iconFrame = CCLoadSprite:call("getSF", string.format("%s.png", configData.config.skill_pic or ""))
        if iconFrame then
            self.ui.m_sprTraining:setSpriteFrame(iconFrame)
        end
    end

    -- 技能
    if table.isNilOrEmpty(data.item.skills) then
        self.ui.m_nodeSkill:setVisible(false)
    else
        self.ui.m_nodeSkill:setVisible(true)
        self.ui.m_nodeSkill:setPositionY(self.ui.m_nodeSkill:getPositionY() - offsetY)
        local index = 1
        for k,v in pairs(data.item.skills or {}) do
            local name = CCCommonUtilsForLua:call("getPropByIdGroup","p6_arms",k,"name")
            local icon = CCCommonUtilsForLua:call("getPropByIdGroup","p6_arms",k,"icon")
            self.ui["m_labelSkillName" .. index]:setString(getLang(name))
            self.ui["m_labelSkillLevel" .. index]:setString(string.format("Lv%s", v))
            local iconFrame = CCLoadSprite:call("getSF", string.format("%s.png", icon))
            if iconFrame then
                self.ui["m_skillIcon" .. index]:setSpriteFrame(iconFrame)
            end
            index = index + 1
            if index >= 5 then
                break
            end
        end
    end

    -- 战地医疗
    if data.isHeal then
        self.ui.m_labelHeal:setString(CC_CMDITOA(data.item.heal))
        self.ui.m_labelHeal:setVisible(true)
        self.ui.m_sprHeal:setVisible(true)
        
        if atoi(self.data.item.magicKill) > 0 then
            local magicIcon = CCLoadSprite:createSprite("jineng2.png")
            CCCommonUtilsForLua:call('setSpriteMaxSize', magicIcon, 48)
            self.ui.m_nodeMagic:addChild(magicIcon)
            self.ui.m_nodeMagic:setVisible(true)
            self.ui.m_labelMagicKill:setString(self.data.item.magicKill)
        else
            self.ui.m_nodeMagic:setVisible(false)
        end
    end

    local height = self:getHeight()
    self.ui.m_sprLine:setPositionY( -height)

    return true
end

function MailBattleReportDetailArmyCell:setTextColor(color)
    self.ui.m_labelLive:setColor(color)
    self.ui.m_labelLost:setColor(color)
    self.ui.m_labelKill:setColor(color)
    self.ui.m_labelHurt:setColor(color)    
    self.ui.m_labelHeal:setColor(color)  
    self.ui.m_labelTraining:setColor(color)  
    self.ui.m_labelMagicKill:setColor(color)  
    
    self.ui.m_labelSkillName1:setColor(color)
    self.ui.m_labelSkillName2:setColor(color)
    self.ui.m_labelSkillName3:setColor(color)
    self.ui.m_labelSkillName4:setColor(color)
end

-- 领主头像
function MailBattleReportDetailArmyCell:setUserHead(info)
    if info then
        local head = info.pic or "g044"
        local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, string.format("%s.png", head), info.picfraId, info.picVer, 95)
        self.ui.m_nodeIcon:removeAllChildren()
        self.ui.m_nodeIcon:addChild(picSpr)
    end
end

function MailBattleReportDetailArmyCell:getHeight()
    local height = 0
    if self.ui.m_sprHeal:isVisible() then
        height = height + 55
    end
    if self.ui.m_sprTraining:isVisible() then
        height = height + 35
    end
    if self.ui.m_nodeMagic:isVisible() then
        height = height + 55
    end
    if self.ui.m_nodeSkill:isVisible() then
        height = height + 140
    end
    return height
end

return MailBattleReportDetailArmyCell