----------------------------
-- Author: Elex
-- Date: 2020-12-28 Monday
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
local RoleMilitaryInfoSubitemCell_ui = class("RoleMilitaryInfoSubitemCell_ui")

--#ui propertys


--#function
function RoleMilitaryInfoSubitemCell_ui:create(owner, viewType, paramTable)
	local ret = RoleMilitaryInfoSubitemCell_ui.new()
	CustomUtility:LoadUi("RoleMilitaryInfoSubitemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoleMilitaryInfoSubitemCell_ui:initLang()
end

function RoleMilitaryInfoSubitemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleMilitaryInfoSubitemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoleMilitaryInfoSubitemCell_ui:onClickGotoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoBtn", pSender, event)
end

return RoleMilitaryInfoSubitemCell_ui

