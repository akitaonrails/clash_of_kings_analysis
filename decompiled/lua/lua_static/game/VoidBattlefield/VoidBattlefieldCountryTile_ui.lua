----------------------------
-- Author: Elex
-- Date: 2019-03-07 Thursday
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
local VoidBattlefieldCountryTile_ui = class("VoidBattlefieldCountryTile_ui")

--#ui propertys


--#function
function VoidBattlefieldCountryTile_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldCountryTile_ui.new()
	CustomUtility:DoRes(10, true)
	CustomUtility:LoadUi("VoidBattlefieldCountryTile.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldCountryTile_ui:initLang()
end

function VoidBattlefieldCountryTile_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldCountryTile_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldCountryTile_ui:onClickDeclaredWar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDeclaredWar", pSender, event)
end

function VoidBattlefieldCountryTile_ui:onClickBtnCountry(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCountry", pSender, event)
end

return VoidBattlefieldCountryTile_ui

