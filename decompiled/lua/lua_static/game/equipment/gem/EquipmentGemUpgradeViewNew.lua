
-- 宝石升级新界面
local EquipmentGemUpgradeViewNew = class("EquipmentGemUpgradeViewNew", 
    function()
        return PopupBaseView:create()
    end
)

local isPlayAction = false 
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemUpgradeViewNew:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
    local view = EquipmentGemUpgradeViewNew.new()
    Drequire("game.equipment.gem.EquipmentGemUpgradeViewNew_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

function EquipmentGemUpgradeViewNew:initView(data)
    if FunOpenController:isUnlock("fun_gemUpgrade", true) == false then
		return false
	end

    if data == nil or data.uuid == nil then
        return
    end
    self:registerTouchFuncs()
    self.ui.m_btnUpgrade:setSwallowsTouches(false)
    -- self.touchLayer = cc.Layer:create()
	-- self:addChild(self.touchLayer)

    -- local function onTouch(eventType, x, y)  
    --     if eventType == "began" then  
    --         return self:onTouchBegan(x, y)  
    --     elseif eventType == "moved" then  
    --         return self:onTouchMoved(x, y)  
    --     else  
    --         return self:onTouchEnded(x, y)  
    --     end
    -- end
    -- self.touchLayer:setTouchEnabled(true)
    -- self.touchLayer:registerScriptTouchHandler(onTouch)

    self.data = data
    self.ui.m_title:setString(getLang("221261"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUpgrade, getLang("52630318"))


    self.v_uuid = data.uuid
    self.v_info = EquipmentGemController:getGemInfoByUuid(self.v_uuid)
    -- 图标
    self:addGemIcon(self.v_info, self.ui.m_nodeGem)

    -- 名称
    self.ui.m_lblGemName:setString(getLang(self.v_info.name))
    self.ui.m_lblGemName:setColor(EquipmentGemController.getEquipNameColor(self.v_info.color))

    self:refresh()

    if CCCommonUtilsForLua:isFunOpenByKey("gem_suit") then
        self.ui.m_suitBg:setVisible(true)
        local map = EquipmentGemController:getGemSuitConfig()
        self.ui.m_suit:setSpriteFrame(CCLoadSprite:call("loadResource", map[tonumber(self.v_info.suit)].pic..".png"))
    else
        self.ui.m_suitBg:setVisible(false)
    end

    self:initCResponseHandler()
    return true
end

function EquipmentGemUpgradeViewNew:addGemBg(gemInfo, iconNode)
    -- 背景
    local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", atoi(gemInfo.color))
    local picCircleSpr = PicCircleSprite:call("create", bgPath)
    picCircleSpr:setScale(1.7)
    iconNode:addChild(picCircleSpr)

    local iconPath = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(gemInfo.id), "icon")..".png"
    local iconSpr = CCLoadSprite:call("createSprite", iconPath)
    CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 125, true)
    iconNode:addChild(iconSpr)
end

function EquipmentGemUpgradeViewNew:addGemIcon(gemInfo, iconNode)
    if gemInfo then
        iconNode:removeAllChildren()
        self:addGemBg(gemInfo, iconNode)
    end
end

function EquipmentGemUpgradeViewNew:updateCallBack()
    if PowerCtrl:getInstance():isOpenEquipGemPower() then
        local oldPower = self.m_newPower
        self:refresh()
        local subPower = self.m_newPower - oldPower
        PowerCtrl:getInstance():showPowerAni(self, subPower)
    else
        self:refresh()
    end
end

