--[[
    DragonNodeIcons
    龙穴菜单
]]

-- 需要setTouchScaled(true)的类型
local UseScaleType = {
    [cc.CONTROL_EVENTTYPE_TOUCH_DOWN]  = 1,
--    [cc.CONTROL_EVENTTYPE_DRAG_INSIDE] = 2,
--    [cc.CONTROL_EVENTTYPE_DRAG_ENTER]  = 8,
}

local OtherButtonEvent = {
    cc.CONTROL_EVENTTYPE_TOUCH_DOWN,
    -- cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE,
    cc.CONTROL_EVENTTYPE_TOUCH_UP_OUTSIDE,
    cc.CONTROL_EVENTTYPE_TOUCH_CANCEL,
}

local posCfg = {
	[1] = {cc.p(0, -50)},
	[2] = {cc.p(-60, -46), cc.p(60, -46)},
	[3] = {cc.p(-120, -29), cc.p(0, -50), cc.p(120, -29)},
	[4] = {cc.p(-174, 7), cc.p(-60, -46), cc.p(60, -46), cc.p(174, 7)},
	[5] = {cc.p(-216, 44), cc.p(-120, -29), cc.p(0, -50), cc.p(120, -29), cc.p(216, 44)},
}

local DragonNodeIcons = class("DragonNodeIcons",function ( )
	return cc.Node:create()
end)

DragonNodeIcons.__index = DragonNodeIcons

function DragonNodeIcons:create(dict)
	local ret = DragonNodeIcons.new()
	CCLoadSprite:call("loadDynamicResourceByName", "DragonCave_V2_face")
	Drequire("game.NewDragon.NewDragon_V2.DragonNodeIcons_ui"):create(ret)
	if ret:initView(dict) then
		return ret
	end
	return nil
end

function DragonNodeIcons:initView(dict)
	if FunOpenController:isUnlock("fun_dragonCave", true) == false then
		return false		
	end

	self.ui.m_name1:setString(getLang("4200137"))	--4200137=龙穴
	self.ui.m_name2:setString(getLang("4200138"))	--4200138=驻守
	self.ui.m_name3:setString(getLang("139377"))	--139377=龙魂秘宝
	self.ui.m_name5:setString(getLang("386100"))	--386100=龙魂赐福
	self.ui.m_nameLabel:setString(getLang("4200137"))

    self:addOtherTouchEvent()

	self.m_actId = "57420"
	
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y) 
        elseif eventType == "moved" then
        	return self:onTouchMoved(x,y)
        else     
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	local isReal = dict:objectForKey("real"):getValue()
	-- dump(isReal,"hxq isReal is")

	local RACE_TYPE = CCCommonUtilsForLua:call("RACETYPE")
	-- dump(RACE_TYPE,"hxq RACE_TYPE is")
	
	if RACE_TYPE == 0 then
		
	elseif RACE_TYPE == 1 then
		if isReal then
			self:setPosition(ccp(-30,0))
		else
			self:setPositionX(40)
		end
		
	elseif RACE_TYPE == 2 then
		if isReal then
			-- self:setPosition(ccp())
		else
			self:setPosition(ccp(80,40))
		end
	else
		if isReal then
			-- self:setPosition(ccp())
		else
			self:setPositionX(80)
		end
	end
	
	local _mainCityLv = FunBuildController:call("getMainCityLv")
	--self.ui.m_btn3Node:setVisible(false)
	local isFunOpenByKey =isFunOpenByKey("dragon_treasure")
	local is_open =  FunOpenController:isShowAndDef("fun_dragonSoul", _mainCityLv < 20)
	if FunOpenController:isShowAndDef("fun_dragonSoul", _mainCityLv < 20) and isFunOpenByKey then
		self.ui.m_btn3Node:setVisible(false)
	end

	if CCCommonUtilsForLua:isFunOpenByKey('onNostalgicDragon') then 
		self.ui.m_btn3Node:setVisible(false)
	end 
	--龙魂bp
	local bpControl = BPActivityController:getInstance()
	local openBp = bpControl:isOpen('57680')
	if openBp then
		CCLoadSprite:call("loadDynamicResourceByName", "BPList_face")
	end
	self.ui.m_btn5Node:setVisible(openBp)

	self:handleMoveFlag()
	self:adaptPos()
     
	

	LuaScriptGuideController:getInstance():addUI("9990500_PUW_1", self.ui.m_btn1Spr)
	LuaScriptGuideController:getInstance():addUI("9990500_PUW_2", self.ui.m_btn2)
	LuaScriptGuideController:getInstance():addUI("9990500_PUW_3", self.ui.m_btn3)
			

	
    
	LuaScriptGuideController:getInstance():addUI("DragonMain_INF_1", self.ui.m_btn1Node)
    
	-- if CCCommonUtilsForLua:isFunOpenByKey('onNostalgicDragon') then 
    --     LuaScriptGuideController:getInstance():push("54073556")
    -- end 
	return true
end

