----------------------------
-- Author: Elex
-- Date: 2021-03-09 Tuesday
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
local AncestralLevelUp_ui = class("AncestralLevelUp_ui")

--#ui propertys


--#function
function AncestralLevelUp_ui:create(owner, viewType, paramTable)
	local ret = AncestralLevelUp_ui.new()
	CustomUtility:DoRes(505, true)
	CustomUtility:LoadUi("BattlefieldAncestralLevelUp.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestralLevelUp_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "180075")
end

function AncestralLevelUp_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralLevelUp_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralLevelUp_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function AncestralLevelUp_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView8", "game.Battlefield.AncestralLevelUpCell", 1, 5, "AncestralLevelUpCell")
end

function AncestralLevelUp_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestralLevelUp_ui