function EquipmentGemUpgradeViewNew:refresh()

   

    local _curLevel = atoi(self.v_info.level)
    local _maxLevel = atoi(self.v_info.max_lv)

  
    local gem_id = self.v_info.id
    local up_item = CCCommonUtilsForLua:call("getPropByIdGroup","gem", gem_id, "up_item")
     --道具图标
     self.useItemId = up_item
     local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(self.useItemId), "icon")..".png"
     local frame = CCLoadSprite:call('getSF', iconStr)
     if frame then
         self.ui.keySprite:setSpriteFrame(frame)		
     end
     CCCommonUtilsForLua:setSpriteMaxSize(self.ui.keySprite, 35, true)

    local num = 0
    --道具数量
    local toolInfo = ToolController:call("getToolInfoForLua",tonumber(self.useItemId))
    local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
    self.ui.m_lblNumHas:setString("")
    self.ui.m_lblNumNeed:setString("")
    self.ui.m_lblNumMax:setString("")
    
    if _curLevel < _maxLevel then
        local _curProp_now = EquipmentGemController:getLevelProp(self.v_info.type,EquipmentGemController:getExpKey(self.v_info), self.v_info.color, _curLevel)
        local _upLevel = _curLevel + 1
        local _curProp = EquipmentGemController:getLevelProp(self.v_info.type, EquipmentGemController:getExpKey(self.v_info), self.v_info.color, _upLevel)
        num = atoi(_curProp_now.exp)
        self.ui.m_lblNumHas:setColor(cnt < num and cc.c3b(222,25,25) or cc.c3b(255,255,255))
        self.ui.m_lblNumHas:setString(CC_ITOA_2K(cnt).."/")
        self.ui.m_lblNumNeed:setString(CC_CMDITOA(num))
        
        self.ui.m_curNode:setVisible(true)
        self.ui.m_nextNode:setVisible(true)
        self.ui.m_nodeMax:setVisible(false)
        self.ui.m_btnUpgrade:setEnabled(cnt >= num)
        self.ui.m_btnUpgrade:setVisible(cnt >= num)
        -- 当前属性
        self.ui.m_labelCurLv:setString(string.format("Lv.%s", _curLevel))
        local _effect, _ = EquipmentGemController:getGemEffectValue(self.v_info, true)
        self.ui.m_labelCurEffect:setString(string.format("%s\n%s", getLang(self.v_info.effect_dialog), _effect))

        -- 升级后属性
        self.ui.m_labelNextLv:setString(string.format("Lv.%d", _upLevel))
        self.ui.m_labelNextEffect:setString(string.format("%s\n%s", getLang(self.v_info.effect_dialog), EquipmentGemController:getGemEffectValue(self.v_info, true, _upLevel)))

        local width = self.ui.m_lblNumHas:getContentSize().width - self.ui.m_lblNumNeed:getContentSize().width
        self.ui.m_nodeLb:setPositionX(width/2)
       
        if isPlayAction then 
           CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_labelNextLv,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_labelNextLv))
          -- CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_labelNextEffect,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_labelNextEffect))
          --  CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_nextAtt2,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_nextAtt2))
		    isPlayAction = false
	    end 
    else
        self.ui.m_curNode:setVisible(false)
        self.ui.m_nextNode:setVisible(false)
        self.ui.m_nodeMax:setVisible(true)
        self.ui.m_labelMaxLv:setString(string.format("Lv.%s", _curLevel))
        self.ui.m_labelMaxEffect:setString(string.format("%s%s", getLang(self.v_info.effect_dialog), EquipmentGemController:getGemEffectValue(self.v_info, true)))
        self.ui.m_btnUpgrade:setEnabled(false)
        self.ui.m_btnUpgrade:setVisible(false)
        self.ui.m_lblNumMax:setString(tostring(cnt))
    end

    self.ui.m_buyIcon:setVisible( _curLevel< _maxLevel )
    self.ui.m_pLabelLevelMax:setVisible( _curLevel >= _maxLevel )
     self.upgrading = false

    if PowerCtrl:getInstance():isOpenEquipGemPower() then
        self.ui.m_nodePower:setVisible(true)
        local power = EquipmentController:getEquipmentGemPower(self.v_info.type, self.v_info.expType, self.v_info.color, self.v_info.level)
        self.ui.m_lblPower:setString(CC_CMDITOA(power))
        self.m_newPower = power
        self.ui.m_sprPower:setPositionX(self.ui.m_lblPower:getPositionX() - self.ui.m_lblPower:getContentSize().width/2 - 10)
    end
