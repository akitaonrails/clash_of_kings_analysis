-- @Author: yanwei
-- @Date: 2021-07-20 17:22:44
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-20 17:22:44
-- 详情中的宠物技能cell
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NCPetSkillCell = class('NCPetSkillCell', cc.Node)

function NCPetSkillCell:create()
    local cell = NCPetSkillCell.new()
    CCBLoadFile('NCPetDetailSkillCell', cell)
    cell:initCell()
    return cell
end

function NCPetSkillCell:initCell()
    registerNodeEventHandler(self)
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.configModel = self.control:getConfigModel()
    self.noticeCenter = self.control:getNoticeCenter()
    self.m_btnInfor:setSwallowsTouches(false)
    self.m_btnUp:setSwallowsTouches(false)
    self.m_btnUse:setSwallowsTouches(false)

    self.m_lblMax:setString('Max')

    self.m_btnDebug:setVisible(self.control:isDebug())
end

function NCPetSkillCell:refreshCell(info, idx, petObj)
    -- refresh
    self:unscheduleTime()
    self.m_info = info
    local petSkillObj = info.petSkillObj
    self.m_petSkillObj = petSkillObj
    self.m_petObj = petObj
    local groupConfig = info.groupConfig
    local baseConfig = info.baseConfig
    local obj = petSkillObj
    self.m_nodeUnlock:setVisible(petSkillObj~=nil)
    self.m_nodeLock:setVisible(petSkillObj==nil)
    if petSkillObj then
        -- upgrade
        local petLevel = tonumber(petObj.level)
        local needLevel = tonumber(baseConfig.pet_level_limit) or petLevel
        local up = petLevel>=needLevel
        self.m_btnUp:setEnabled(up)
        self.m_lblUpLv:setVisible(not up)
        self.m_lblUp:setPositionY(0)
        if not up then
            --52237001=需要魔宠到达{0}级
            self.m_lblUpLv:setString(getLang('52237001', needLevel))
            self.m_lblUp:setPositionY(10)
        end
        self.m_lblUp:setString(getLang('9711839')) --升级
        --check max
        local upInfo = self.petModel:getPetSkillUpgradeInfo(petSkillObj)
        if upInfo.max then
            self.m_btnUp:setEnabled(false)
            self.m_lblUp:setString(getLang('52237003')) --52237003=已达到最大等级
        end
        self.m_nodeMax:setVisible(upInfo.max)

        -- use
        self:updateUseState(true)

        -- adapt
        self.m_nodeUp:setPositionX(160)
        if self.m_nodeUse:isVisible() then
            self.m_nodeUp:setPositionX(80)
        end
    else
        obj = {
            groupId = info.groupId,
            level = '1'
        }
        --解锁调节
        local needStage = info.needStage
        local stageName = NCPetBaseInfo:getPetStageName(needStage)
        -- 52237002=需要魔宠到达{0}后解锁
        self.m_lblLockDesc:setString(getLang('52237002', stageName))
    end
    NCPetBaseInfo:setPetSkillInfo({
        level = self.m_lblLv,
        name = self.m_lblName,
        icon_skill = self.m_sprIcon,
    }, obj)
    CCCommonUtilsForLua:call("setSpriteGray", self.m_sprIcon, petSkillObj == nil)

end

function NCPetSkillCell:setPreview()
    -- 预览模式
    CCCommonUtilsForLua:call("setSpriteGray", self.m_sprIcon, false)
    self.m_nodeUnlock:setVisible(true)
    self.m_nodeLock:setVisible(false)
    local groupConfig = self.m_info.groupConfig
    local skillType = groupConfig.skill_type
    --技能类型 1 被动 2 主动
    self.m_btnUse:setEnabled(false)
    self.m_nodeUse:setVisible(skillType == '2')
    self.m_lblUseTime:setVisible(false)
    self.m_lblUse:setPositionY(0)
    self.m_lblUse:setString(getLang('102137')) --使用

    self.m_btnUp:setEnabled(false)
    self.m_lblUp:setPositionY(0)
    self.m_lblUp:setString(getLang('9711839')) --升级
    self.m_lblUpLv:setVisible(false)

    -- adapt
    self.m_nodeUp:setPositionX(160)
    if self.m_nodeUse:isVisible() then
        self.m_nodeUp:setPositionX(80)
    end
    
    self.m_nodeMax:setVisible(false)
