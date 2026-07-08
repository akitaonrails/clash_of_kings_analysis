-- @Author: yanwei
-- @Date: 2021-08-09 11:29:48
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-08-09 11:29:48
-- 快捷使用中技能cell
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NewActiveSkillPetCell = class('NewActiveSkillPetCell', cc.Layer)

function NewActiveSkillPetCell:create(skillView)
    local cell = NewActiveSkillPetCell.new()
    CCBLoadFile('ActiveSkill_v2_Cell2', cell)
    cell:initCell(skillView)
    return cell
end

function NewActiveSkillPetCell:initCell(skillView)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self.control = NCPetController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.noticeCenter = self.control:getNoticeCenter()
    self.m_skillView = skillView

    self.m_btnLook:setVisible(false)
    self.m_labelBtn:setString(getLang("105460")) -- 使用
end

function NewActiveSkillPetCell:refreshCell(info, idx)
    -- refresh
    self.m_info = info
    self.m_petObj = info.petObj
    self.m_petSkillObj = info.petSkillObj
    self.id = self.m_petObj.baseId..'_'..self.m_petSkillObj.groupId
    local groupConfig = self.configModel:getNightPetSkillGroupById(self.m_petSkillObj.groupId)
    --头像
    local icon = NCPetBaseInfo:createPetSkillIcon(groupConfig)
    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 100, true)
    self.m_iconNode:removeAllChildren()
    self.m_iconNode:addChild(icon)
    local heroHeadIcon = NCPetBaseInfo:createPetIcon(self.m_petObj.baseConfig)
    heroHeadIcon:setScale(0.35)
    self.m_headNode:removeAllChildren()
    self.m_headNode:addChild(heroHeadIcon)

    self:unscheduleTime()
    self:updateUseState(true)
    self:updateCollect()
end

function NewActiveSkillPetCell:updateUseState(need_scnedule)
    -- 刷新使用按钮
    self.m_nodeBtn:setVisible(true)
    self.m_nodeTime:setVisible(false)
    self.m_particleNode:removeAllChildren()
    local petModel = NCPetController:getInstance():getPetModel()
	local inCD = petModel:isPetSkillInCD(self.m_petSkillObj)
    if inCD then
        -- 使用中
        self.m_nodeBtn:setVisible(false)
        self.m_nodeTime:setVisible(true)
        require("game.CommonPopup.NewActiveSkillHelper"):addSkAcParticle(self.m_particleNode)
        if need_scnedule then
            self:scheduleTime()
        end
    end
end

function NewActiveSkillPetCell:setIdx(idx)
    -- body
end

function NewActiveSkillPetCell:scheduleTime()
    self:unscheduleTime()
    self:updateTime()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
end

function NewActiveSkillPetCell:unscheduleTime()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function NewActiveSkillPetCell:updateTime(dt)
    local petModel = NCPetController:getInstance():getPetModel()
    local isActive, leftActive = petModel:isPetSkillActive(self.m_petSkillObj)
    local inCD, leftTime = petModel:isPetSkillInCD(self.m_petSkillObj)
    if isActive then
        -- active
        leftActive = math.max(leftActive, 0)
        self.m_timeLabel:setString(format_time(leftActive))
        self.m_stateLabel:setString(getLang("169629"))
        require("game.CommonPopup.NewActiveSkillHelper"):addSkAcParticle(self.m_particleNode)
    elseif inCD then
        -- cd
        leftTime = math.max(leftTime, 0)
        self.m_stateLabel:setString(getLang("169630"))
        self.m_timeLabel:setString(format_time(leftTime))
        self.m_particleNode:removeAllChildren()
    else
        self:unscheduleTime()
        self:updateUseState()
    end
end

function NewActiveSkillPetCell:onTouchBegan(x, y)
	self.v_touchBeganX = x
	self.v_touchBeganY = y
	if self.m_skillView.page == "pet" and isTouchInside(self.m_skillTouchNode, x, y) then
		self.v_isMove = false
		return true
	end
	return false
end

function NewActiveSkillPetCell:onTouchMoved( x,y )
	if self.m_skillView.page == "pet" and isTouchInside(self.m_skillTouchNode, x, y) then
        if ccpSquareDistance(cc.p(self.v_touchBeganX, self.v_touchBeganY), cc.p(x, y)) > 50 then
			self.v_isMove = true
		end
	end
end

function NewActiveSkillPetCell:onTouchEnded(x, y)
	if self.v_isMove==false and isTouchInside(self.m_skillTouchNode, x, y) then
		if self.id ~= self.m_skillView.selectedId then
            SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
			self.m_skillView:onTouchGrid(self)
		end
	end

end

-- 更新收藏标志
function NewActiveSkillPetCell:updateCollect( )
	if self.id then
		local _isCollect = NewActiveSkillController:isCollected(self.id)
		self.m_sprCollect:setVisible(_isCollect)
	end
end

-- 点击使用按钮
function NewActiveSkillPetCell:onClickBtnUse()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_skillView.selectedId = self.id
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqSkillUse(self.m_petObj.baseId, self.m_petSkillObj.groupId)
    --刷新出征界面buffer
    if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_lua") then
        CCSafeNotificationCenter:postNotification(MessageType.MSG_SEND_BATTLE_VIEW_BUFF_CMD)
    end
end

function NewActiveSkillPetCell:onUse(tbl)
    -- 使用
    local id = tbl.baseId..'_'..tbl.groupId
    if id == self.id then
        self:refreshCell(self.m_info)
    end
end

function NewActiveSkillPetCell:onEnter()
    -- body
    -- CCSafeNotificationCenter:postNotification("ActiveSkillView.updateUICallback")
    self.noticeCenter:listen(NightCityEvents.NightPetSkillOnUse, self.onUse, self)
end

function NewActiveSkillPetCell:onExit()
    -- body
    self:unscheduleTime()
    self.noticeCenter:ignoreScope(self)
end

return NewActiveSkillPetCell