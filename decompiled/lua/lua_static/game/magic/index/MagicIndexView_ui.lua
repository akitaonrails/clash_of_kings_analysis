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
local MagicIndexView_ui = class("MagicIndexView_ui")

--#ui propertys


--#function
function MagicIndexView_ui:create(owner, viewType, paramTable)
	local ret = MagicIndexView_ui.new()
	CustomUtility:LoadUi("MagicIndexView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicIndexView_ui:initLang()
	LabelSmoker:setText(self.m_skillNameTxt, "176484")
	LabelSmoker:setText(self.m_pLabelTTF37, "176492")
end

function MagicIndexView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicIndexView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicIndexView_ui:initTableView()
	TableViewSmoker:createView(self, "m_allPropList", "game.magic.index.MagicIndexLabelCell", 1, 3, "MagicIndexLabelCell")
	TableViewSmoker:createView(self, "m_atlasList", "game.magic.index.MagicIndexCell", 1, 3, "MagicIndexCell")
end

function MagicIndexView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicIndexView_ui

