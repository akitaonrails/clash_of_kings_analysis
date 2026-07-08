local NationalWarBuildingOccupyViewNew = class("NationalWarBuildingOccupyViewNew",
	function() 
		return PopupBaseView:create()
	end
)

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarBuildingOccupyViewNew:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	local view = NationalWarBuildingOccupyViewNew.new()
	Drequire("game.NationalWar.NationalWarBuildingOccupyViewNew_ui"):create(view, 0)
	if view:initView(params) then
		return view
	end
end

function NationalWarBuildingOccupyViewNew:initView(params)
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height - Cocos_iPhoneXBottomSpace))
		self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() + Cocos_iPhoneXBottomSpace)
	end

	if nwCtl:isInNationalServerMap() == true then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBack, _lang("9200802"))
	else
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBack, _lang("3200041"))
	end

	self.m_params = params
	self.timeConfig = tonumber(params.data.timeConfig) / 60000
	self.towersInfo = {}
	if self.m_params.data.towers then
		self.towersInfo = self.m_params.data.towers
		self:sortTable()
	end
	for i=1, #self.towersInfo do
		self.towersInfo[i]["timeConfig"] = self.timeConfig
	end
	self:setTitleName(getLang("9200940"))

	self.ui:setTableViewDataSource("m_tableList", self.towersInfo)

	return true
end

function NationalWarBuildingOccupyViewNew:sortTable()
	table.sort(self.towersInfo, 
		function(a, b) 
			return tonumber(a.bId) < tonumber(b.bId)
		end)
end

function NationalWarBuildingOccupyViewNew:onEnter()
	
end

function NationalWarBuildingOccupyViewNew:onExit()
	
end

function NationalWarBuildingOccupyViewNew:closeSelfView()
	PopupViewController:call("removePopupView", self)
end

function NationalWarBuildingOccupyViewNew:updateUI()
	
end

function NationalWarBuildingOccupyViewNew:onPopupReturnClick(pSender, event)
	PopupViewController:call("removePopupView", self)
end

function NationalWarBuildingOccupyViewNew:onClickBack(pSender, event)
	if nwCtl:isInNationalServerMap() == true then
		nwCtl:outNationalWarServerMap()
	else
		nwCtl:gotoNaitonalWarServerMap()
	end
end

function NationalWarBuildingOccupyViewNew:onBtnInfo()
	local params = {}
	params.title = getLang("9200946")
	params.info = getLang("9200947") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

return NationalWarBuildingOccupyViewNew