function DragonNodeIcons:adaptPos()
	-- 适配pos  易于添加。。。。。。。。。。。。。。。。
	local showBtns = {}
	for i = 1, 5 do
		local node = self.ui['m_btn'..i..'Node']
		if node:isVisible() then
			table.insert(showBtns, node)
		end
	end
	local cfg = posCfg[#showBtns]
	for i,v in ipairs(showBtns) do
		v:setPosition(cfg[i])
	end
end

function DragonNodeIcons:addOtherTouchEvent()
    self.ui.m_btn1Node:setUseTouchScale(true)
    self.ui.m_btn2Node:setUseTouchScale(true)
    self.ui.m_btn3Node:setUseTouchScale(true)
    self.ui.m_btn4Node:setUseTouchScale(true)
	self.ui.m_btn5Node:setUseTouchScale(true)


    local callbackFuncArr = {
        function(pSender, event) self:onBtn1Click(pSender, event) end,
        function(pSender, event) self:onBtn2Click(pSender, event) end,
        function(pSender, event) self:onBtn3Click(pSender, event) end,
        function(pSender, event) self:onBtn4Click(pSender, event) end,
		function(pSender, event) self:onBtn5Click(pSender, event) end,
    }

    self.m_btnArr = {self.ui.m_btn1, self.ui.m_btn2, self.ui.m_btn3, self.ui.m_btn4, self.ui.m_btn5}

    for index, btn in ipairs(self.m_btnArr) do
        for _, eventType in ipairs(OtherButtonEvent) do
            btn:addHandleOfControlEvent(callbackFuncArr[index], eventType)
        end
    end
end

function DragonNodeIcons:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

--前往龙穴列表
function DragonNodeIcons:onBtn1Click(pSender, event)
    self.ui.m_btn1Node:setTouchScaled(UseScaleType[event] ~= nil)

    if event ~= cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE then
        return
    end
    self:playClickSound()

	local prlvPath = "game.NewDragon.NewDragon_V2.DragonListNewView"
    local view = Drequire(prlvPath)
    PopupViewController:call("addPopupInView", view:create())

	-- 	请求龙语秘典数据
	if not DLSCodeController:getInstance():getIsGetData() and isFunOpenByKey("dragon_spell") then
		local cmd = DLSCodeController:getInstance():getCmdManager()
    	cmd:reqBook()
	end
    self:closeSelf()
end

--前往龙魂秘宝
function DragonNodeIcons:onBtn3Click(pSender, event)
    self.ui.m_btn3Node:setTouchScaled(UseScaleType[event] ~= nil)

    if event ~= cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE then
        return
    end
    self:playClickSound()

	local prlvPath = "game.NewDragon.NewDragon_V2.DragonSoulTreasureView"
    local view = Drequire(prlvPath)
    PopupViewController:call("addPopupInView", view:create())
    self:closeSelf()
end

--前往驻守界面
function DragonNodeIcons:onBtn2Click(pSender, event)
    self.ui.m_btn2Node:setTouchScaled(UseScaleType[event] ~= nil)

    if event ~= cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE then
        return
    end
    self:playClickSound()

	local prlvPath = "game.NewDragon.NewDragon_V2.DragonGarrisonView"

	if CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison") then 
        prlvPath = "game.NewDragon.NewDragon_V2.DoubleDragonGarrisonView"
    end
	
    local view = Drequire(prlvPath)
    PopupViewController:call("addPopupInView", view:create())
    self:closeSelf()
end

--前往龙魂夺宝
function DragonNodeIcons:onBtn4Click(pSender, event)
    self.ui.m_btn4Node:setTouchScaled(UseScaleType[event] ~= nil)

    if event ~= cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE then
        return
    end
    self:playClickSound()

	if ActivityController.getInstance():isActivityOpenWithTime(self.m_actId) then
 		ActivityController.getInstance():shouActUIById(self.m_actId)
 	end
 	self:closeSelf()
end

--龙魂bp
function DragonNodeIcons:onBtn5Click(pSender, event)
	self.ui.m_btn5Node:setTouchScaled(UseScaleType[event] ~= nil)

    if event ~= cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE then
        return
    end
    self:playClickSound()

	local control = BPActivityController:getInstance()
	control:openBPView(nil, '57680')

	self:closeSelf()
end

function DragonNodeIcons:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_touchNode,x,y) then
		self.onTouch = true
	else
		self.onTouch = false
	end

	return true
end

function DragonNodeIcons:onTouchMoved(x, y)
	
end

function DragonNodeIcons:onTouchEnded(x, y)
	if not self.onTouch then
		self:closeSelf()
	end
end

function DragonNodeIcons:closeSelf( )
	self:removeFromParent()
end

function DragonNodeIcons:handleMoveFlag(  )
	if isFunOpenByKey("activity_dragon_treasure_task_entry") then
		local resReady = not not CCLoadSprite:call("loadDynamicResourceByName", "DragonCave_V2_face")
		local actOpen,leftTime = ActivityController.getInstance():isActivityOpenWithTime(self.m_actId)
		self.ui.m_btn4Node:setVisible(resReady and not isCrossServerNow() and actOpen)
		if resReady then
			local replace_pic = {
				{"m_icon1","cave_v2_01.png"},
				{"m_icon2","cave_v2_04.png"},
				{"m_icon3","cave_v2_02.png"},
				{"m_icon4","cave_v2_03.png"},
				{"m_icon5","bp_dragon_khdragonsoul.png"},
			}

			for i,v in ipairs(replace_pic) do
				self.ui[v[1]]:setSpriteFrame(CCLoadSprite:call("loadResource", v[2]))
			end

			self.ui.m_name4:setString(getLang("9461058"))	--9461058=夺宝龙魂

			if actOpen then
				if leftTime < 15 * 60 then
					self:runAction(utils.getDelayAction(leftTime,function (  )
						self.ui.m_btn4Node:setVisible(false)
						self:adaptPos()
					end))
				end
			end
		end
	else
		if self.ui.m_btn4Node then
			self.ui.m_btn4Node:setVisible(false)
		end
	end
end

return DragonNodeIcons
