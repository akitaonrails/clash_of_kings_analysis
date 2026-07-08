--[[ 
    设置联盟boss提醒
    @author: Awen
    @date: 2020-04-17
 ]]
local ActBossSettingDialog = class("ActBossSettingDialog", function() return PopupBaseView:create() end)
local ActBossController = require("game.controller.ActBossController").getInstance()

function ActBossSettingDialog.create()
    local view = ActBossSettingDialog.new()
    Drequire("game.allianceBoss.ActBossSettingDialog_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function ActBossSettingDialog:initView()
    registerTouchHandler(self)
    
    self.m_switch1, self.m_switch2, self.m_switch3, self.m_switch4 = ActBossController:getSwitchData()

    local delay = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","data_config","monster_auto_join","k1")) or 20
    -- 5603106 =发起集结后，20s后可自动加入
    self.ui.m_labelDesc:setString(getLang("5603106", tostring(delay)))

    CCCommonUtilsForLua:setSpriteGray(self.ui.m_bgSwitchOff1, true)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_bgSwitchOff2, true)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_bgSwitchOff3, true)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_bgSwitchOff4, true)

    if isFunOnInClient("mass_troops_switch") then 
        self.shieldDefaultNum, self.shieldMaxNum = ActBossController:getAutoShieldConfigNum()
        self.editBox = self:initEditBox(self.ui.m_editNode3, 1, "")
    end
    
    self:refresh()
    return true
end

function ActBossSettingDialog:refresh()
    if self.m_switch1 then
        self.ui.m_bgSwitchOn1:setVisible(true)
        self.ui.m_bgSwitchOff1:setVisible(false)
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn1, false)
        self.ui.m_btnSwitchFlag1:setPositionX(80)
    else
        self.ui.m_bgSwitchOn1:setVisible(false)
        self.ui.m_bgSwitchOff1:setVisible(true)
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn1, true)
        self.ui.m_btnSwitchFlag1:setPositionX(25)
    end

    if self.m_switch2 then
        self.ui.m_bgSwitchOn2:setVisible(true)
        self.ui.m_bgSwitchOff2:setVisible(false)
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn2, false)
        self.ui.m_btnSwitchFlag2:setPositionX(80)
        self.ui.m_nodeMarchInfo:setVisible(true)
    else
        self.ui.m_bgSwitchOn2:setVisible(false)
        self.ui.m_bgSwitchOff2:setVisible(true)
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn2, true)
        self.ui.m_btnSwitchFlag2:setPositionX(25)
        self.ui.m_nodeMarchInfo:setVisible(false)
    end

    if isFunOnInClient("mass_troops_switch") then
        self.ui.m_nodeS3:setVisible(true)
        self.ui.m_nodeS3:setPositionY(self.m_switch2 and -55 or 30)
        if ActBossController:getAutoShieldNum() > 0 then
            self.ui.m_labelDes3:setString(ActBossController:getAutoShieldNum())
            self.editBox:setText(ActBossController:getAutoShieldNum())
        else
            self.ui.m_labelDes3:setString(self.shieldDefaultNum)
            self.editBox:setText(self.shieldDefaultNum)
        end

        if self.m_switch3 then
            self.ui.m_bgSwitchOn3:setVisible(true)
            self.ui.m_bgSwitchOff3:setVisible(false)
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn3, false)
            self.ui.m_btnSwitchFlag3:setPositionX(80)
            self.editBox:setVisible(true)
            self.ui.m_labelDes3:setVisible(false)
        else
            self.ui.m_bgSwitchOn3:setVisible(false)
            self.ui.m_bgSwitchOff3:setVisible(true)
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn3, true)
            self.ui.m_btnSwitchFlag3:setPositionX(25)
            self.editBox:setVisible(false)
            self.ui.m_labelDes3:setVisible(true)
            self.editBox:setText("")
        end
    end

    if CCCommonUtilsForLua:isFunOpenByKey("alliance_mass_switch") then
        self.ui.m_nodeS4:setVisible(true)
        self.ui.m_nodeS4:setPositionY(self.m_switch2 and -140 or -55)
        if self.m_switch4 then
            self.ui.m_bgSwitchOn4:setVisible(true)
            self.ui.m_bgSwitchOff4:setVisible(false)
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn4, false)
            self.ui.m_btnSwitchFlag4:setPositionX(80)
        else
            self.ui.m_bgSwitchOn4:setVisible(false)
            self.ui.m_bgSwitchOff4:setVisible(true)
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn4, true)
            self.ui.m_btnSwitchFlag4:setPositionX(25)
        end
    end
