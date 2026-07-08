-- 矿脉设置争夺时间

local NeutralLandSetFightTimeView = class("NeutralLandSetFightTimeView", function() return PopupBaseView:create() end)
NeutralLandSetFightTimeView.__index = NeutralLandSetFightTimeView

--------------------------------------------------------------------------
function NeutralLandSetFightTimeView.create(stage, isChoose)
	local view = NeutralLandSetFightTimeView.new()
	Drequire("game.NeutralLand.NeutralLandSetFightTimeView_ui"):create(view, 0)

	view:initView(stage)
  	return view
end

function NeutralLandSetFightTimeView:initView(stage, isChoose)
	-- dump(params, "NeutralLandSetFightTimeView:initView")
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
	touchNode:call("setSwallowsTouches" , true)
	if isChoose == "1" then --当期已选择
		self.ui.m_btnOK:setEnabled(false)
		self.ui.m_btnTime1:setEnabled(false)
		self.ui.m_btnTime2:setEnabled(false)
	end
	self.stage = -1
	self:setViewByStage(stage)
	self.ui.m_labelContent:setString(getLang("9201277"))
	self.ui.m_lblTimeDes1:setString(NeutralLandManager.getOpenTimeStrByStage(0))
	self.ui.m_lblTimeDes2:setString(NeutralLandManager.getOpenTimeStrByStage(1))
end

-- 点击确定
function NeutralLandSetFightTimeView:onClickBtnOK()
	if not self.stage or self.stage == -1 then
		return 
	end

	local officer = 0
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo and playerInfo:getProperty("officer") ~= "" then
        officer = tonumber(playerInfo:getProperty("officer"))
	end
	
	if officer > 216008 or officer < 216000 then --铁匠以上
		CCCommonUtilsForLua:call("flyHint", "", "", _lang("9201278"))
		return 
	end

	local function confirmFunc()
		NeutralLandManager.requestSetFightTime(self.stage)
		self:closeSelf()
	end
	YesNoDialog:show(getLang("9201279"), confirmFunc)
end

function NeutralLandSetFightTimeView:onClickTime1()
	self:setViewByStage(0)
end

function NeutralLandSetFightTimeView:onClickTime2()
	self:setViewByStage(1)
end

function NeutralLandSetFightTimeView:setViewByStage(stage)
	if stage == self.stage then
		return
	end
	self.stage = stage
	self.ui.m_sprTimeYes1:setVisible(stage == 0)
	self.ui.m_sprTimeYes2:setVisible(stage == 1)
end

function NeutralLandSetFightTimeView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function NeutralLandSetFightTimeView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function NeutralLandSetFightTimeView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_nodeBg, self.touchBeganX, self.touchBeganY)) then
		self:closeSelf()
	end
end

function NeutralLandSetFightTimeView:onEnter()
	
end

function NeutralLandSetFightTimeView:onExit()
	
end

return NeutralLandSetFightTimeView