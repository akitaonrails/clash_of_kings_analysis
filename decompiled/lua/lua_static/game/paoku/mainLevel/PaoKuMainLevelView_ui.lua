----------------------------
-- Author: Elex
-- Date: 2026-03-18 Wednesday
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
local PaoKuMainLevelView_ui = class("PaoKuMainLevelView_ui")

--#ui propertys


--#function
function PaoKuMainLevelView_ui:create(owner, viewType, paramTable)
	local ret = PaoKuMainLevelView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PaoKuMainLevelView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PaoKuMainLevelView_ui:initLang()
	ButtonSmoker:setText(self.m_attackBtn, "10300004")
end

function PaoKuMainLevelView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuMainLevelView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PaoKuMainLevelView_ui:onClickAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttack", pSender, event)
end

function PaoKuMainLevelView_ui:onClickRandom(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRandom", pSender, event)
end

function PaoKuMainLevelView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.paoku.mainLevel.PaoKuMainLevelCell", 1, 0, "PaoKuMainLevelCell")
end

function PaoKuMainLevelView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PaoKuMainLevelView_ui

