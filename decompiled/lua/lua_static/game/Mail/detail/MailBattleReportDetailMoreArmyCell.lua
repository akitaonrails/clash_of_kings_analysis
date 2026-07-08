--[[ 
    战报详情：多个部队单元
    @author: Awen
    @date: 2020-05-18
 ]]
local MailBattleReportDetailMoreArmyCell = class("MailBattleReportDetailMoreArmyCell", function() return CCLayer:create() end)

function MailBattleReportDetailMoreArmyCell.create(data)
    local cell = MailBattleReportDetailMoreArmyCell.new()
    Drequire("game.Mail.detail.MailBattleReportDetailMoreArmyCell_ui"):create(cell, 0)
    cell:initView(data)
    return cell
end

function MailBattleReportDetailMoreArmyCell:initView(data)
    -- dump(data, "MailBattleReportDetailMoreArmyCell:initView", 10)
    registerTouchHandler(self)
    self:setSwallowsTouches(false)

    self.data = data
    -- 
    for i,v in ipairs(data.item.list or {}) do
        self.ui["m_nodeHead" .. i]:setVisible(true)
        -- 头像
        if not string.isNilOrEmpty(data.icon) then
            local iconNode = nil
            if string.isNilOrEmpty(v.armId) then
                iconNode = CCLoadSprite:createSprite(data.icon)
                CCCommonUtilsForLua:call('setSpriteMaxSize', iconNode, 70)
            else
                if GlobalDataCtr.getPlayerName() == data.playerName then
                    local star = ArmyController:call('getStarlvById', v.armId)
                    iconNode = SoldierIconCell:call("create", data.icon, 70, v.armId, true, star)
                else
                    iconNode = SoldierIconCell:call("create", data.icon, 70, v.armId, false, v.star)
                end
            end
            self.ui["m_nodeIcon" .. i]:addChild(iconNode)
        end
    
        -- 等级
        if string.isNilOrEmpty(data.icon1) then
            self.ui["m_labelName" .. i]:setString(data.name)
        else
            local spr = CCLoadSprite:createSprite(data.icon1)
            spr:setPositionY(-30)
            self.ui["m_bgName" .. i]:setVisible(false)
            self.ui["m_nodeIcon" .. i]:addChild(spr)
        end
    end

    local size = #data.item.list

    if data.item.fold then
        -- 存活
        self.ui.m_labelLive1:setString(data.item.num)
        -- 损失
        self.ui.m_labelLost1:setString(data.item.dead)
        -- 消灭
        self.ui.m_labelKill1:setString(data.item.kill)
        -- 受伤
        self.ui.m_labelHurt1:setString(data.item.hurt)
        -- 战地医疗
        if data.isHeal then
            self.ui.m_labelHeal1:setString(CC_CMDITOA(data.item.heal))
            self.ui.m_labelHeal1:setVisible(true)
            self.ui.m_sprHeal1:setVisible(true)
        end
        -- 魔法击杀
        if atoi(data.item.magicKill) > 0 then
            local magicIcon = CCLoadSprite:createSprite("jineng2.png")
            CCCommonUtilsForLua:call('setSpriteMaxSize', magicIcon, 48)
            self.ui.m_nodeMagic1:addChild(magicIcon)
            self.ui.m_nodeMagic1:setVisible(true)
            self.ui.m_labelMagicKill1:setString(data.item.magicKill)

            self.ui.m_nodeSkill:setPositionY(self.ui.m_nodeSkill:getPositionY() - 55)
        end
    else
        local offset = 0
        for i,v in ipairs(data.item.list or {}) do
            -- 存活
            self.ui["m_labelLive" .. i]:setString(v.num)
            -- 损失
            self.ui["m_labelLost" .. i]:setString(v.dead)
            -- 消灭
            self.ui["m_labelKill" .. i]:setString(v.kill)
            -- 受伤
            self.ui["m_labelHurt" .. i]:setString(v.hurt)
            -- 战地医疗
            if data.isHeal then
                self.ui["m_labelHeal" .. i]:setString(CC_CMDITOA(v.heal))
                self.ui["m_labelHeal" .. i]:setVisible(true)
                self.ui["m_sprHeal" .. i]:setVisible(true)
            end
            -- 魔法击杀
            if atoi(v.magicKill) > 0 then
                local magicIcon = CCLoadSprite:createSprite("jineng2.png")
                CCCommonUtilsForLua:call('setSpriteMaxSize', magicIcon, 48)
                self.ui["m_nodeMagic" .. i]:addChild(magicIcon)
                self.ui["m_nodeMagic" .. i]:setVisible(true)
                self.ui["m_labelMagicKill" .. i]:setString(v.magicKill)

                for index = i + 1, 3 do
                    local nodeHead = self.ui["m_nodeHead" .. index]
                    nodeHead:setPositionY(nodeHead:getPositionY() - 55)                    
                    local nodeInfo = self.ui["m_nodeInfo" .. index]
                    nodeInfo:setPositionY(nodeInfo:getPositionY() - 55)
                end
                offset = offset + 55
            end

            if i >= 2 then
                local nodeInfo = self.ui["m_nodeInfo" .. i]
                nodeInfo:setVisible(true)
                self.ui["m_nodeHead" .. i]:setPositionY(nodeInfo:getPositionY())
            end
            if i >= 3 then
                break
            end
        end
        self.ui.m_nodeSkill:setPositionY(self.ui.m_nodeSkill:getPositionY() - (size - 1) * 150 - offset)
    end

    -- 技能
    if table.isNilOrEmpty(data.skills) then
        self.ui.m_nodeSkill:setVisible(false)
    else
        self.ui.m_nodeSkill:setVisible(true)
        local index = 1
        for k,v in pairs(data.skills or {}) do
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

    -- 大背景图
    local info = GlobalData:call("getArmyInfoById", data.item.armId)
    if info then
        local iconFrame = CCLoadSprite:call("getSF", info:call("getBodyIcon"))
        if iconFrame then
            self.ui.m_sprBg:setSpriteFrame(iconFrame)
        end
    end
    local height = self:getHeight()
    local totalHeight = height + 120
    local middle = totalHeight / 2
    CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_sprBg, totalHeight - 30, true)
    self.ui.m_sprBg:setPositionY(120 - middle)

    self.bgIconList = {}
    for index = 1, 3 do
        table.insert(self.bgIconList, self.ui["m_bgIcon" .. index])
    end

    self.ui.m_sprLine:setPositionY( -height )
