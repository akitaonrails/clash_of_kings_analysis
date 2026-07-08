local RacingExchangeSkillCell = class("RacingExchangeThing", cc.TableViewCell)
local TournamentControllerInst = TournamentControllerInst
function RacingExchangeSkillCell:create(ctr)
    TournamentControllerInst = ctr
    local cell = RacingExchangeSkillCell.new()
    Drequire("game.tournament.RacingExchangeSkillCell_ui"):create(cell, 0)
    return cell
end

function RacingExchangeSkillCell:refreshCell(info, idx)
    self.idx = idx
    self.skillId = info
    local ladder_wr_skil = TournamentControllerInst:getTableConfigName('ladder_wr_skil')
    local ladder_process = TournamentControllerInst:getTableConfigName('ladder_process')
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", ladder_wr_skil, self.skillId, "name")
    local desc = CCCommonUtilsForLua:call("getPropByIdGroup", ladder_wr_skil, self.skillId, "desc")
 
    self.ui.m_skillName:setString(getLang(name))
    self.ui.m_skillDesc:setString(getLang(desc))

    local phase_limit = CCCommonUtilsForLua:call("getPropByIdGroup", ladder_wr_skil, self.skillId, "phase_limit")
    local phase_name = CCCommonUtilsForLua:call("getPropByIdGroup", ladder_process, phase_limit, "name")
    local cost = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", ladder_wr_skil, self.skillId, "cost_value"))
    local level = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", ladder_wr_skil, self.skillId, "level"))

    self.ui.m_skillRequire:setString(getLang("171050", getLang(phase_name)))
    self.ui.m_skillPrice:setString(CC_CMDITOA(cost))

    local curCoin = atoi(TournamentControllerInst:getCurrentRaceData("curCoin")) 
    local curGrade = TournamentControllerInst:getCurrentRaceData("curGrade")
    local curPhaseId = atoi(TournamentControllerInst:getPhaseId(curGrade))
    
    self.ui.m_btnLearn:setEnabled(curCoin >= cost and curPhaseId >= atoi(phase_limit))
    self.ui.m_skillRequire:setVisible(curPhaseId < atoi(phase_limit))
    self.ui.m_requireBack:setVisible(self.ui.m_skillRequire:isVisible())

    local iconPath = CCCommonUtilsForLua:call("getPropByIdGroup", ladder_wr_skil, self.skillId, "icon")
    local icon = CCLoadSprite:createSprite(iconPath)
    self.ui.m_skillImage:removeAllChildren()
    self.ui.m_skillImage:addChild(icon)
    icon:setPosition(cc.p(self.ui.m_skillImage:getContentSize().width/2, self.ui.m_skillImage:getContentSize().height/2))
    self.ui.m_skillRequire:setColor(cc.c3b(255, 35, 35))
    -- 下一等级信息

    local groupId = CCCommonUtilsForLua:getPropByIdGroup(ladder_wr_skil, self.skillId, "group")
    local tempTbl = TournamentControllerInst:getGroupTblById(atoi(groupId))
    self.ui.m_skillNameNext:setString("")
    self.ui.m_skillDescNext:setString("")
    local tempGotTbl = TournamentControllerInst:getGotSkill()
    -- max显示
    if nil ~= tempGotTbl[tostring(self.skillId)] then 
        self.ui.m_btnLearn:setEnabled(false)
        self.ui.m_skillPrice:setString(getLang("138510"))
        self.ui.m_skillLevel:setString(level .. "/" .. table.getn(tempTbl))
        local descStr = tempTbl[level].desc
        local value = tempTbl[level].value or ""
        local showDesc = ""
        if nil == value and nil ~= descStr then
            showDesc = getLang(descStr)
        else
            showDesc = self:setCellDesc(descStr, string.split(value, "|"))
        end
        self.ui.m_skillDesc:setString(showDesc)
    else
        self.ui.m_skillLevel:setString(tonumber(level) - 1 .. "/" .. table.getn(tempTbl))
        -- 当前等级不为空
        if nil ~= tempTbl[level - 1] then
            local nowLevel = level - 1
            local descStr = tempTbl[nowLevel].desc
            local value = tempTbl[nowLevel].value or ""
            local showDesc = ""
            if nil == value and nil ~= descStr then
                showDesc = getLang(descStr)
            else
                showDesc = self:setCellDesc(descStr, string.split(value, "|"))
            end
            self.ui.m_skillDesc:setString(showDesc)
        else
            --当前等级为空 0级特殊处理
            local nextLevel = level
            local descStr = tempTbl[nextLevel].desc
            local value = tempTbl[nextLevel].value
            local showDesc = ""
            if nil == value and nil ~= descStr then
                showDesc = getLang(descStr)
            else
                local tempValueTbl = string.split(value, "|")
                for k,v in pairs(tempValueTbl) do
                    tempValueTbl[k] = 0
                end
                showDesc = self:setCellDesc(descStr, tempValueTbl)
            end
            self.ui.m_skillDesc:setString(showDesc)
        end
        --下一等级不为空
        if nil ~= tempTbl[level] then
            self.ui.m_skillNameNext:setString(getLang("115804"))
            local nextLevel = level
            local descStr = tempTbl[nextLevel].desc
            local value = tempTbl[nextLevel].value
            local showDesc = ""
            if nil == value and nil ~= descStr then
                showDesc = getLang(descStr)
            else
                showDesc = self:setCellDesc(descStr, string.split(value, "|"))
            end
            self.ui.m_skillDescNext:setString(showDesc)
        end
    end
end

function RacingExchangeSkillCell:setCellDesc(descStr, tempTbl )
    if #tempTbl == 1 then
        showDesc = getLang(descStr, tempTbl[1])
    elseif #tempTbl == 2 then
        showDesc = getLang(descStr, tempTbl[1], tempTbl[2])
    elseif #tempTbl == 3 then
        showDesc = getLang(descStr, tempTbl[1], tempTbl[2], tempTbl[3])
    elseif #tempTbl == 4 then
        showDesc = getLang(descStr, tempTbl[1], tempTbl[2], tempTbl[3], tempValueTbl[4])
    end
    return showDesc
end

function RacingExchangeSkillCell:onLearnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    TournamentControllerInst:buySkill(self.skillId)
end

return RacingExchangeSkillCell