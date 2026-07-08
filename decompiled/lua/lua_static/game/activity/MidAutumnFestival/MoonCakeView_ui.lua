----------------------------
-- Author: Elex
-- Date: 2018-09-05 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local MoonCakeView_ui = class("MoonCakeView_ui")

--#ui propertys


--#function
function MoonCakeView_ui:create(owner, viewType, paramTable)
	local ret = MoonCakeView_ui.new()
	CustomUtility:LoadUi("MoonCakeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MoonCakeView_ui:initLang()
end

function MoonCakeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MoonCakeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MoonCakeView_ui:onClickMake(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMake", pSender, event)
end

function MoonCakeView_ui:onGetMianTuanBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetMianTuanBtnClick", pSender, event)
end

function MoonCakeView_ui:onGetXianLiaoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetXianLiaoBtnClick", pSender, event)
end

function MoonCakeView_ui:onGetJiDanBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetJiDanBtnClick", pSender, event)
end

function MoonCakeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.MidAutumnFestival.MoonCakeRewardCell", 0, 10, "MoonCakeRewardCell")
end

function MoonCakeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MoonCakeView_ui

