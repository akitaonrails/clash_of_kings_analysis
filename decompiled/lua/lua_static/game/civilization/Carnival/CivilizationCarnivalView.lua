-- 文明嘉年华主界面
local CivilizationCarnivalView = class("CivilizationCarnivalView",
	function()
		return PopupBaseView:create()
	end
)
CivilizationCarnivalView.__index = CivilizationCarnivalView

function CivilizationCarnivalView:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
	local view = CivilizationCarnivalView.new()

	local winSize =  GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.civilization.Carnival.CivilizationCarnivalView_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,view,0,winSize,66,"m_RootNode1")
	UiCompoentControoller.layer:setBullionPaymentTittleView(true)

   -- Drequire("game.civilization.Carnival.CivilizationCarnivalView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function CivilizationCarnivalView:onCleanup()
    -- UiCompoentControoller.layer:setBullionPaymentTittleView(false)
end 

function CivilizationCarnivalView:initView(params)
	if FunOpenController:isUnlock("fun_ancestralCarnival", true) == false then
		return false
	end
	self.ccCtrl = require("game.civilization.Carnival.CivilizationCarnivalController").getInstance()
	self:initDataConfig()
	
	return true
end

function CivilizationCarnivalView:initDataConfig()
	self.m_curIndex = 0
	self.m_sourceData = 
	     {
			 {name="623053", icon="CC_icon.png", file="game.civilization.Carnival.CivilizationCelebrationView"},
		 }
	self.ui:setTableViewDataSource("m_listTableView", self.m_sourceData)
	self:updateViewByIndex(1)
end

function CivilizationCarnivalView:updateIndex(params)
	local tbl = dictToLuaTable(params)
	local index = tonumber(tbl.index) or 1
	self:updateViewByIndex(index)
end

function CivilizationCarnivalView:updateViewByIndex(index)
	if self.m_curIndex ~= index then
		self.m_curIndex = index
		local view = Drequire(self.m_sourceData[self.m_curIndex].file):create()
		self.ui.m_viewNode:removeAllChildren()
		self.ui.m_viewNode:addChild(view)
	end
end

function CivilizationCarnivalView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateIndex, "MsgCivilizationCarnivalSelected")
end

function CivilizationCarnivalView:onExit()
	unregisterScriptObserver(self, "MsgCivilizationCarnivalSelected")
end

function CivilizationCarnivalView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function CivilizationCarnivalView:onTipBtnClick()
	LuaController:call("showFAQ", "45303")
end

return CivilizationCarnivalView
