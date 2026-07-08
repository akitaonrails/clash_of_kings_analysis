----------------------------
-- Author: Elex
-- Date: 2025-11-24 Monday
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
local Anniversary11BPNAView_ui = class("Anniversary11BPNAView_ui")

--#ui propertys


--#function
function Anniversary11BPNAView_ui:create(owner, viewType, paramTable)
	local ret = Anniversary11BPNAView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("Anniversary11BPNAView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function Anniversary11BPNAView_ui:initLang()
	LabelSmoker:setText(self.m_lbDesc, "53119842")
	LabelSmoker:setText(self.m_lbSub1, "53119940")
	LabelSmoker:setText(self.m_lbSub2, "53119941")
	LabelSmoker:setText(self.m_lbSub3, "53119942")
	LabelSmoker:setText(self.m_lbSubLv, "102203")
end

function Anniversary11BPNAView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary11BPNAView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary11BPNAView_ui:onClickGetBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBtn", pSender, event)
end

function Anniversary11BPNAView_ui:onGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetAllClick", pSender, event)
end

function Anniversary11BPNAView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function Anniversary11BPNAView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewLevel", "game.anniversary11.BP.Anniversary11BPNACell", 1, 5, "Anniversary11BPNACell")
end

function Anniversary11BPNAView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return Anniversary11BPNAView_ui