end

function NCPetSkillCell:setIdx(idx)
    -- body
end

function NCPetSkillCell:updateUseState(need_scnedule)
    -- 刷新使用按钮
    local groupConfig = self.m_info.groupConfig
    local skillType = groupConfig.skill_type
    --技能类型 1 被动 2 主动
    self.m_nodeUse:setVisible(skillType == '2')
    self.m_lblUseTime:setVisible(false)
    self.m_lblUse:setPositionY(0)
    self.m_btnUse:setEnabled(true)
    self.m_lblUse:setString(getLang('102137')) --使用
    if skillType == '2' then
        local inActive = self.petModel:isPetSkillActive(self.m_petSkillObj)
	    local inCD = self.petModel:isPetSkillInCD(self.m_petSkillObj)
        if inActive or inCD then
            if inActive then
                self.m_lblUse:setString(getLang('169629')) --169629激活中
            else
                self.m_lblUse:setString(getLang('169630')) --169630倒计时
            end
            self.m_lblUse:setPositionY(10)
            self.m_lblUseTime:setVisible(true)
            self.m_btnUse:setEnabled(false)
            if need_scnedule then
                self:scheduleTime()
            end
        end
    end
end

function NCPetSkillCell:scheduleTime()
    self:unscheduleTime()
    self:updateTime()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
end

function NCPetSkillCell:unscheduleTime()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function NCPetSkillCell:updateTime(dt)
    local inCD, leftTime = self.petModel:isPetSkillInCD(self.m_petSkillObj)
    local inActive, leftTimeActive = self.petModel:isPetSkillActive(self.m_petSkillObj)
    if inActive then
        self.m_lblUse:setString(getLang('169629')) --169629激活中
        leftTimeActive = math.max(leftTimeActive, 0)
        self.m_lblUseTime:setString(format_time(leftTimeActive))
    elseif inCD then
        self.m_lblUse:setString(getLang('169630')) --169630倒计时
        leftTime = math.max(leftTime, 0)
        self.m_lblUseTime:setString(format_time(leftTime))
    else
        self:unscheduleTime()
        self:updateUseState()
    end
end

function NCPetSkillCell:onClickInfor()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 详情
    -- 102539=技能
    local view = Drequire('game.NightCity.nightPet.view.NCPetDialog'):create({title = getLang('102539')})
    local petSkillObj = self.m_petSkillObj
    if not petSkillObj then
        petSkillObj = {
            groupId = self.m_info.groupId,
            level = '1'
        }
    end
    view:showPetSkillDesc(petSkillObj)
    PopupViewController:addPopupView(view)
end

function NCPetSkillCell:onClickDebug()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- debug
    local view = Drequire('game.NightCity.nightPet.NCPetProsDebug'):create()
    PopupViewController:addPopupView(view)
    view:showPetSkillPros(self.m_petObj, self.m_petSkillObj)
end

function NCPetSkillCell:onClickUp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 升级
    local view = Drequire("game.NightCity.nightPet.view.NCPetSkillUp"):create(self.m_petSkillObj, self.m_petObj)
    PopupViewController:addPopupView(view)
end

function NCPetSkillCell:onClickUse()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 使用
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqSkillUse(self.m_petObj.baseId, self.m_petSkillObj.groupId)
end

function NCPetSkillCell:onUse(tbl)
    -- 使用
    local groupId = tbl.groupId
    if self.m_petSkillObj and groupId == self.m_petSkillObj.groupId then
        self:updateUseState(true)
    end
end

function NCPetSkillCell:onEnter()
    -- body
    self.noticeCenter:listen(NightCityEvents.NightPetSkillOnUse, self.onUse, self)
end

function NCPetSkillCell:onExit()
    -- body
    self.noticeCenter:ignoreScope(self)
    self:unscheduleTime()
end

return NCPetSkillCell