end

---增加道具
function EquipmentGemUpgradeViewNew:onClickAddBtn()
	if self.useItemId then		
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		PopupViewController:call("addPopupView", ItemGetMethodView:create(self.useItemId))
	end
end

function EquipmentGemUpgradeViewNew:onUpdateClick()
    self:onCResponseFunction("refreshClickNum")
    self.upgrading = true
     isPlayAction = true 
    EquipmentGemController:reqUpgradeNew(self.v_uuid)
  
end

function EquipmentGemUpgradeViewNew:onCloseClick()
    self:call("closeSelf")
end

function EquipmentGemUpgradeViewNew:onTouchBegan( x,y )
    
    if  self.ui.m_btnUpgrade:isEnabled() and  isTouchInside(self.ui.m_btnUpgrade, x, y) then 
         self.onTouch = true
         self:onCResponseFunction("openCResponseHandler")
    elseif touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function EquipmentGemUpgradeViewNew:onTouchMoved( x,y )
    
end

function EquipmentGemUpgradeViewNew:onTouchEnded( x,y )

    self:onCResponseFunction("closeCResponseHandler")

    if (not touchInside(self.ui.m_touchLayer, x, y)) and (not self.onTouch) then
        self:call("closeSelf")
    end

  
end

function EquipmentGemUpgradeViewNew:onEnter()
    registerScriptObserver(self, self.updateCallBack, "EquipmentGemUpgradeView:refresh")
      self:onCResponseFunction("onEnter")
end

function EquipmentGemUpgradeViewNew:onExit()
    unregisterScriptObserver(self, "EquipmentGemUpgradeView:refresh")
    self:onCResponseFunction("onExit")
end


function EquipmentGemUpgradeViewNew:onCResponseFunction(name)

	if  self.mCResponse  then
		if self.mCResponse[name] then 
			self.mCResponse[name](self.mCResponse)
		end 
	end 
end 
function EquipmentGemUpgradeViewNew:initCResponseHandler()
     
	if not  CCCommonUtilsForLua:isFunOpenByKey("long_press_operation_2") then 
		return
	end 
	local params = {}
	params.continuou_data = {}
	params.longPress_data = {}
	params.moduleType = 4
	local callBack = function()
        
		if self.upgrading then 
			return 
		end 

		if not tolua.isnull(self) then

             local _curLevel = atoi(self.v_info.level)
             local _maxLevel = atoi(self.v_info.max_lv)
              
             if _curLevel < _maxLevel then 
                
                local toolInfo = ToolController:call("getToolInfoForLua",tonumber(self.useItemId))
                local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT") 
                local _curProp_now = EquipmentGemController:getLevelProp(self.v_info.type,EquipmentGemController:getExpKey(self.v_info), self.v_info.color, _curLevel)
                local _upLevel = _curLevel + 1
                local _curProp = EquipmentGemController:getLevelProp(self.v_info.type, EquipmentGemController:getExpKey(self.v_info), self.v_info.color, _upLevel)
                local   num = atoi(_curProp_now.exp)
                if cnt >= num then
                    EquipmentGemController:reqUpgradeNew(self.v_uuid)
                    self.mCResponse:refreshRequestNum()
                    self.upgrading = true 

                    isPlayAction = true 
                else 
                    self.mCResponse.m_touchIdx = 0
                end 
     --道具图标
             else 
                self.mCResponse.m_touchIdx = 0
                self.ui.m_btnUpgrade:setEnabled(false)
             end  
			
		end
	end 


	params.longPress_data.requestCallback = callBack
	--params.continuou_data.offest = ccp(0,0)
	params.clickBtn = self.ui.m_btnUpgrade
	params.obj = self
	self.mCResponse = Drequire("game.activity.ContinuousResponse.CResponseHandler"):create(params)
    
end 

return EquipmentGemUpgradeViewNew