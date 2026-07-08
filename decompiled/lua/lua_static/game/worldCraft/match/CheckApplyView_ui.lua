----------------------------
-- Author: Elex
-- Date: 2020-06-22 Monday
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
local CheckApplyView_ui = class("CheckApplyView_ui")

--#ui propertys


--#function
function CheckApplyView_ui:create(owner, viewType, paramTable)
	local ret = CheckApplyView_ui.new()
	CustomUtility:LoadUi("WorldCraftCheckApplyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CheckApplyView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "45000341")
	ButtonSmoker:setText(self.m_refuseBtn, "45000323")
end

function CheckApplyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CheckApplyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CheckApplyView_ui:onClickRefuseAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefuseAll", pSender, event)
end

function CheckApplyView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.match.CheckApplyCell", 1, 6, "WorldCraftCheckApplyCell")
end

function CheckApplyView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CheckApplyView_ui

