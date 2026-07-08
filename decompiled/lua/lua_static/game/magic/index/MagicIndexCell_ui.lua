----------------------------
-- Author: Elex
-- Date: 2018-10-17 Wednesday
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
local MagicIndexCell_ui = class("MagicIndexCell_ui")

--#ui propertys


--#function
function MagicIndexCell_ui:create(owner, viewType, paramTable)
	local ret = MagicIndexCell_ui.new()
	CustomUtility:LoadUi("MagicIndexCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicIndexCell_ui:initLang()
	LabelSmoker:setText(self.m_propLabel, "176491")
end

function MagicIndexCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicIndexCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicIndexCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_skillList", "game.magic.index.MagicIndexSkillCell", 0, 2, "MagicIndexSkillCell")
	TableViewSmoker:createView(self, "m_propList", "game.magic.index.MagicIndexLabelCell", 1, 4, "MagicIndexLabelCell")
end

function MagicIndexCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicIndexCell_ui

