----------------------------
-- Author: Elex
-- Date: 2019-03-26 Tuesday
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
local RankActInfoView_ui = class("RankActInfoView_ui")

--#ui propertys


--#function
function RankActInfoView_ui:create(owner, viewType, paramTable)
	local ret = RankActInfoView_ui.new()
	CustomUtility:LoadUi("RankActInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RankActInfoView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "182107")
end

function RankActInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RankActInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RankActInfoView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function RankActInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.CommonPopup.RankActComponent.RankActInfoCell", 1, 30, "RankActInfoCell")
end

function RankActInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RankActInfoView_ui

