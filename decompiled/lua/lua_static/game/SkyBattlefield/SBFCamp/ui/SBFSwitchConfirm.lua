local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()
local SBFSwitchConfirm =
	class(
	"SBFSwitchConfirm",
	function()
		return PopupBaseView:create()
	end
)

local itemDataId = 36013936 -- 更换阵营道具礼包ID

function SBFSwitchConfirm:create(callback)
	local view = SBFSwitchConfirm.new()
	if view:initView(callback) == false then
		return nil
	end
	return view
end

function SBFSwitchConfirm:initView(callback)
	MyPrint("SBFSwitchConfirm:initView minNum maxNum", minNum, maxNum)
	if self:init(true, 0) == false then
		-- MyPrint("SBFSwitchConfirm init error")
		return false
	end
	self:setHDPanelFlag(true)
	--ccb
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/SBFSwitchConfirm.ccbi"
	self.m_bIsPad = m_bIsPad
	local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
	if nodeccb == nil then
		-- MyPrint("SBFSwitchConfirm loadccb error")
		return false
	end
	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	--data

	local itmeData = string.split(SBFCController.campChangeData.changeCost, ";")
	self.m_callback = callback
	self.itemId = itmeData[1]
	self.num = tonumber(itmeData[2])
	--
	CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("190015"))
	CCCommonUtilsForLua:call("setButtonTitle", self.m_btnMax, getLang("221098"))
	self.m_pLabelTittle:setString(getLang("360421"))

	self.m_numName:setString(getLang(""))
	self:initItems()
	--event
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self.ccbNode:registerScriptHandler(onNodeEvent)
	function onTouch(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			return self:onTouchMoved(x, y)
		else
			return self:onTouchEnded(x, y)
		end
	end
	local touchif = tolua.cast(self, "cc.CCIFTouchNode")
	if touchif ~= nil then
		local dic1 = CCDictionary:create()
		dic1:setObject(CCBool:create(true), "1")
		touchif:comFunc("setTouchEnabled", dic1)
		-- MyPrint("SBFSwitchConfirm:registerScriptTouchHandler")
		touchif:registerScriptTouchHandler(onTouch)
	end
	return true
end

function SBFSwitchConfirm:onEnter()
end

function SBFSwitchConfirm:onExit()
end

function SBFSwitchConfirm:onTouchBegan(x, y)
	return true
end

function SBFSwitchConfirm:onTouchMoved(x, y)
end

function SBFSwitchConfirm:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		-- MyPrint("SBFSwitchConfirm:onTouchEnded touchInside m_clickArea")
		self = tolua.cast(self, "PopupBaseView")
		self:call("closeSelf")
	end
end

function SBFSwitchConfirm:initItems()
	local item = ToolController:call("getToolInfoForLua", tonumber(self.itemId))
	CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.itemId), self.m_pNodeItem, CCSizeMake(92, 92))
	local name = CCCommonUtilsForLua:call("getNameById", tostring(self.itemId))
	local count = item:call("getCNT")
	self.m_numLabel:setString(count .. "/" .. self.num)
	self.hasNum = count
end

function SBFSwitchConfirm:onClickBtnMax()
	self:onClickCloseSelf()
end

function SBFSwitchConfirm:onUseClick()
	local item = ToolController:call("getToolInfoForLua", tonumber(self.itemId))
	local count = item:call("getCNT")
	if count < self.num then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(itemDataId)
		PopupViewController:addPopupView(view)
		self:onClickCloseSelf()
		return
	end
	if self.m_callback then
		self.m_callback()
	end
	self:onClickCloseSelf()
end

function SBFSwitchConfirm:onClickCloseSelf()
	self = tolua.cast(self, "PopupBaseView")
	self:call("closeSelf")
end

return SBFSwitchConfirm
