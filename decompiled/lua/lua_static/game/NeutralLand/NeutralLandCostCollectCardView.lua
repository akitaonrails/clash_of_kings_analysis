-- 矿脉消耗采集卡界面

local NeutralLandCostCollectCardView = class("NeutralLandCostCollectCardView", function() return PopupBaseView:create() end)
NeutralLandCostCollectCardView.__index = NeutralLandCostCollectCardView

--------------------------------------------------------------------------
function NeutralLandCostCollectCardView.create(serverId)
	local view = NeutralLandCostCollectCardView.new()
	Drequire("game.NeutralLand.NeutralLandCostCollectCardView_ui"):create(view, 0)

	view:initView(serverId)
  	return view
end

function NeutralLandCostCollectCardView:initView(serverId)
	-- dump(params, "NeutralLandCostCollectCardView:initView")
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
	self.serverId = serverId
	local itemArr = {36000898, 211573}
	self.itemId = -1
	for i=1, #itemArr do
		local itemInfo = ToolController:call("getToolInfoForLua", itemArr[i])
		local toolNum = 0
		if itemInfo and self.itemId==-1 then
			toolNum = itemInfo:call("getCNT")
			if toolNum > 0 then
				self.itemId = itemArr[i]
			end
		end
	end
	
	-- 9201272=使用1张边境矿脉采集卡，可进入非本国占领的矿脉采集一次，是否进入？
	-- 9201273=您的背包没有采集卡，请前往矿脉商店购买

	-- 内容
	if self.itemId == -1 then
		self.ui.m_labelContent:setString(getLang("9201273"))
	else
		self.ui.m_labelContent:setString(getLang("9201272"))
	end
end

-- 点击确定
function NeutralLandCostCollectCardView:onClickBtnOK()
	if self.itemId == -1 then -- 购买
		local view = require("game.NeutralLand.NeutralShop.NeutralShopView"):create()
        PopupViewController:addPopupInView(view)
		self:closeSelf()
	else
		ToolController:call("useTool", self.itemId, 1, true)
	end
end

-- 点击取消
function NeutralLandCostCollectCardView:onClickBtnCancel()
	self:closeSelf()
end

-- 使用道具结束
function NeutralLandCostCollectCardView:afterUseTool()
	-- 进入矿脉
	NeutralLandManager.enterNeutralLand(tonumber(self.serverId))
	self:closeSelf()
end

function NeutralLandCostCollectCardView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end


function NeutralLandCostCollectCardView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function NeutralLandCostCollectCardView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_nodeBg, self.touchBeganX, self.touchBeganY)) then
		self:onClickBtnCancel()
	end
end

function NeutralLandCostCollectCardView:onEnter()
	registerScriptObserver(self, self.afterUseTool, MSG_REFREASH_TOOL_DATA)
end

function NeutralLandCostCollectCardView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
end


return NeutralLandCostCollectCardView