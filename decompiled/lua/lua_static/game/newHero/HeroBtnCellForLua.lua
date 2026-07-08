--HeroPopupBtnCell部分

local HeroBtnCellForLua = class("HeroBtnCellForLua",
	function ()
		return cc.Node:create()
	end)

HeroBtnCellForLua.__index = HeroBtnCellForLua

local MHeroStage_UNKOWN = 0
local MHeroStage_EXP = 1
local MHeroStage_Item = 2
local MHeroStage_Event = 3
local MHeroStage_MAXLV = 4
local DELAY_AUTO_SEND = "delay_auto_send"

function HeroBtnCellForLua:create(data, heroId)
	local node = HeroBtnCellForLua.new()
	Drequire("game.newHero.HeroBtnCellForLua_ui"):create(node,1)

	if node:initView(data,heroId) then
		return node

	else
		return nil
	end
end


function HeroBtnCellForLua:initView(data,heroId)
	local info = HeroController:call("getInstance"):call("getHeroInfoByHeroId",heroId)
	if not info then
		return false
	end

	local minfo = HeroController:call("getInstance"):call("getMyHeroInfoByGroup",info:call("getGroupId"))
	if not minfo then
		return false
	end
	self.m_data = data
	self.m_heroId = heroId
	local typeValue = tonumber(data["resType"])
	local resIconStr = CCCommonUtilsForLua:call("getResourceIconByType",typeValue)
	local frame = CCLoadSprite:call("loadResource", resIconStr)
	self.ui.m_resIcon:setDisplayFrame(frame)
	self.ui.m_btnLabel:setString(CC_CMDITOA(data["resCount"]))
	self.ui.m_expLabel:setString(CC_CMDITOA(data["expCount"]))

	self.m_bAutoSend = false
	self:enableSendBtn(true)
	if minfo:call("getMyHeroStage") ~= MHeroStage_EXP then
		self:enableSendBtn(false)
	end

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y ) 
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	return true
end

function HeroBtnCellForLua:onEnter( )
	-- body
end

function HeroBtnCellForLua:onExit()
	-- body
	CCSafeNotificationCenter:unregisterScriptObserver(self,DELAY_AUTO_SEND)
end

--切换按钮图标
function HeroBtnCellForLua:enableSendBtn(bEnable)
	self.m_bSendBtnEnabled = bEnable
	if self.ui.m_spriteNormalBtn ~= nil then
		self.ui.m_spriteNormalBtn:setVisible(bEnable)
	end
	if self.ui.m_spriteDisableBtn ~= nil then
		self.ui.m_spriteDisableBtn:setVisible(not bEnable)
	end
end

--点击按钮后缩放sprite
function HeroBtnCellForLua:scaleSendBtn( bEnable )
	local fScale = 1
	if bEnable then fScale = 1.05 end
	if self.ui.m_pNodeBtn then self.ui.m_pNodeBtn:setScale(fScale) end
end

function HeroBtnCellForLua:onTouchBegan(x,y)

	local function callback1(pObj) self:onAutoSend() end

	local handler1 = self:registerHandler(callback1)

	if isTouchInside(self.ui.m_pNodeTouchArea,x,y) then
		CCSafeNotificationCenter:registerScriptObserver(self, handler1, DELAY_AUTO_SEND)
		if not self:isSendBtnEnabled() then return false end
		self:enableSendBtn(false)
		self:scaleSendBtn(true)
		CCSafeNotificationCenter:call("postNotification", DELAY_AUTO_SEND)
  		return true
	end

end

function HeroBtnCellForLua:onTouchMoved(x,y)
	if not isTouchInside(self.ui.m_pNodeTouchArea,x,y) then
		CCSafeNotificationCenter:unregisterScriptObserver(self,DELAY_AUTO_SEND)
		if self.m_bAutoSend then
			self.m_bAutoSend = false
			self:enableSendBtn(true)
			self:scaleSendBtn(false)
		end
	end
end

function HeroBtnCellForLua:onTouchEnded(x,y)
    local bAutoSend = self.m_bAutoSend
    self.m_bAutoSend = false
    if not bAutoSend and isTouchInside(self.ui.m_pNodeTouchArea,x,y) then
    	HeroController:call("getInstance"):call("startResToExp",tonumber(self.m_data["resType"]),self.m_heroId)
	end
	self:enableSendBtn(true)
	self:scaleSendBtn(false)
	CCSafeNotificationCenter:unregisterScriptObserver(self,DELAY_AUTO_SEND)
end

function HeroBtnCellForLua:isSendBtnEnabled()
	return self.m_bSendBtnEnabled
end

function HeroBtnCellForLua:onAutoSend()
	self.m_bAutoSend = true
	self:doResToExp()
end

function HeroBtnCellForLua:doResToExp()
	local bHandled = false
	if self.m_bAutoSend then
		HeroController:call("getInstance"):call("startResToExp",tonumber(self.m_data["resType"]),self.m_heroId)
		bHandled = true
	end

	return bHandled
end

return HeroBtnCellForLua