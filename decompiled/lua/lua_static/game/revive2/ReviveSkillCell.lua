--[[ 
    流亡者之塔技能单元格
    @author: Awen
    @date: 2020-07-27
 ]]
local ReviveSkillCell = class("ReviveSkillCell", function() return cc.Layer:create() end)

function ReviveSkillCell:create()
    local view = ReviveSkillCell.new()
    Drequire("game.revive2.ReviveSkillCell_ui"):create(view)
    view:initView()
    return view
end

function ReviveSkillCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function ReviveSkillCell:onEnter()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function()
		self:onEnterFrame()
	end, 0.9, false))
end

function ReviveSkillCell:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
end

function ReviveSkillCell:refreshCell(info, idx)
    self.id = info.id
    self.parent = info.parent

    -- 头像
    self.ui.m_nodeHead:removeAllChildren()
    local dragonId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",info.id,"born_dragon")
    local headName = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",dragonId,"head_icon")
    local headSpr = CCLoadSprite:createSprite(string.format("%s.png", headName))
    CCCommonUtilsForLua:call('setSpriteMaxSize', headSpr, 45)
    self.ui.m_nodeHead:addChild(headSpr)

    -- 技能图标
    local iconData = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",info.id,"icon")
    local iconName = string.format("%s.png", iconData)
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    self.ui.m_nodeIcon:removeAllChildren()
    self.ui.m_nodeIcon:addChild(iconSpr)

	self.ui.m_sprLight:setVisible(false)
    local skillInfo = DragonActiveSkillManager.getInstance():getDataById(info.id)
	if skillInfo then
		self.ui.m_nodeBtn:setVisible(true)
		self.ui.m_btnUse:setVisible(true)
		self.ui.m_btnLook:setVisible(true)

		if DragonActiveSkillManagerNew.getInstance():isNewSkillType(info.id) then
			local _curLevel = DragonActiveSkillManagerNew.getInstance():getCurLevel(info.id)
			CCCommonUtilsForLua:call("setSpriteGray", iconSpr, _curLevel<1)
			if _curLevel < 1 then
				self.ui.m_btnUse:setVisible(false)
				self.ui.m_labelBtn:setString(getLang("118006"))	--118006=去看看
			else
				self.ui.m_btnLook:setVisible(false)
				self.ui.m_labelBtn:setString(getLang("105460"))	--105460=使用
				self.ui.m_sprLight:setVisible(true)
			end
		else
			if skillInfo:getIsUnLocked() then
				CCCommonUtilsForLua:call("setSpriteGray", iconSpr, false)
				self.ui.m_sprLight:setVisible(true)
				self.ui.m_btnLook:setVisible(false)
				self.ui.m_labelBtn:setString(getLang("105460"))	--105460=使用
			else
				CCCommonUtilsForLua:call("setSpriteGray", iconSpr, true)
				self.ui.m_btnUse:setVisible(false)
				self.ui.m_labelBtn:setString(getLang("118006"))	--118006=去看看
			end
		end
		CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 100, true)
	end

	self:onEnterFrame()
end

function ReviveSkillCell:onEnterFrame()
	self.ui.m_nodeTime:setVisible(false)
    local data = DragonActiveSkillManager.getInstance():getDataById(self.id)
    if nil == data then
        return
    end
    if data:getIsUnLocked() then
        local nowTimeStamp = GlobalData:call("getTimeStamp")
        if data:isActive() then
            local left = data:getActEndTime() - nowTimeStamp
            self.ui.m_labelTime:setString(format_time(left))
            self.ui.m_nodeTime:setVisible(true)
            self.ui.m_nodeBtn:setVisible(false)
        elseif data:isInCD() then
            local left = data:getCDEndTime() - nowTimeStamp
            left = math.max(0, left)
            self.ui.m_labelTime:setString(format_time(left))
            self.ui.m_nodeTime:setVisible(true)
            self.ui.m_nodeBtn:setVisible(false)
        end
    end
end

function ReviveSkillCell:onClickBtn()
	if DragonActiveSkillManagerNew.getInstance():isNewSkillType(self.id) then
		local _curLevel = DragonActiveSkillManagerNew.getInstance():getCurLevel(self.id)
		if _curLevel > 0 then
			DragonActiveSkillManager.getInstance():startUseSkill(self.id)
			if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_lua") then
				CCSafeNotificationCenter:postNotification(MessageType.MSG_SEND_BATTLE_VIEW_BUFF_CMD)
			end
		else
			local dragonId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", self.id, "born_dragon")
			local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", dragonId)
			PopupViewController:call("removeAllPopupView")
			if CCCommonUtilsForLua:isFunOpenByKey("dragon_new_ui_switch") then
				local view = Drequire("game.NewDragon.NewDragon_V2.DragonListNewView"):create()			
				PopupViewController:call("addPopupInView", view)
				if view then					
					local dragonView = view:openDragonViewByUuid(dragonInfo:call("getUuid"),dragonInfo:call("getBaseId"))
					if dragonView then
						dragonView:OnClicktalent()
					end
				end
			else
				local view = Drequire("game.NewDragon.DragonCave_New"):create({uuid = dragonInfo:call("getUuid")})			
				PopupViewController:call("addPopupInView", view)
				if view then
					view:OnClicktalent()
				end
			end			
		end
	else
		local data = DragonActiveSkillManager.getInstance():getDataById(self.id)
		if nil == data then
			return
		end
		if data:getIsUnLocked() == false then
			local skillInfo = DragonActiveSkillManager.getInstance():getDataById(self.id)
			if nil == skillInfo then
				return
			end
			local dragonInfo = skillInfo:getDragonInfo()
			if nil == dragonInfo then
				return
			end
			PopupViewController:call("removeAllPopupView")			
			if CCCommonUtilsForLua:isFunOpenByKey("dragon_new_ui_switch") then
				local view = Drequire("game.NewDragon.NewDragon_V2.DragonListNewView"):create()			
				PopupViewController:call("addPopupInView", view)
				if view then					
					local dragonView = view:openDragonViewByUuid(dragonInfo:call("getUuid"),dragonInfo:call("getBaseId"))
					if dragonView then
						dragonView:OnClicktalent()
					end
				end
			else
				local view = myRequire("game.NewDragon.DragonCave_New"):create({uuid = dragonInfo:call("getUuid")})
				if view then
					PopupViewController:call("addPopupInView", view)
					view:OnClicktalent()
				end
			end
		else
			DragonActiveSkillManager.getInstance():startUseSkill(self.id)
			if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_lua") then
				CCSafeNotificationCenter:postNotification(MessageType.MSG_SEND_BATTLE_VIEW_BUFF_CMD)
			end
		end
	end
end

function ReviveSkillCell:onTouchBegan(x, y)
	if isTouchInsideVis(self.ui.m_bgIcon, x, y) and isTouchInsideVis(self.parent.ui.m_tableViewSkills, x, y) then
		self.parent:onTouchGrid(self)
		return true
	end
	return false
end

function ReviveSkillCell:onTouchMoved(x, y)
end

function ReviveSkillCell:onTouchEnded(x, y)
    self.parent:onTouchGrid()
end

return ReviveSkillCell