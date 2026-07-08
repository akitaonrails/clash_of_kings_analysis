-- 修改兴趣列表
local AssociationChangeFavoriteActView = class("AssociationChangeFavoriteActView",
	function()
		return PopupBaseView:create()
	end
)

function AssociationChangeFavoriteActView:create()
	local view = AssociationChangeFavoriteActView.new()
	Drequire("game.association.AssociationChangeFavoriteActView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function AssociationChangeFavoriteActView:initView()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self.ancCtrl = require("game.association.AssociationNewController").getInstance()
	self:refreshView()

	return true
end

function AssociationChangeFavoriteActView:refreshView()
	-- self.ancCtrl:setChooseItemInfo("114095|114096|114097|114098", "114096")
	self.itemTbl = self.ancCtrl.favoriteItem or {}
	for k=1, #self.itemTbl do
		self.itemTbl[k].type = 0
		self.itemTbl[k].fn = function ()
			self.itemTbl[k].isChoose = 1 - self.itemTbl[k].isChoose
		end
	end
    self.ui:setTableViewDataSource("m_listTableView", self.itemTbl)
end

function AssociationChangeFavoriteActView:onEnter( )
	
end

function AssociationChangeFavoriteActView:onExit( )
	
end

function AssociationChangeFavoriteActView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AssociationChangeFavoriteActView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function AssociationChangeFavoriteActView:onCloseButtonClick()
	self:call("closeSelf")
end

function AssociationChangeFavoriteActView:onClickConfirm()
	local favoriteStr = ""
	for k=1, #self.itemTbl do
		if self.itemTbl[k].isChoose == 1 then
			if favoriteStr ~= "" then
				favoriteStr = string.format("%s%s%s", favoriteStr, "|", self.itemTbl[k].itemDialog)
			else
				favoriteStr = self.itemTbl[k].itemDialog
			end
		end
	end
	if favoriteStr ~= "" then
		self.ancCtrl:requestReChoose({information=favoriteStr})
		self:call("closeSelf")
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201325"))
	end
end

return AssociationChangeFavoriteActView