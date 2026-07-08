----------------------------
-- Author: Elex
-- Date: 2025-02-14 Friday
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
local DressIntroductionView_ui = class("DressIntroductionView_ui")

--#ui propertys


--#function
function DressIntroductionView_ui:create(owner, viewType, paramTable)
	local ret = DressIntroductionView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DressIntroductionView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DressIntroductionView_ui:initLang()
end

function DressIntroductionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DressIntroductionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DressIntroductionView_ui:onInfoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoButtonClick", pSender, event)
end

function DressIntroductionView_ui:onClickBtnIndex(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnIndex", pSender, event)
end

function DressIntroductionView_ui:onEmpty(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEmpty", pSender, event)
end

function DressIntroductionView_ui:onTipsInfoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsInfoButtonClick", pSender, event)
end

function DressIntroductionView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function DressIntroductionView_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

function DressIntroductionView_ui:initTableView()
	TableViewSmoker:createView(self, "m_iconListTableView", "game.DressIntroduction.DressIntroductionIconCell", 0, 5, "DressIntroductionIconCell")
	TableViewSmoker:createView(self, "m_pTableViewDress", "game.DressIntroduction.DressIntroductionCell", 1, 6, "DressIntroductionCell")
	TableViewSmoker:createView(self, "m_tipsTableView", "game.DressIntroduction.DressIntroductionLabelCell", 1, 2, "DressIntroductionLabelCell")
end

function DressIntroductionView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DressIntroductionView_ui

