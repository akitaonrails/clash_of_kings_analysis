----------------------------
-- Author: Elex
-- Date: 2019-12-18 Wednesday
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
local RoleChangeHeroCell_ui = class("RoleChangeHeroCell_ui")

--#ui propertys


--#function
function RoleChangeHeroCell_ui:create(owner, viewType, paramTable)
	local ret = RoleChangeHeroCell_ui.new()
	CustomUtility:LoadUi("RoleChangeHeroCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoleChangeHeroCell_ui:initLang()
end

function RoleChangeHeroCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleChangeHeroCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoleChangeHeroCell_ui:onClickHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHero", pSender, event)
end

return RoleChangeHeroCell_ui

