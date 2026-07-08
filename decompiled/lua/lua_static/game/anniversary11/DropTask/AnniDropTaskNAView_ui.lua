----------------------------
-- Author: Elex
-- Date: 2026-06-26 Friday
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
local AnniDropTaskNAView_ui = class("AnniDropTaskNAView_ui")

--#ui propertys


--#function
function AnniDropTaskNAView_ui:create(owner, viewType, paramTable)
	local ret = AnniDropTaskNAView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AnniDropTaskNAView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AnniDropTaskNAView_ui:initLang()
	LabelSmoker:setText(self.m_lbDrop, "53119868")
	LabelSmoker:setText(self.m_lbSubTitle, "53119889")
end

function AnniDropTaskNAView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AnniDropTaskNAView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AnniDropTaskNAView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function AnniDropTaskNAView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.anniversary11.DropTask.AnniDropTaskNACell", 1, 4, "AnniDropTaskNACell")
end

function AnniDropTaskNAView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AnniDropTaskNAView_ui

