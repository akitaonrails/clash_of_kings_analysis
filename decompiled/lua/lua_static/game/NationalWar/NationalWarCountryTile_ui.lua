----------------------------
-- Author: Elex
-- Date: 2020-10-26 Monday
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
local NationalWarCountryTile_ui = class("NationalWarCountryTile_ui")

--#ui propertys


--#function
function NationalWarCountryTile_ui:create(owner, viewType, paramTable)
	local ret = NationalWarCountryTile_ui.new()
	CustomUtility:DoRes(10, true)
	CustomUtility:LoadUi("NationalWarCountryTile.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarCountryTile_ui:initLang()
end

function NationalWarCountryTile_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarCountryTile_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarCountryTile_ui:onClickBtnCountry(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCountry", pSender, event)
end

return NationalWarCountryTile_ui