end

function MailBattleReportDetailMoreArmyCell:setTextColor(color)
    for i = 1, 3 do
        self.ui["m_labelLive" .. i]:setColor(color)
        self.ui["m_labelLost" .. i]:setColor(color)
        self.ui["m_labelKill" .. i]:setColor(color)
        self.ui["m_labelHurt" .. i]:setColor(color)    
        self.ui["m_labelHeal" .. i]:setColor(color)  
        self.ui["m_labelMagicKill" .. i]:setColor(color)  
    end
    
    self.ui.m_labelSkillName1:setColor(color)
    self.ui.m_labelSkillName2:setColor(color)
    self.ui.m_labelSkillName3:setColor(color)
    self.ui.m_labelSkillName4:setColor(color)
end

function MailBattleReportDetailMoreArmyCell:getHeight()
    local size = #self.data.item.list
    local height = 0
    local isSkills = not table.isNilOrEmpty(self.data.item.skills)
    if self.data.item.fold then
        height = (size - 2) * 100 + 80
        if size == 2 then
            if atoi(self.data.item.magicKill) > 0 then
                height = height + 20
                if isSkills then
                    height = height + 150
                end
            elseif isSkills then
                height = height + 130
            end
        elseif size == 3 then
            if isSkills then
                height = height + 20
                if atoi(self.data.item.magicKill) > 0 then
                    height = height + 55
                end
            end
        end
    else
        height = (size - 1) * 150 + 50
        for _,v in ipairs(self.data.item.list or {}) do
            if atoi(v.magicKill) > 0 then
                height = height + 55
            end
        end
        if isSkills then
            height = height + 150
        end
    end

    return height
end

function MailBattleReportDetailMoreArmyCell:onTouchBegan(x, y)
    for i,v in ipairs(self.bgIconList or {}) do
        if isTouchInsideVis(v, x, y) then
            self.touchPoint = ccp(x, y)
            return true
        end
    end
    return false
end

function MailBattleReportDetailMoreArmyCell:onTouchMoved(x, y)
end

function MailBattleReportDetailMoreArmyCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then 
        return
    end
    local height1 = self:getHeight()
    self.data.item.fold = not self.data.item.fold
    local height2 = self:getHeight()
    CCSafeNotificationCenter:postNotification("MailBattleReportDetailView:refresh", CCInteger:create(height1 - height2))
end

return MailBattleReportDetailMoreArmyCell