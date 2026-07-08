----------------------------
-- Author: Elex
-- Date: 2024-10-17 Thursday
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
local OLegendChapterTaskGoView_ui = class("OLegendChapterTaskGoView_ui")

--#ui propertys


--#function
function OLegendChapterTaskGoView_ui:create(owner, viewType, paramTable)
	local ret = OLegendChapterTaskGoView_ui.new()
	CustomUtility:LoadUi("OLegendChapterTaskGoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function OLegendChapterTaskGoView_ui:initLang()
	LabelSmoker:setText(self.m_lbName, "52902696")
end

function OLegendChapterTaskGoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendChapterTaskGoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendChapterTaskGoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function OLegendChapterTaskGoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.OutlandLegend.task.OLegendChapterTaskGoCell", 1, 5, "OLegendChapterTaskGoCell")
end

function OLegendChapterTaskGoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return OLegendChapterTaskGoView_ui

