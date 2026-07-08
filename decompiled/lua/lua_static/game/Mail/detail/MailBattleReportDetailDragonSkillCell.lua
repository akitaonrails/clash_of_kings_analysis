--[[ 
    战报详情：龙技能单元
    @author: Awen
    @date: 2020-05-18
 ]]
local MailBattleReportDetailDragonSkillCell = class("MailBattleReportDetailDragonSkillCell", function() return CCLayer:create() end)

function MailBattleReportDetailDragonSkillCell.create(data)
    local cell = MailBattleReportDetailDragonSkillCell.new()
    Drequire("game.Mail.detail.MailBattleReportDetailDragonSkillCell_ui"):create(cell, 0)
    cell:initView(data)
    return cell
end

function MailBattleReportDetailDragonSkillCell:initView(data)
    -- dump(data, "MailBattleReportDetailDragonSkillCell:initView")
    
    self.ui.m_labelSkillTimes:setString(data.dragonTimes)
    self.ui.m_labelSkillFround:setString(data.dragonFround)

    local intLv = atoi(data.level)
    if intLv > 0 and intLv <= 20 then
        self.ui.m_labelLv:setString(getLang(tostring(160304 + intLv)))
    else
        self.ui.m_labelLv:setString(getLang(tostring(level)))
    end

    local quality = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",data.dragonSkillId,"quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", atoi(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    self.ui.m_nodeIcon:addChild(sprBg)

    local icon = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",data.dragonSkillId,"icon") 
    local sprIcon = CCLoadSprite:createSprite(string.format("%s.png", icon))
    self.ui.m_nodeIcon:addChild(sprIcon)
end

function MailBattleReportDetailDragonSkillCell:setTextColor(color)
    if color then
        self.ui.m_labelSkillTimes:setColor(color)
        self.ui.m_labelSkillFround:setColor(color)
    end
end

function MailBattleReportDetailDragonSkillCell:getContentHeight()
    return 80
end

return MailBattleReportDetailDragonSkillCell