end

function ActBossSettingDialog:refreshCD()
    if self.m_switch2 then
        local cd = ActBossController:getAutoMarchCD()
        if cd >= getTimeStamp() then
            self.ui.m_labelCD:setString(getLang("5603105", format_time(cd - getTimeStamp())))    --5603105 =自动加入剩余时间：{0}
        else
            self:cancelCD()
            self.m_switch2 = false
            ActBossController:setAutoMarchCD(0)
            ActBossController:setSwitchData(self.m_switch1, self.m_switch2)
        end
    end
end

function ActBossSettingDialog:cancelCD()
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
end

function ActBossSettingDialog:onEnter()
    self:cancelCD()
    self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:refreshCD() end, 1, false)
    self:refreshCD()
end

function ActBossSettingDialog:onExit()
    self:cancelCD()
end

function ActBossSettingDialog:onClickBtnSave()
    ActBossController:setSwitchData(self.m_switch1, self.m_switch2, self.m_switch3, self.m_switch4)
    if isFunOnInClient("mass_troops_switch") then 
        ActBossController:setAutoShieldNum(self.editBox:getText())
        postNotification("msg_update_alliance_war_cell_data")
    end
    self:onClickBtnClose()
end

function ActBossSettingDialog:onClickBtnClose()
    self:closeSelf()
end

-------------------------------------------------------------- 
function ActBossSettingDialog:onTouchBegan(x, y)
    return true
end

function ActBossSettingDialog:onTouchMoved(x, y)
end

function ActBossSettingDialog:onTouchEnded(x, y)
    for i = 1, 4 do
        if self.ui["m_nodeS" .. i]:isVisible()
        and isTouchInsideVis(self.ui["m_nodeSwitch" .. i], x, y) then
            if i == 1 then
                self.m_switch1 = not self.m_switch1
            elseif i == 2 then
                self.m_switch2 = not self.m_switch2
                if self.m_switch2 then
                    ActBossController:resetAutoMarchCD()
                else
                    ActBossController:cancelScheduler()
                end
            elseif i == 3 then
                self.m_switch3 = not self.m_switch3
            elseif i == 4 then
                self.m_switch4 = not self.m_switch4
            end
            self:refresh()
            return
        end
    end

    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:onClickBtnClose()
    end
end

function ActBossSettingDialog:initEditBox(editNode, inputType, defaultString)
    editNode:removeAllChildren()
	--输入框
	local editSize = editNode:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    local editBox = CCEditBox:create(editSize, sprite9)
    local inputLen = 20
    if inputType == 1 then -- 数字
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    elseif inputType == 2 then -- 邮箱
        inputLen = 40
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_EMAILADDR)
    else
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    end
	editBox:setText(defaultString)
	editBox:setMaxLength(inputLen)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	editBox:setFontColor(cc.c3b(236, 220, 170))
	editBox:setFontSize(18)
	editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	editNode:addChild(editBox)

	local function editCB(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- self.m_editOpen = true
		elseif tostring(pSender) == "ended" then
			
		elseif tostring(pSender) == "return" then
			
        elseif tostring(pSender) == "changed" then
            
            -- 输入内容改变时调用
            editBox:setFontColor(cc.c3b(236, 220, 170))
            local maxNum = math.min(self.shieldMaxNum, tonumber(editBox:getText()))
			editBox:setText(maxNum)
		end
	end
    editBox:registerScriptEditBoxHandler(editCB) 
    return editBox
end

return ActBossSettingDialog