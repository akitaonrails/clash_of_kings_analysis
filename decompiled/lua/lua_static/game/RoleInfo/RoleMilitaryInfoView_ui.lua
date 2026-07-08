----------------------------
-- Author: Elex
-- Date: 2019-12-16 Monday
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
local RoleMilitaryInfoView_ui = class("RoleMilitaryInfoView_ui")

--#ui propertys


--#function
function RoleMilitaryInfoView_ui:create(owner, viewType, paramTable)
	local ret = RoleMilitaryInfoView_ui.new()
	CustomUtility:DoRes(306, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("RoleMilitaryInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoleMilitaryInfoView_ui:initLang()
end

function RoleMilitaryInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleMilitaryInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoleMilitaryInfoView_ui:onClickHeroBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroBtn", pSender, event)
end

function RoleMilitaryInfoView_ui:onClickDelHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelHero", pSender, event)
end

function RoleMilitaryInfoView_ui:onClickDragonBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDragonBtn", pSender, event)
end

function RoleMilitaryInfoView_ui:onClickDelDragon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelDragon", pSender, event)
end

function RoleMilitaryInfoView_ui:onClickAormation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAormation", pSender, event)
end

function RoleMilitaryInfoView_ui:onClickDelBook(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelBook", pSender, event)
end

return RoleMilitaryInfoView_ui

