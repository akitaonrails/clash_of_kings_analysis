--[[ 
    战报详情：龙单元
    @author: Awen
    @date: 2020-05-18
 ]]
local MailBattleReportDetailDragonCell = class("MailBattleReportDetailDragonCell", function() return CCLayer:create() end)

function MailBattleReportDetailDragonCell.create(data)
    local cell = MailBattleReportDetailDragonCell.new()
    Drequire("game.Mail.detail.MailBattleReportDetailDragonCell_ui"):create(cell, 0)
    cell:initView(data)
    return cell
end

function MailBattleReportDetailDragonCell:initView(data)
    -- dump(data, "MailBattleReportDetailDragonCell:initView")
    self.data = data
    
    local baseId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new",data.id,"base_id")

    local name = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId,"name")
    self.ui.m_labelName:setString(getLang(name))

    -- 等级
    self.ui.m_labelLv:setString("Lv")
    self.ui.m_labelLevel:setString(data.level)
    -- 友好度
    self.ui.m_labelFriendly:setString(string.format("%.f%%", data.friendly))
    -- 击杀
    self.ui.m_labelKill:setString(data.kill)
    -- 友好度损失
    self.ui.m_labelDecFri:setString(data.decFri)
    -- 信息按钮
    self.ui.m_btnInfo:setVisible(isFunOpenByKey("dragon_friend_polish"))

    self.ui.m_nodeSkill:setVisible(false)
    if isFunOpenByKey("dragon_battle") and isFunOpenByKey("dragon_skill_report") and  (not isFunOpenByKey("onNostalgicDragon"))then
        self.ui.m_nodeTitle:setPositionY(self.ui.m_nodeTitle:getPositionY() + self:getExternHeight())
        
        self.ui.m_nodeSkill:setVisible(true)
        if atoi(data.level) < 30 then
            self.ui.m_labelSkillTimes:setString(getLang("165135"))     -- 165135=未解锁
            self.ui.m_labelSkillFround:setString(getLang("165135"))
        else        
            self.ui.m_labelSkillTimes:setString(data.dragonTimes)
            self.ui.m_labelSkillFround:setString(data.dragonFround)
        end
    end

    -- 头像
    local pic
    if string.isNilOrEmpty(data.skinId) then
        pic = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId,"head_icon")
    else
        local key = string.format("dragon_avatar_%s", data.skinId)
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", key, "k4")
        if not string.isNilOrEmpty(name) then
            self.ui.m_labelName:setString(getLang(name))
        end
        
        pic = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", key, "k7")
    end

    local icon = CCLoadSprite:createSprite(string.format("%s.png", pic))
    CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 90)
    self.ui.m_nodeIcon:addChild(icon)

    self.ui.m_pSkillNode:setVisible(false)
end

function MailBattleReportDetailDragonCell:setTextColor(color)
    if color then
        self.ui.m_labelFriendly:setColor(color)
        self.ui.m_labelKill:setColor(color)
        self.ui.m_labelLevel:setColor(color)
        self.ui.m_labelDecFri:setColor(color)
        self.ui.m_labelSkillTimes:setColor(color)
        self.ui.m_labelSkillFround:setColor(color)
    end
end

function MailBattleReportDetailDragonCell:setSkill(skillId, level)
    if not string.isNilOrEmpty(skillId) then
        self.ui.m_pSkillNode:setVisible(true)

        local intLv = atoi(level)
        if intLv > 0 and intLv <= 20 then
            m_labelSkillLv:setString(getLang(tostring(160304 + intLv)))
        else
            m_labelSkillLv:setString(getLang(tostring(level)))
        end

        local quality = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",skillId,"quality")
        local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
        local sprBg = CCLoadSprite:call("createSprite", colorBg)
        self.ui.m_pPicNode:addChild(sprBg)

        local icon = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",skillId,"icon") 
        local sprIcon = CCLoadSprite:createSprite(string.format("%s.png", icon))
        self.ui.m_pPicNode:addChild(sprIcon)
    end
end

function MailBattleReportDetailDragonCell:onClickBtnInfo()
    -- 139343=龙的友好度将影响战斗中实际发挥的效果。\n\n友好度百分比越低，实际战斗中的效果也越弱。
    local view = TipsView:call("create", getLang("139343"), 0)
    PopupViewController:addPopupView(view)
end

function MailBattleReportDetailDragonCell:getExternHeight()
    return 75
end

return MailBattleReportDetailDragonCell