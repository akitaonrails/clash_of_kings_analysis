----------------------------
-- Author: Elex
-- Date: 2019-11-28 Thursday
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
local AllianceDuelDataComparisonView_ui = class("AllianceDuelDataComparisonView_ui")

--#ui propertys


--#function
function AllianceDuelDataComparisonView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelDataComparisonView_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:LoadUi("AllianceDuelDataComparisonView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelDataComparisonView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "5200278")
	ButtonSmoker:setText(self.m_btnConfirm, "101274")
end

function AllianceDuelDataComparisonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelDataComparisonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelDataComparisonView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function AllianceDuelDataComparisonView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelDataComparisonCell", 1, 5, "AllianceDuelDataComparisonCell")
end

function AllianceDuelDataComparisonView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelDataComparisonView_ui

