--[[
    2019-11-19
    出征界面 士兵列表单元 C++转Lua
]]
local Music_Sfx_click_button = "ui_confirm"


local AbyssWarSoldierCell = class("AbyssWarSoldierCell", function()
	return cc.Layer:create()
end)

function showPowerSpine(node,josn,atlas,flag)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

    local _spineJson = _rootPath .. josn..".json"
    local _spineAtlas = _rootPath .. atlas..".atlas"

    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
           animationObj:setToSetupPose()
           animationObj:setAnimation(0, "animation", flag)
           animationObj:setTimeScale(0.8)
           node:addChild(animationObj)
           --animationObj:setPosition(p)
           return animationObj
        end
    end

   return nil
end

function AbyssWarSoldierCell:create(view, itemId, num,  maxForceNum, diyRally,callback,idx)
    local node = AbyssWarSoldierCell.new()
    if (node and node:initNode(view, itemId, num,  maxForceNum, diyRally,callback,idx)) then
        return node
    end
    return nil
end

function AbyssWarSoldierCell:initNode(view, itemId, num,  maxForceNum, diyRally,callback,idx)

    
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.m_view = view
    local ret = true;
    local proxy = cc.CCBProxy:create()
    self.node = CCBReaderLoad("AbyssWarSoldierCell.ccbi", proxy, self)
    self:addChild(self.node)
    self:setContentSize(CCSize(640, 125))    
    
    self.m_callback = callback
    registerTouchHandler(self)
    self:setSwallowsTouches(false)

   
    
    local progressWidth = 220

    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "Common666_jingyantili_BG_da2.png")
    m_sliderBg:setInsetBottom(5)
    -- m_sliderBg:setInsetLeft(5)
    -- m_sliderBg:setInsetRight(5)
    m_sliderBg:setInsetTop(5)
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(progressWidth/2,28))
    m_sliderBg:setContentSize(CCSize(progressWidth,28))
    
    
    local proSp = CCLoadSprite:call("createSprite", "Common666_1tili.png")

    local thuSp = CCLoadSprite:call("createSprite", "huadongtiao1.png")
    
    self.m_slider = CCSliderBar:call("createSlider", m_sliderBg, proSp, thuSp)
    self.m_slider:setProperty("isPrecies", true)
    self.m_slider:setMinimumValue(0.0)
    self.m_slider:setMaximumValue(1)
    self.m_slider:call("setProgressScaleX", progressWidth/proSp:getContentSize().width)
    self.m_slider:setTag(1)
    self.m_slider:call("setLimitMoveValueEx", 10)
    -- self.m_slider:addTargetWithActionForControlEvents(this, cccontrol_selector(AbyssWarSoldierCell::valueChange), CCControlEventValueChanged)
    self.m_slider:addHandleOfControlEvent(function(pSender) self:valueChange(pSender) end, CCControlEventValueChanged)
    self.m_progressNode:addChild(self.m_slider)
    
    -- [awen-junyu] 设置自定义集结状态
    self.m_diyRally = diyRally or 0;


    local editSize = self.m_editNode:getContentSize()
    self.m_editBox = CCEditBox:create(editSize, CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png"))
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_editBox:setText("0")
    -- self.m_editBox:setDelegate(this)
    self.m_editBox:setMaxLength(12)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.m_editNode:addChild(self.m_editBox)

    local function editCB (strEventName, pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            self:editBoxEditingDidBegin()
        elseif tostring(pSender) == "ended" then
          --  self:editBoxReturn()
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB)

    dump("self:setData")
    self:setData(itemId, num,maxForceNum)
    return ret
end

-- 开始编辑
function AbyssWarSoldierCell:editBoxEditingDidBegin(editBox)
  -- self.temporary_content = self.m_editBox:getText()
   self.m_editBox:setText("")
end

function AbyssWarSoldierCell:setData(itemId, num, maxForceNum)
    if (itemId == "") then
        return
    end

    self.m_invalidSliderMove = true
    self.m_soldierId = itemId
    self.m_num = num
     
    self.temporary_content = ""
    self.m_maxForceNum=maxForceNum;
    local name = CCCommonUtilsForLua:call("getNameById", self.m_soldierId)
    local picName = ArmyController:call("getInstance"):call("getArmyIconById", self.m_soldierId)

    self.m_slider:setEnabled(true)
    self.m_nameLabel:setString(name)
    
    self.m_picNode:removeAllChildren()
    
    self.m_iconPath = picName

    local star = ArmyController:call("getInstance"):call("getStarlvById", self.m_soldierId)
    local pic = SoldierIconCell:call("create", picName, 110, self.m_soldierId, true, star)

    self.m_picNode:addChild(pic)
    pic:setPositionY(-10)

    self.m_levelNode:removeAllChildren()
    local num1 = CCCommonUtilsForLua:getPropByIdGroup("arms", self.m_soldierId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
    self.m_levelNode:addChild(pic1)
    
    local pro  = self.m_num / self.m_maxForceNum
    
    self.m_slider:setValue(pro)

    -- [awen-junyu] 单兵种初始百分比
    if (self.m_diyRally > 0) then
        local rate = 100.0 * self.m_num / self.m_maxForceNum
        rate = math.floor(rate + 0.5)
        self.m_editBox:setText(string.format("%.2f%%", rate))    -- (CCString:createWithFormat("%.2f%%", rate)->getCString());
    else
        self.m_editBox:setText(CC_ITOA(self.m_num))
    end


    -- 显示当前兵种图标
	local armType = CCCommonUtilsForLua:call("getPropByIdGroup","arms", itemId,"arm")
	local armPic = string.format("Icon_army_type%s.png", armType)
	local _iconFrame =  CCLoadSprite:call("getSF", armPic)
	if _iconFrame then
		self.m_armyTypeIcon:setVisible(true)
		self.m_armyTypeIcon:setSpriteFrame(_iconFrame)
	end
   
end

function AbyssWarSoldierCell:refresh()
    local num = 0
   
    if (AbyssWarController:getInstance().m_SelectArmy[self.m_soldierId] ~= nil) then
        num = battleInfos[self.m_soldierId]
    end

    self:setData(self.m_soldierId, num, self.m_maxForceNum)
end

function AbyssWarSoldierCell:valueChange(pSender, pCCControlEvent)
    if (self.m_invalidSliderMove) then
        self.m_invalidSliderMove = false
        return
    end


    local total = 0   -- 计算当前已选兵数 但是不包括当前兵种的
    -- map<string, int>::iterator it;
    
    -- 各种兵种总数
    local infantry_count = 0;
    local cavalry_count = 0;
    local archer_count = 0;
    local vehicle_count = 0;
    
   
    for key, value in pairs(AbyssWarController:getInstance().m_SelectArmy) do
        if (value > 0 and key ~= self.m_soldierId) then
            total = total + value
            
            local arm = CCCommonUtilsForLua:getPropById(key, "arm");
            local armType = tonumber(arm)
            -- 步兵
            if (armType == ArmEnumType.ARM_BU or armType == ArmEnumType.ARM_QIANG) then
                infantry_count = infantry_count + value
            end
            
            -- 骑兵
            if (armType == ArmEnumType.ARM_RIDE or armType == ArmEnumType.ARM_RIDE_SHE) then
                cavalry_count = cavalry_count + value
            end
            
            -- 弓兵
            if (armType == ArmEnumType.ARM_GONG or armType == ArmEnumType.ARM_NU) then
               archer_count = archer_count + value
            end

            -- 车兵
            if (armType == ArmEnumType.ARM_TOU_SHI_BING or armType == ArmEnumType.ARM_CHE) then
                vehicle_count = vehicle_count + value
            end
        end
    end

    local canSelNum = self.m_maxForceNum - total
    
    local arm = CCCommonUtilsForLua:getPropById(self.m_soldierId, "arm")
    local armType = tonumber(arm)
    
    canSelNum = math.max(canSelNum, 0)

    local value = self.m_slider:getValue()
    local curNum = value * self.m_maxForceNum
    curNum = math.min(curNum, canSelNum)
    curNum = math.floor(curNum + 0.5)
   
    AbyssWarController:getInstance().m_SelectArmy[self.m_soldierId] = curNum

    local oldNum = tonumber(self.m_editBox:getText()) or 0
   

    -- [awen-junyu] 调节后单兵种百分比
    if (self.m_diyRally > 0) then
        local rateMax = 100.0 * canSelNum / self.m_maxForceNum
        local rate = 100.0 * curNum / self.m_maxForceNum
        rate = math.floor(rate + 0.5)
        rateMax = math.floor(rateMax + 0.5)
        self.m_editBox:setText(string.format("%.2f%%", math.min(rate, rateMax)))
    else
        self.m_editBox:setText(CC_ITOA(curNum))
    end

    
    self.m_invalidSliderMove = true
    if (curNum >= 0) then
      
        if self.m_callback then
            self.m_callback(self.m_soldierId, curNum)
        end
        self.m_slider:setValue(curNum / self.m_maxForceNum)
    else
        self.m_slider:setValue(0)
    end

end

function AbyssWarSoldierCell:addSpine()
    local ani = showPowerSpine(self.m_pNodeSpine,"sk_fightNum_effect","sk_fightNum_effect",false)
end
function AbyssWarSoldierCell:onEnter()
    registerScriptObserver(self, self.addSpine, "Msg_Abysswar_Soldier_Effect")
end

function AbyssWarSoldierCell:onExit()
    registerScriptObserver(self,"Msg_Abysswar_Soldier_Effect")

end


function AbyssWarSoldierCell:onSubClick(pSender, pCCControlEvent)
  
    local change = 1
    
    local num = math.ceil(self.m_slider:getValue() * self.m_maxForceNum) - change
    if (num < 0) then
        num = 0;
    end
    self.m_slider:setValue(num / self.m_maxForceNum)
   
end

function AbyssWarSoldierCell:onAddClick(pSender, pCCControlEvent)
  
    local change = 1
   
    local num = math.ceil(self.m_slider:getValue() * self.m_maxForceNum) + change
    if (num > self.m_maxForceNum) then
        num = self.m_maxForceNum
    end
    self.m_slider:setValue(num /self.m_maxForceNum)
    
end


function AbyssWarSoldierCell:editBoxReturn()
    -----------!!!!!!!!

    --  local  str = self.m_editBox:getText()
    --  if str == "" then 
    --     str = self.temporary_content
    --   --  self.m_editBox:setText(str)
    --  end 

    local value = 0
    --local value = tonumber(self.m_editBox:getText())
     local filterText = string.match(self.m_editBox:getText(), "%d+")
     if filterText then 
           value = tonumber(filterText) or 0
     end 
   
    -- [awen-junyu] 输入框变化
    if (self.m_diyRally > 0) then
          value = value * 100 / self.m_maxForceNum
          value = math.floor(value + 0.5)
          value = value/100
    end
   

    AbyssWarController:getInstance().m_SelectArmy[self.m_soldierId] = value
    
  
    self.m_slider:setValue(value)
    
    
end

function AbyssWarSoldierCell:setSliderValue(value)
    if (value > self.m_maxForceNum) then
        value = self.m_maxForceNum
    elseif (value < 0) then
        value = 0
    end

    AbyssWarController:getInstance().m_SelectArmy[self.m_soldierId] = value
    self.m_slider:setValue(value / self.m_maxForceNum)
    
  
end

function AbyssWarSoldierCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    if isTouchInsideVis(self.m_view.m_infoList, x, y) and isTouchInsideVis(self.m_headTouchNode, x, y) then
        return true
    end
    return false
end

function AbyssWarSoldierCell:onTouchMoved(x, y)
end

function AbyssWarSoldierCell:onTouchEnded(x, y)
    if isTouchInsideVis(self.m_view.m_infoList, x, y) and isTouchInsideVis(self.m_headTouchNode, x, y) then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) < 50 then
            CCSafeNotificationCenter:postNotification("msg_close_challengePopView")
            local name = CCCommonUtilsForLua:call("getNameById", self.m_soldierId)
            local des = _lang(CCCommonUtilsForLua:getPropById(self.m_soldierId, "description"))
            -- PopupViewController::getInstance()->addPopupView(UnlockItemInfoView::create(name, des, self.m_iconPath))

            local dict = CCDictionary:create()
            dict:setObject(CCString:create("OpenUnlockItemInfoView"), "name")
            dict:setObject(CCString:create(name), "soldierName")
            dict:setObject(CCString:create(des), "description")
            dict:setObject(CCString:create(self.m_iconPath), "iconPath")
            LuaController:call("openPopViewInLua", dict)
        end
    end
end

function AbyssWarSoldierCell:sendBiEventByFunctionKey(key, params)
    if CCCommonUtilsForLua:isFunOpenByKey("user_behavior_13") then
        LogController:sendBiEvent(key, params)
    end
end

return AbyssWarSoldierCell